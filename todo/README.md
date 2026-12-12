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

- [ x] **Multiple Claude windows go half black.** With several Claude sessions open in Emacs, windows sometimes render half black: can't scroll to find the input prompt or read the text without moving or deleting windows. Fix the cause rather than adding a "quick clear" feature. *Discuss before implementing.* *Fix in, needs a check after restarting Emacs:* claude-code-ide kept a terminal's old row count when only its window's height changed (`claude-code-ide-prevent-reflow-glitch`), and its width check was shared between sessions; now turned off, so each terminal always matches its window. If Claude's output now jumps or repeats on resize, try `claude-code-ide-no-flicker t` next. *Second fix in:* a scrolled Claude window could start partway down Claude's screen (chat on top, black below); it now snaps back to the top of the screen (`my/eat-keep-screen-in-view`).
- [ ] **Unwanted text in the clipboard.** Only copy on explicit copy commands or right-click → Copy, especially while talking to the Claude CLI. Right-clicking code from vim pasted in `crunch for 18s done 12:27` instead. *Fix in, needs a check:* Claude's terminal can no longer write to the clipboard (`eat-enable-kill-from-terminal nil`); `~/clipboard-history.txt` now logs which command copied each entry.
- [ ] **Pasting from a bash terminal into the Claude CLI** in Emacs comes through as straight lines. *Fix in, needs a check:* ansi-term no longer hard-wraps long lines (`term-suppress-hard-newline t`, affects new output only).
- [ ] **Can't copy from Claude to ansi-term.** Try: `C-c C-j` in Claude (copy mode), select (drag or `v`), `y` / `C-S-c` / right-click, then `C-y` in ansi-term. *Fix in, needs a check:* dragging over text in Claude did copy it, but Claude's redraws dropped the highlight, so right-click saw no selection and pasted it straight back (`iiij`). Right-click now remembers a fresh drag-copy and only confirms it.
- [] on boot up bottom left terminal, top let should be cli. top right: file explorer that can chagne claudes location. bottom
- [] speed up emacs, writnig in todo.md is super slow
  right. up to you, maybe tamgatchi. ensure that the cursor starts at the filer exploer.
  maybe the bottom right should be recent files + file explorer.

- [] add line items to emacs readme.md
- [] create template for .md files
- [] if a scenario when i have two small windows and one big one. how can i toggle/switch between them so i can make oen window larger, rotating them per say
- [] after  running /btw i cannot get back to a normal claude, cannot hit esc to leave to the btw meaning i have to restart the claude ssions. *Fix in, needs a check:* ESC in Claude's terminal used to switch Vim to normal state, so Claude never got it. In insert state ESC now goes to Claude; copy mode moved to `C-c C-j` (or `C-S-c` with nothing selected), like ansi-term.
- [] make custom git commands
- [] 3 way merge  + claude .. (idea)
- [] after splitting a windo with spc w -, i ran spc - and expected a terminal to replae the window instead, the terminal is covering the whole bottom half of the screen. i have a continued preference for buffers to be shown verticall first over horiszontally when my screen is set up landscape
- [] new git aliases should launch the output into a temporary folder in like a /tmp/ area so i can use emacs to look through it well, there should be additional formatting if we can afford it
- [] claude is still getting things pasted in sem irandombly, i dont know if was rigt click or middle click but it was somehting that pushed in grep  command a bunch. i want to confirm a psate with right click then paste like a normal ide
- []  getting to the top of the chat is kind of clunky, normally im used to a scroll bar or a quick vim jump, what do you suggest?. also scrolling is kind fo jumpy whe nusing the touchpad
- [] .md files should be in a code editor format, preview of the md should be an optional thing so i can view the md, the code editor format should have heavy heavy auto suggestions that will finish things like "- []" or constantly be suggesting / prediicting what im going to write next. this will go well with the template ill eventually start doing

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
- [x] Boot Emacs with ansi-term on the bottom, home on top, window snapped to the left of the screen
- [x] Emacs functionality from inside ansi-term (e.g. pull up the SPC menu to run Claude)
- [x] `C-r` history search in ansi-term
- [x] `set -o vi` in ansi-term
