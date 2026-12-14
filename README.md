# personalemacs

My whole Linux setup in one repo: Spacemacs (vim style) with Claude Code
inside it, zsh + oh-my-zsh, Vim, custom git commands, LaTeX, Code Composer
Studio for C2000, and a few toys.
Everything is tested on Linux Mint 22.3 with GNU Emacs 29.3.

## Set up a new machine

```sh
sudo apt update && sudo apt install -y git
git clone https://github.com/whvod/personalemacs.git ~/git/personalemacs
python3 ~/git/personalemacs/setup/setup.py --dry-run   # what it will do
python3 ~/git/personalemacs/setup/setup.py             # do it
```

On Windows the same setup runs inside WSL2, and Code Composer Studio
installs natively: see [docs/setup.md#windows](docs/setup.md#windows).
Step by step, and what to do by hand afterwards: [docs/setup.md](docs/setup.md).

## What's where

| folder | what |
|---|---|
| [`home/`](home/) | dotfiles, laid out as they sit in `~` (`.spacemacs`, `.zshrc`, `.vimrc`, ...). Setup symlinks each one into `~`. |
| [`setup/`](setup/) | `setup.py`: zero to this machine |
| [`docs/`](docs/) | [setup](docs/setup.md), [cheat sheet](docs/cheatsheet.md) of keys and commands, [learning notes](docs/learn-notes.md) |
| [`git/`](git/) | feature: custom git commands (`git summary`, `last`, `since`, ...) |
| [`ide/`](ide/) | feature: `ccs.sh`, Code Composer Studio builds and board loads from the command line (ide-mode's `SPC a i b` / `r`, and Claude) |
| [`quirky/`](quirky/) | feature: the pet, `git commit --ai`, the rubber duck ([README](quirky/README.md)) |
| [`issues/`](issues/) | the backlog, [`TODO.org`](issues/TODO.org), and GitHub issue drafts |
| `.unit_tests/`, `.githooks/`, `.github/` | tests, the pre-push gate, GitHub Actions |

API keys never go in the repo: they live in `~/.secrets.zsh`, which
`.zshrc` reads.

## Tests

`.unit_tests/run.sh` runs light checks that the features are still there
and nothing big is broken (about 10 s):

- **syntax:** every script parses (sh, zsh, Python, the git alias file)
- **git commands:** each alias run against a throwaway repo with a fake GitHub
- **.spacemacs:** reads cleanly, features defined and bound, a few
  functions run on their own (plain `emacs -Q`, no Spacemacs needed)
- **setup:** `setup.py` against a throwaway home folder: dry run changes
  nothing, keys leave `.zshrc`, links and backups, a second run does nothing
- **quirky:** the pet and `git commit --ai` tests

Where they run:

- **GitHub Actions** (`.github/workflows/tests.yml`): every push to
  `develop` or `master`; the result shows as a tick or cross on GitHub.
- **pre-push hook** (`.githooks/pre-push`): a push to `master` is refused
  unless the tests pass on that exact commit. Other branches push freely.

Flow: work on `develop`, push, check the tick on GitHub, then
`git switch master && git merge develop && git push`.
