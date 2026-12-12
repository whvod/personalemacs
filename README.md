### personal spacemacs

2026 baseline: GNU Emacs 29.3, Spacemacs `develop`, vim editing style.
`.spacemacs` here is the live config (layers: python, javascript, latex + pdf-tools, lsp, markdown, git, helm, treemacs).

(The vendored `.emacs.d/` is the old 2018-era Spacemacs snapshot from the emacs 26.1 / ubuntu 16.04 days; the live `~/.emacs.d` is a fresh clone of upstream Spacemacs.)

## Set up a new machine

This repo is the one copy of my config; the home folder only points at it.

```sh
git clone https://github.com/whvod/personalemacs.git ~/git/personalemacs

# Emacs: ~/.spacemacs is a link to the repo file
ln -sf ~/git/personalemacs/.spacemacs ~/.spacemacs

# git: load my custom commands (git/aliases.gitconfig)
git config --global include.path '~/git/personalemacs/git/aliases.gitconfig'

# tests before every push to master (.githooks/pre-push)
git -C ~/git/personalemacs config core.hooksPath .githooks

# zsh: `git commit --ai` (add to ~/.zshrc)
[[ -r ~/git/personalemacs/quirky/ai-commit.zsh ]] && source ~/git/personalemacs/quirky/ai-commit.zsh
```

## Tests

`.unit_tests/run.sh` runs light checks that the features are still there
and nothing big is broken (about 10 s):

- **syntax:** every script parses (sh, zsh, Python, the git alias file)
- **git commands:** each alias run against a throwaway repo with a fake GitHub
- **.spacemacs:** reads cleanly, features defined and bound, a few
  functions run on their own (plain `emacs -Q`, no Spacemacs needed)
- **quirky:** the pet and `git commit --ai` tests

Where they run:

- **GitHub Actions** (`.github/workflows/tests.yml`): every push to
  `develop` or `master`; the result shows as a tick or cross on GitHub.
- **pre-push hook** (`.githooks/pre-push`): a push to `master` is refused
  unless the tests pass on that exact commit. Other branches push freely.

Flow: work on `develop`, push, check the tick on GitHub, then
`git switch master && git merge develop && git push`.

## Cheat sheet

Details and the reasons behind each one are in comments next to the
config itself (`.spacemacs`, `git/aliases.gitconfig`). What I've learned
along the way is in [learn/notes.md](learn/notes.md).

### git (`git/aliases.gitconfig`)

Add `--stat` to any of these for just the files. In a terminal they open
in Emacs, saved under `/tmp/git-view/` (`git/view.sh`): diffs in diff-mode
with the commits and files listed on top, the summary as an Org outline.
Piped (`git last | grep foo`) or with `GIT_VIEW=term`, they print as usual.

In a git view: `TAB` / `S-TAB` next / previous hunk, `}` / `{` next /
previous file, `RET` open that line in the real file, `q` close
(org summary: `TAB` folds a section).

| command | shows |
|---|---|
| `git summary` | one screen: branch, ahead/behind GitHub, staged / not staged / untracked files, unpushed commits |
| `git unpushed` | everything GitHub doesn't have yet: unpushed commits + uncommitted edits |
| `git staged` | what the next commit will contain |
| `git last [N]` | what the last N commits changed, as one diff (default 1) |
| `git since <when>` | everything changed since a time: `git since yesterday`, `git since "2 hours ago"`. Write units in full (`minutes`, not `min`); words git doesn't know get BAD INPUT + suggestions |
| `git commit --ai` | Claude writes a detailed commit message; commits only on y |

### Claude terminal (`SPC a c ...`)

| key | does |
|---|---|
| `SPC a c c` / `t` | start Claude / show-hide its window |
| `Esc` | goes to Claude: stop a reply, close `/btw`, cancel a menu |
| `C-<end>` / `C-<home>` | jump to the bottom / top of Claude's output |
| `C-c C-j` | copy mode: `v` / `y` / hjkl; `i` to type again |
| `C-y`, right-click | paste (right-click copies when something is selected) |
| `M-m` | the SPC menu while typing in Claude |
| `/exit` | end the Claude session |

### ansi-term (`SPC '`)

| key | does |
|---|---|
| `SPC '` | terminal in this window; again to go back (`M-m '` from inside it) |
| `Esc`, `C-r`, `C-w`... | go to the shell (zsh vi mode, history search) |
| `SPC SPC SPC` or `M-m` | the SPC menu |
| `C-S-c` | copy the selection (copy mode if nothing is selected) |
| `C-c C-j` / `i` | copy mode / back to typing |

### Pet (`quirky/cursed-gotchi.el`)

| key | does |
|---|---|
| `SPC o g` / `SPC o G` | pet window / stats in one line |
| `SPC o t` | rubber duck (asks before sending anything) |

## Features


The pet is a purple pixel-art cursed spirit named Nomi, drawn in the same chunky blocky style as the Claude Code mascot:
- Saving feeds it. A save made within 30 seconds of the last meal is only a snack with no XP, so spamming :w doesn't level it.
- It gets hungry. Hunger drops while Emacs runs. While Emacs is closed it sleeps and gets hungry at half the rate. It can starve, but it can't die.
- Arrow keys upset it. Each one costs mood, makes it sulk with narrowed grey eyes, and triggers a complaint like "hjkl. We talked about this." Using hjkl makes it a little happier. A sad pet earns XP more slowly, so arrow keys delay its evolution.
- Evolutions: egg with one cursed eye → Grub (level 3) → Inventory Wyrm with a sword in its mouth, after Toji's worm (level 6) → Gojo (level 10). The Gojo form now and then lifts the blindfold to show blue eyes, and each evolution plays a "Domain Expansion" starfield. The art is my own pixel take, not traced from the show. quirky/assets/evolution.png shows all four forms.
- Keys: SPC o g opens the pet window and SPC o G shows its stats in one line. In the window: p pet, hjkl play, v preview every form (to see Gojo now), d replay the Domain Expansion, r rename. The mode line also shows its face, level and hunger.
