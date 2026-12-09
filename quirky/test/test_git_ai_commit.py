"""Tests for quirky/git-ai-commit.  Run: python3 -m unittest quirky/test/test_git_ai_commit.py

End-to-end tests use temporary git repos, a stub `claude` (AICOMMIT_CLAUDE)
and `script` to give the approval prompt a real terminal to read from.
"""

import http.server
import importlib.machinery
import json
import threading
import importlib.util
import os
import shlex
import subprocess
import tempfile
import textwrap
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPT = os.path.join(HERE, "..", "git-ai-commit")
ZSH_WRAPPER = os.path.join(HERE, "..", "ai-commit.zsh")

loader = importlib.machinery.SourceFileLoader("git_ai_commit", SCRIPT)
spec = importlib.util.spec_from_loader("git_ai_commit", loader)
gac = importlib.util.module_from_spec(spec)
loader.exec_module(gac)

STUB = textwrap.dedent("""\
    #!/bin/sh
    printf '%s\\n' "$@" > "$STUB_DIR/args"
    cat > "$STUB_DIR/prompt"
    if [ -f "$STUB_DIR/reply" ]; then cat "$STUB_DIR/reply"; else
    printf 'feat(demo): add greeting\\n\\nAdds a greeting.\\n\\nStatus: experimental - new\\n'; fi
    """)


class ParseArgs(unittest.TestCase):
    def test_note_and_flag(self):
        p = gac.parse_args(["-m", "why I did it", "--ai"])
        self.assertEqual(p.notes, ["why I did it"])
        self.assertEqual(p.passthrough, [])

    def test_combined_short_flags(self):
        p = gac.parse_args(["-am", "note"])
        self.assertTrue(p.all)
        self.assertEqual((p.notes, p.passthrough), (["note"], ["-a"]))
        p = gac.parse_args(["-sam", "note", "-mmore"])
        self.assertEqual((p.notes, p.passthrough), (["note", "more"], ["-s", "-a"]))

    def test_long_options_and_paths(self):
        p = gac.parse_args(["--message=x", "--trailer", "Refs: 12", "--author=A <a@b>",
                            "--amend", "src/a.c", "--", "-weird-name"])
        self.assertEqual(p.notes, ["x"])
        self.assertTrue(p.amend)
        self.assertEqual(p.pathspecs, ["src/a.c", "-weird-name"])
        self.assertEqual(p.passthrough, ["--trailer", "Refs: 12", "--author=A <a@b>",
                                         "--amend", "src/a.c", "--", "-weird-name"])

    def test_attached_only_values(self):
        p = gac.parse_args(["-uno", "-S", "-m", "n"])
        self.assertEqual(p.passthrough, ["-uno", "-S"])

    def test_conflicting_message_sources(self):
        self.assertEqual(gac.parse_args(["-F", "msg.txt"]).conflicts, ["-F"])
        self.assertEqual(gac.parse_args(["--fixup=HEAD~2"]).conflicts, ["--fixup"])

    def test_missing_value(self):
        with self.assertRaises(gac.Abort):
            gac.parse_args(["-m"])


class Budget(unittest.TestCase):
    def test_small_patch_untouched(self):
        patch = "diff --git a/x b/x\n+1\n"
        self.assertEqual(gac.budget_patch(patch), (patch, []))

    def test_large_files_go_as_stats(self):
        small = "diff --git a/small b/small\n+ok\n"
        big = "diff --git a/big.lock b/big.lock\n" + "+x\n" * 50
        kept, omitted = gac.budget_patch(big + small, budget=len(small) + 5)
        self.assertEqual(kept, small)
        self.assertEqual(omitted, [("big.lock", 50)])

    def test_clean_strips_fences(self):
        self.assertEqual(gac.clean("```text\nfix: a\n\nbody  \n```"), "fix: a\n\nbody\n")


class EndToEnd(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.repo = os.path.join(self.tmp.name, "demo-repo")
        self.stub_dir = os.path.join(self.tmp.name, "stub")
        os.makedirs(self.stub_dir)
        self.stub = os.path.join(self.stub_dir, "claude")
        with open(self.stub, "w") as f:
            f.write(STUB)
        os.chmod(self.stub, 0o755)
        self.git("init", "-q", "-b", "quirkyFeatures", self.repo, cwd=self.tmp.name)
        self.git("config", "user.name", "Test")
        self.git("config", "user.email", "test@example.com")
        self.write("README", "hello\n")
        self.git("add", "README")
        self.git("commit", "-q", "-m", "chore: initial commit")

    def tearDown(self):
        self.tmp.cleanup()

    def git(self, *args, cwd=None):
        return subprocess.run(["git", *args], cwd=cwd or self.repo, check=True,
                              capture_output=True, text=True).stdout

    def write(self, name, text):
        path = os.path.join(self.repo, name)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def run_tool(self, command, answers):
        """Run COMMAND in the repo under a pty, typing ANSWERS."""
        env = dict(os.environ, AICOMMIT_CLAUDE=self.stub, STUB_DIR=self.stub_dir,
                   NO_COLOR="1", GIT_EDITOR="true")
        inner = f"cd {shlex.quote(self.repo)} && {command}; echo EXIT=$?"
        r = subprocess.run(["script", "-qec", inner, "/dev/null"], input=answers,
                           capture_output=True, text=True, env=env, timeout=60)
        return r.stdout

    def prompt(self):
        with open(os.path.join(self.stub_dir, "prompt")) as f:
            return f.read()

    def subjects(self):
        return self.git("log", "--format=%s").splitlines()

    def test_yes_commits_the_generated_message(self):
        self.write("greet.py", "print('hi')\n")
        self.git("add", "greet.py")
        out = self.run_tool(f"{SCRIPT} -m 'demo for the team' --ai", "y\nclaude\ny\n")
        self.assertIn("EXIT=0", out)
        self.assertEqual(self.subjects()[0], "feat(demo): add greeting")
        prompt = self.prompt()
        self.assertIn("demo for the team", prompt)
        self.assertIn("+print('hi')", prompt)
        self.assertIn("quirkyFeatures", prompt)
        self.assertIn("so no tests were run", prompt)
        self.assertIn("chore: initial commit", prompt)
        self.assertFalse(os.path.exists(os.path.join(self.repo, ".git", gac.MESSAGE_FILE)))

    def test_no_keeps_message_and_commits_nothing(self):
        self.write("greet.py", "print('hi')\n")
        self.git("add", "greet.py")
        out = self.run_tool(f"{SCRIPT} -m note", "y\nclaude\nn\n")
        self.assertIn("EXIT=1", out)
        self.assertIn("Nothing committed", out)
        self.assertEqual(len(self.subjects()), 1)
        with open(os.path.join(self.repo, ".git", gac.MESSAGE_FILE)) as f:
            self.assertIn("feat(demo)", f.read())

    def test_enter_alone_asks_again(self):
        self.write("greet.py", "x\n")
        self.git("add", "greet.py")
        out = self.run_tool(SCRIPT, "y\nclaude\n\nmaybe\ny\n")
        self.assertIn("EXIT=0", out)
        self.assertEqual(out.count("Commit with this message?"), 3)

    def test_nothing_staged_never_calls_claude(self):
        self.write("README", "changed\n")
        out = self.run_tool(f"{SCRIPT} -m note", "y\n")
        self.assertIn("Nothing to commit", out)
        self.assertIn("-a", out)
        self.assertFalse(os.path.exists(os.path.join(self.stub_dir, "prompt")))

    def test_all_flag_and_trailer_pass_through(self):
        self.write("README", "changed\n")
        out = self.run_tool(f"{SCRIPT} -am note --trailer 'Refs: 42'", "y\nclaude\ny\n")
        self.assertIn("EXIT=0", out)
        self.assertIn("+changed", self.prompt())
        body = self.git("log", "-1", "--format=%B")
        self.assertIn("Refs: 42", body)
        self.assertEqual(self.git("status", "--porcelain"), "")

    def test_paths_from_a_subdirectory(self):
        self.write("src/a.c", "int a;\n")
        self.write("src/b.c", "int b;\n")
        self.git("add", "src")
        self.git("commit", "-q", "-m", "add src")
        self.write("src/a.c", "int a = 1;\n")
        self.write("src/b.c", "int b = 2;\n")
        out = self.run_tool(f"cd src && {SCRIPT} -m note a.c", "y\nclaude\ny\n")
        self.assertIn("EXIT=0", out)
        self.assertIn("a = 1", self.prompt())
        self.assertNotIn("b = 2", self.prompt())
        self.assertIn("src/b.c", self.git("status", "--porcelain"))

    def test_test_command_result_reaches_the_prompt(self):
        self.git("config", "aicommit.testCommand", "echo 3 failures; exit 3")
        self.write("t/test_x.py", "assert False\n")
        self.git("add", "t")
        out = self.run_tool(f"{SCRIPT} -m wip", "y\nclaude\nn\n")
        self.assertIn("tests FAILED", out)
        prompt = self.prompt()
        self.assertIn("Result: FAILED (exit 3)", prompt)
        self.assertIn("3 failures", prompt)
        self.assertIn("t/test_x.py", prompt.split("<test_files_touched>")[1].split("</")[0])

    def test_model_and_effort_from_git_config(self):
        self.git("config", "aicommit.model", "claude-sonnet-5-5")
        self.git("config", "aicommit.effort", "high")
        self.write("x", "1\n")
        self.git("add", "x")
        self.run_tool(SCRIPT, "y\nclaude\nn\n")
        with open(os.path.join(self.stub_dir, "args")) as f:
            args = f.read().splitlines()
        self.assertEqual(args[args.index("--model") + 1], "claude-sonnet-5-5")
        self.assertEqual(args[args.index("--effort") + 1], "high")
        self.assertEqual(args[args.index("--tools") + 1], "")

    def test_conflicting_flag_is_refused(self):
        self.write("x", "1\n")
        self.git("add", "x")
        out = self.run_tool(f"{SCRIPT} -F /dev/null", "y\n")
        self.assertIn("EXIT=2", out)
        self.assertIn("drop -F", out)

    def test_zsh_wrapper_routes_only_ai_commits(self):
        self.write("x", "1\n")
        self.git("add", "x")
        out = self.run_tool(
            f"zsh -fc 'source {ZSH_WRAPPER}; git status --porcelain; "
            f"git commit -m \"via zsh\" --ai'", "y\nclaude\ny\n")
        self.assertIn("A  x", out)          # plain git still works
        self.assertIn("EXIT=0", out)
        self.assertIn("via zsh", self.prompt())
        self.assertEqual(self.subjects()[0], "feat(demo): add greeting")

    def test_plain_commit_untouched_by_wrapper(self):
        self.write("x", "1\n")
        self.git("add", "x")
        self.run_tool(f"zsh -fc 'source {ZSH_WRAPPER}; git commit -qm \"plain\"'", "")
        self.assertEqual(self.subjects()[0], "plain")
        self.assertFalse(os.path.exists(os.path.join(self.stub_dir, "prompt")))


    # ---- consent and server choice -------------------------------------

    def test_declining_sends_nothing_and_skips_tests(self):
        self.git("config", "aicommit.testCommand", "touch ran-tests")
        self.write("x", "1\n")
        self.git("add", "x")
        out = self.run_tool(f"{SCRIPT} -m note", "n\n")
        self.assertIn("Send 1 file(s)", out)
        self.assertIn("Nothing sent, nothing committed", out)
        self.assertIn("EXIT=1", out)
        self.assertFalse(os.path.exists(os.path.join(self.stub_dir, "prompt")))
        self.assertFalse(os.path.exists(os.path.join(self.repo, "ran-tests")))

    def test_server_by_number_and_reasks_on_unknown(self):
        self.write("x", "1\n")
        self.git("add", "x")
        out = self.run_tool(SCRIPT, "y\ngpt\n1\ny\n")
        self.assertEqual(out.count("Which AI server?"), 2)
        self.assertIn("sending to Anthropic", out)
        self.assertIn("EXIT=0", out)

    def test_quitting_at_server_question(self):
        self.write("x", "1\n")
        self.git("add", "x")
        out = self.run_tool(SCRIPT, "y\nq\n")
        self.assertIn("Nothing sent", out)
        self.assertFalse(os.path.exists(os.path.join(self.stub_dir, "prompt")))

    def test_copilot_gets_one_shot_silent_prompt(self):
        stub = os.path.join(self.stub_dir, "copilot")
        with open(stub, "w") as f:
            f.write('#!/bin/sh\nprintf "%s\\n" "$@" > "$STUB_DIR/args"\n'
                    'printf "fix: via copilot\\n\\nStatus: stable - small\\n"\n')
        os.chmod(stub, 0o755)
        self.git("config", "quirky-ai.copilotModel", "gpt-x")
        self.write("x", "copilot-was-here\n")
        self.git("add", "x")
        out = self.run_tool(f"QUIRKY_AI_COPILOT={stub} {SCRIPT} -m note", "y\ncopilot\ny\n")
        self.assertIn("EXIT=0", out)
        self.assertEqual(self.subjects()[0], "fix: via copilot")
        with open(os.path.join(self.stub_dir, "args")) as f:
            args = f.read()
        self.assertTrue(args.startswith("-p\n"))
        self.assertIn("You write git commit messages", args)   # system prompt inlined
        self.assertIn("+copilot-was-here", args)
        for flag in ("\n-s\n", "\n--no-ask-user\n", "\n--model\ngpt-x"):
            self.assertIn(flag, args)

    def test_personal_server_round_trip(self):
        seen = {}

        class Handler(http.server.BaseHTTPRequestHandler):
            def do_POST(self):
                seen["path"] = self.path
                seen["auth"] = self.headers.get("Authorization")
                seen["body"] = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
                reply = json.dumps({"choices": [{"message": {
                    "role": "assistant", "content": "docs: from my server\n\nStatus: stable - docs"}}]})
                self.send_response(200)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(reply.encode())

            def log_message(self, *a):
                pass

        server = http.server.HTTPServer(("127.0.0.1", 0), Handler)
        threading.Thread(target=server.serve_forever, daemon=True).start()
        try:
            self.git("config", "quirky-ai.serverUrl", f"http://127.0.0.1:{server.server_port}/v1/")
            self.git("config", "quirky-ai.serverModel", "my-coder")
            self.write("x", "hello server\n")
            self.git("add", "x")
            out = self.run_tool(f"QUIRKY_AI_SERVER_KEY=s3cret {SCRIPT} -m note", "y\npersonal\ny\n")
        finally:
            server.shutdown()
            server.server_close()
        self.assertIn("EXIT=0", out)
        self.assertIn("your server at http://127.0.0.1", out)
        self.assertEqual(self.subjects()[0], "docs: from my server")
        self.assertEqual(seen["path"], "/v1/chat/completions")
        self.assertEqual(seen["auth"], "Bearer s3cret")
        body = seen["body"]
        self.assertEqual(body["model"], "my-coder")
        self.assertEqual(body["messages"][0]["role"], "system")
        self.assertIn("+hello server", body["messages"][1]["content"])

    def test_personal_server_not_set_up(self):
        self.write("x", "1\n")
        self.git("add", "x")
        out = self.run_tool(SCRIPT, "y\npersonalserver\n")
        self.assertIn("quirky-ai.serverUrl", out)
        self.assertEqual(len(self.subjects()), 1)


if __name__ == "__main__":
    unittest.main()
