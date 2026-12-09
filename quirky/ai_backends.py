#!/usr/bin/env python3
"""One way to ask an AI server something, shared by git-ai-commit and the
cursed-gotchi rubber duck.  The user always picks the server; nothing here
decides to send data on its own.

Servers:
  claude          `claude` CLI with your Claude Code login (no tools, temp dir)
  copilot         GitHub Copilot CLI: `copilot -p ... -s --no-ask-user`
  personalserver  your own OpenAI-compatible server (Ollama, llama.cpp,
                  vLLM, LM Studio, ...): POST <url>/chat/completions

Settings (git config; --global for everywhere, or per repo):
  quirky-ai.claudeModel     default claude-opus-5-5
  quirky-ai.claudeEffort    default medium
  quirky-ai.copilotModel    default: whatever your Copilot CLI uses
  quirky-ai.serverUrl       e.g. http://myserver:11434/v1   (required)
  quirky-ai.serverModel     e.g. qwen3-coder                (required)
  quirky-ai.serverMaxChars  how much text to send it (default 48000)
  env QUIRKY_AI_SERVER_KEY  optional bearer token for the personal server

CLI (used by Emacs):
  python3 ai_backends.py SERVER < {"system": "...", "messages": [{"role": "user", "content": "..."}], "effort": "low"}
prints the reply; on failure prints the reason to stderr and exits 1.
"""

import json
import os
import shutil
import subprocess
import sys
import tempfile
import urllib.error
import urllib.request

SERVERS = ("claude", "copilot", "personalserver")
CLAUDE_DEFAULT_MODEL = "claude-opus-5-5"
CLAUDE_DEFAULT_EFFORT = "medium"
# A command-line argument may be at most 128 KiB on Linux, and Copilot gets
# its prompt as one argument.
COPILOT_MAX_PROMPT = 120_000


class BackendError(Exception):
    pass


def config(key):
    r = subprocess.run(["git", "config", "--get", key], capture_output=True, text=True)
    return r.stdout.strip() or None


def choose(answer):
    """Map what the user typed (name, unique prefix or 1-3) to a server."""
    a = (answer or "").strip().lower().replace(" ", "")
    if a in ("1", "2", "3"):
        return SERVERS[int(a) - 1]
    if a in ("personal", "server", "self", "local"):
        return "personalserver"
    hits = [s for s in SERVERS if a and s.startswith(a)]
    return hits[0] if len(hits) == 1 else None


def describe(server):
    """Where the data goes, in words the user can check."""
    if server == "claude":
        return "Anthropic (Claude, via your Claude Code login)"
    if server == "copilot":
        return "GitHub Copilot (via the copilot CLI)"
    url = config("quirky-ai.serverUrl")
    return f"your server at {url}" if url else "your personal server (not set up yet)"


def text_budget(server):
    """Roughly how many characters of code/diff each server should get."""
    if server == "copilot":
        return 90_000
    if server == "personalserver":
        try:
            return int(config("quirky-ai.serverMaxChars") or 48_000)
        except ValueError:
            return 48_000
    return 200_000


def flatten(system, messages, with_system):
    """One prompt string for CLIs that take a single message."""
    parts = [system.strip(), ""] if with_system and system else []
    if len(messages) == 1:
        parts.append(messages[0]["content"])
    else:
        parts.append("Conversation so far:")
        for m in messages:
            who = "User" if m["role"] == "user" else "You"
            parts.append(f"\n{who}: {m['content']}")
        parts.append("\nReply to the user's last message.")
    return "\n".join(parts)


def _run(cmd, stdin=None, timeout=900):
    with tempfile.TemporaryDirectory() as tmp:
        # Run outside any repo: no project CLAUDE.md, nothing for tools to read.
        try:
            r = subprocess.run(cmd, input=stdin, capture_output=True, text=True,
                               errors="replace", cwd=tmp, timeout=timeout)
        except subprocess.TimeoutExpired:
            raise BackendError(f"{os.path.basename(cmd[0])} did not answer in time")
    if r.returncode != 0 or not r.stdout.strip():
        detail = (r.stderr or r.stdout).strip() or f"exit code {r.returncode}"
        raise BackendError(f"{os.path.basename(cmd[0])} failed: {detail[-800:]}")
    return r.stdout


def ask_claude(system, messages, model=None, effort=None):
    exe = (os.environ.get("QUIRKY_AI_CLAUDE") or os.environ.get("AICOMMIT_CLAUDE")
           or shutil.which("claude"))
    if not exe:
        raise BackendError("the `claude` CLI is not installed or not on PATH")
    model = model or config("quirky-ai.claudeModel") or CLAUDE_DEFAULT_MODEL
    effort = effort or config("quirky-ai.claudeEffort") or CLAUDE_DEFAULT_EFFORT
    cmd = [exe, "-p", "--model", model, "--effort", effort, "--tools", "",
           "--system-prompt", system, "--no-session-persistence",
           "--setting-sources", "", "--output-format", "text"]
    return _run(cmd, stdin=flatten(system, messages, with_system=False))


def ask_copilot(system, messages, model=None, effort=None):
    exe = os.environ.get("QUIRKY_AI_COPILOT") or shutil.which("copilot")
    if not exe:
        raise BackendError("the GitHub Copilot CLI is not installed: "
                           "npm install -g @github/copilot, then run `copilot login`")
    prompt = flatten(system, messages, with_system=True)
    if len(prompt.encode()) > COPILOT_MAX_PROMPT:
        raise BackendError("too much text for the copilot CLI (one argument is "
                           "limited to 128 KiB); use claude or personalserver")
    cmd = [exe, "-p", prompt, "-s", "--no-ask-user"]
    model = model or config("quirky-ai.copilotModel")
    if model:
        cmd += ["--model", model]
    return _run(cmd)


def ask_personal_server(system, messages, model=None, effort=None):
    url = config("quirky-ai.serverUrl")
    model = model or config("quirky-ai.serverModel")
    if not url or not model:
        raise BackendError(
            "personalserver isn't set up. Point it at an OpenAI-compatible server:\n"
            "  git config --global quirky-ai.serverUrl http://HOST:PORT/v1\n"
            "  git config --global quirky-ai.serverModel MODEL-NAME")
    body = json.dumps({
        "model": model,
        "messages": [{"role": "system", "content": system}, *messages],
        "stream": False,
    }).encode()
    headers = {"Content-Type": "application/json"}
    if os.environ.get("QUIRKY_AI_SERVER_KEY"):
        headers["Authorization"] = "Bearer " + os.environ["QUIRKY_AI_SERVER_KEY"]
    req = urllib.request.Request(url.rstrip("/") + "/chat/completions",
                                 data=body, headers=headers, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=900) as resp:
            data = json.load(resp)
    except urllib.error.HTTPError as e:
        raise BackendError(f"{url} answered {e.code}: "
                           f"{e.read().decode(errors='replace')[:300]}")
    except (urllib.error.URLError, OSError) as e:
        raise BackendError(f"can't reach {url}: {getattr(e, 'reason', e)}")
    try:
        text = data["choices"][0]["message"]["content"]
    except (KeyError, IndexError, TypeError):
        raise BackendError(f"{url} sent an unexpected reply: {str(data)[:300]}")
    if not (text or "").strip():
        raise BackendError(f"{url} sent an empty reply")
    return text


def ask(server, system, messages, model=None, effort=None):
    fn = {"claude": ask_claude, "copilot": ask_copilot,
          "personalserver": ask_personal_server}.get(server)
    if not fn:
        raise BackendError(f"unknown AI server {server!r}; choose one of {', '.join(SERVERS)}")
    return fn(system, messages, model=model, effort=effort).strip()


def main(argv):
    if len(argv) != 1:
        print(__doc__, file=sys.stderr)
        return 2
    try:
        req = json.load(sys.stdin)
        print(ask(argv[0], req.get("system", ""), req["messages"],
                  model=req.get("model"), effort=req.get("effort")))
        return 0
    except BackendError as e:
        print(e, file=sys.stderr)
        return 1
    except (ValueError, KeyError) as e:
        print(f"bad request: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
