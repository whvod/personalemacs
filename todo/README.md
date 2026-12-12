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

Worked through roughly in this order: each step makes the next easier.

### Needs a check

- [ ] **Right-click in Claude / ansi-term pasted on its own; random pastes; unwanted text in the clipboard; can't copy from Claude to ansi-term.** Want: right-click asks Copy or Paste, like a normal IDE. *Fix in, needs a check after `SPC q r`:* dragging only selects; right-click opens a menu with **Copy** (greyed out if nothing is selected) and **Paste "preview of the clipboard…"**; middle-click no longer pastes in terminals (likely source of the stray `grep` text). Claude's terminal still can't write to the clipboard itself (`eat-enable-kill-from-terminal nil`), and `~/clipboard-history.txt` logs which command copied each entry.
- [ ] **`SPC q r` should bring back the Claude sessions that were running.** *Fix in, needs a check:* before restarting, the folder and conversation id of each Claude are saved; after restart each is started again with `claude --resume <id>`. `SPC q q` saves nothing.
- [ ] **Git aliases open their output in Emacs** from a `/tmp` folder (`git last / since / unpushed / staged / summary` → `/tmp/git-view/`, with headers and diff navigation). Done in `e284ba2`, to be tested.

### Step 1: Claude terminal

- [ ] Getting to the top of the chat is clunky: used to a scroll bar or a quick Vim jump. What do you suggest? Scrolling with the touchpad is also jumpy.

### Step 2: speed

- [ ] Speed up Emacs: writing in todo.md is super slow. (Before the .md autocomplete below, or that gets slower still.)

### Step 3: windows and layout

- [ ] With two small windows and one big one, toggle/rotate which one is big. (Check first: `SPC w r` rotate, `SPC w m` maximize.)
- [ ] On boot: top left Claude CLI, bottom left terminal, top right a file explorer that can change Claude's folder, bottom right up to you (maybe tamagotchi, or recent files + file explorer). Cursor starts in the file explorer.

### Step 4: one repo, setup from zero, clean docs

- [ ] Combine github.com/whvod/personalemacs and github.com/whvod/home-config (redundant, can all go together); never include API keys. Create a setup folder and docs for going from a fresh Linux Mint install to exactly this setup: curl-install Claude, vim plugins, Emacs, Spacemacs, .zshrc themes, everything, plus a Python script that sets it all up. Don't miss small details that would stop the setup. Clean up the Emacs readme: there are two READMEs (one here, one level up), which is confusing. Organize the folders so it's quick to download and docs / features / issues are cleanly separated.
- [ ] Add line items to the Emacs README.md.
- [] issue: docs for the pet in spacemacs needs to be organized away, that is but one feature in the many things we have goin gon

### Step 5: markdown workflow

- [ ] Create a template for .md files.
- [ ] .md files open in a code-editor view; preview is optional. Heavy autosuggestions: finish things like `- [ ]`, keep predicting what I'll write next. Goes with the template.
- [ ] Turn issues/text in Emacs (like this list) into real GitHub issues, with a small popup asking whether to split a list like this one into separate issues. Needs the template first, and `gh auth login`.

### Ideas

- [ ] Git aliases launch an entirely new Emacs session with a nice, fully featured git view that clearly shows what's going on. Maybe a new alias: a supercharged git status/summary.
- [ ] 3-way merge + Claude (not started).

## questions
- are we in learn mode? would be nice to know what mode we are in at a glance in claude
- how does the git since work?  git has built in parse for time
- can we add the new git aliases to commands at the top when we run git -h?
- can we add some auto backup option to files? what kind of system can we use to tag files that we want to auto add/commit( with the custom git ai feature we made), and push?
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
- [x] Multiple Claude windows go half black (`91f3849`, `1c8de34`)
- [x] Pasting from a bash terminal into Claude came through as straight lines (`term-suppress-hard-newline t`); closed for now
- [x] ESC couldn't close `/btw` in Claude (ESC now reaches Claude; copy mode is `C-c C-j`); closed for now
- [x] Custom git commands (`git summary / unpushed / staged / last / since`, `abd5c10`)
- [x] `SPC '` covered the whole bottom half; terminal now opens in the current window, and landscape splits go side by side (`e284ba2`)
- [x] Boot Emacs with ansi-term on the bottom, home on top, window snapped to the left of the screen
- [x] Emacs functionality from inside ansi-term (e.g. pull up the SPC menu to run Claude)
- [x] `C-r` history search in ansi-term
- [x] `set -o vi` in ansi-term
