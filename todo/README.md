# todo/: quirkyFeatures backlog

Each numbered file is a GitHub issue draft: the first line is the title, the rest is the body.
They live here because `gh` isn't logged in on this machine yet. To file them all:

```sh
gh auth login -h github.com
cd ~/git/personalemacs
for f in todo/[0-9]*.md; do
  gh issue create --repo whvod/personalemacs \
    --title "$(sed -n '1s/^# //p' "$f")" \
    --body "$(tail -n +3 "$f")"
done
```

## Features

| #  | feature | status |
|----|---------|--------|
| —  | Tamagotchi (`quirky/cursed-gotchi.el`) | **done** on `quirkyFeatures` |
| —  | `git commit --ai` detailed messages (`quirky/git-ai-commit`) | **done** on `quirkyFeatures` |
| 01 | [Rubber-duck AI](01-rubber-duck.md) | in progress (see [06](#06-finish-the-rubber-duck)) |
| 02 | [Custom `zone` screensavers](02-zone-screensavers.md) | todo |
| 03 | [Haiku commit messages](03-haiku-commits.md) | todo |
| 04 | Integrate Claude and Copilot into Emacs | todo |
| 05 | Fix ansi-term: vim doesn't work (a `vim` command could just open the file in Emacs) | todo |
| 06 | Finish the rubber duck — [notes below](#06-finish-the-rubber-duck) | todo |
| 07 | [j/k (up/down arrow) fix for Claude's menus doesn't work](07-claude-menu-arrows.md) — pet ignores arrows in Claude's terminal for now | todo |

## Open issues

- [ ] **Multiple Claude windows go half black.** With several Claude sessions open in Emacs, windows sometimes render half black: can't scroll to find the input prompt or read the text without moving or deleting windows. Fix the cause rather than adding a "quick clear" feature. *Discuss before implementing.*
- [ ] **Unwanted text in the clipboard.** Only copy on explicit copy commands or right-click → Copy, especially while talking to the Claude CLI. Right-clicking code from vim pasted in `crunch for 18s done 12:27` instead.
- [ ] **Pasting from a bash terminal into the Claude CLI** in Emacs comes through as straight lines.

## 06: finish the rubber duck

How it works now:

- **Opt-in:** off until you turn it on with `D` in the pet window, or say yes the first time you press `SPC o t`.
- **Nudge:** with duck mode on, after 20 minutes of editing a file without saving, the pet pops up and offers to talk. Nothing is sent at that point.
- **Chat** (`SPC o t`, or `t` in the pet window): asks "Send foo (N lines of file) to an AI server? (y/n)", then "Which AI server? (claude, copilot, personalserver)", then "What's going wrong?". The duck then replies with one short question at a time in the minibuffer. Enter on an empty line ends the chat.
- **If you say no:** the duck still asks its built-in questions, and nothing leaves Emacs.
- **`git commit --ai`:** before anything is sent it asks "Send N file(s), X KB of diff… to an AI server? (y/n)", then which server. The test command only runs after you say yes.

Still to do:

- [ ] Copilot and personalserver are untested for real (tests use a fake Copilot and a fake local server).
  - Copilot: `npm install -g @github/copilot`, then `copilot login`.
  - Own server: `git config --global quirky-ai.serverUrl http://HOST:PORT/v1` and `git config --global quirky-ai.serverModel MODEL`.
- [ ] `quirky/README.md` doesn't describe the duck or the server question yet.
- [ ] Unit tests for `ai_backends.py` on its own (it's only tested through the two tools).

## Done

- [x] Copying from ansi-term
- [x] Boot Emacs with ansi-term on the bottom, home on top, window snapped to the left of the screen
- [x] Emacs functionality from inside ansi-term (e.g. pull up the SPC menu to run Claude)
- [x] `C-r` history search in ansi-term
- [x] `set -o vi` in ansi-term
