# todo/: quirkyFeatures backlog

Each file is a GitHub issue draft: the first line is the title, the rest is the body.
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

| # | feature | status |
|---|---|---|
| — | Tamagotchi (`quirky/cursed-gotchi.el`) | **done** on `quirkyFeatures` |
| — | `git commit --ai` detailed messages (`quirky/git-ai-commit`) | **done** on `quirkyFeatures` |
| 01 | [Rubber-duck AI](01-rubber-duck.md) | todo |
| 02 | [Custom `zone` screensavers](02-zone-screensavers.md) | todo |
| 03 | [Haiku commit messages](03-haiku-commits.md) | todo |
| 04 | [Integrate claude and copilot into emacs] | todo
| 05 | [fix ansi-term in terminal] (vim doesnt work, vim command in emacs can just open up the macs editor, ctrl + r does not work to search, and set -o vi does not work) | todo |
| 06 | [fix rubber duck] (unfishined) 
Rubber duck in the pet:
- Opt-in: it's off until you turn it on with D in the pet window, or say yes the first time you press SPC o t.
- Nudge: with duck mode on, after 20 minutes of editing a file without saving, the pet pops up and offers to talk. Nothing is sent at that point.
- Chat (SPC o t, or t in the pet window): it asks "Send foo (N lines of file) to an AI server? (y/n)", then "Which AI server? (claude, copilot, personalserver)", then "What's going wrong?". After that the duck replies with one short question at a time in the minibuffer. Press Enter on an empty line to end the chat.
- If you say no: the duck still asks you its built-in questions, and nothing leaves Emacs.

git commit --ai: before anything is sent it asks "Send N file(s), X KB of diff… to an AI server? (y/n)", then which server. Your test command only runs after you say yes.

What's not finished:
- Copilot and personalserver are untested for real. The tests use a fake Copilot and a fake local server. To use Copilot, install it (npm install -g @github/copilot) and run copilot login. For your own server, run git config --global quirky-ai.serverUrl http://HOST:PORT/v1 and git config --global quirky-ai.serverModel MODEL.
- The README in quirky/ doesn't describe the duck or the server question yet.
- The to-do list still has the rubber duck marked as "todo", and has a new item 04 that someone else added, which I left alone.
- No unit tests yet for ai_backends.py on its own. It's only tested through the two tools.
| todo |
| 07 | [j/k (up/down arrow) fix for Claude's menus doesn't work](07-claude-menu-arrows.md) — pet ignores arrows in Claude's terminal for now | todo |





# copying frmo ans-term not working DONE
# boot up emacs with ansi-term, on the bottom, home on the top, and the window should e bsnapped the left side of screen on boot up DONE
# make claude work in asni term or, allow me to still have some emacs functinoality when im in pure ansi-term mode, for example, i love how it works not but maybe a triple space  it can pull up the space options so i can run claude DONE
## DONE

# enable ctrl-r for searching on on ansi term. DONE
# enable set -o vi in asni-term DONE
