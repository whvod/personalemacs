# Setup: from a fresh machine to this one

Tested on Linux Mint 22.3 (based on Ubuntu 24.04) with GNU Emacs 29.3.
On Windows, see [Windows](#windows): the same Linux setup runs inside WSL2.

## The short way

Open a terminal (bash, the default) and run:

```sh
sudo apt update && sudo apt install -y git
git clone https://github.com/whvod/personalemacs.git ~/git/personalemacs
cd ~/git/personalemacs
python3 setup/setup.py --dry-run     # read what it will do; changes nothing
python3 setup/setup.py               # do it
```

It asks for your password (sudo for packages, `chsh` for the shell). It runs
each step below in order and skips the ones that are already done, so if
one fails (no network, say) fix the cause and run it again. Anything in `~`
it would replace is moved to `~/.dotfiles-backup/<date-time>/` first.

```sh
python3 setup/setup.py --list            # which steps are done
python3 setup/setup.py --only links,git  # just some steps
python3 setup/setup.py --skip latex      # TeX Live is ~5 GB / 30-60 min
python3 setup/setup.py --skip ccs        # no Code Composer Studio
python3 setup/setup.py --skip fingerprint  # password only for sudo and login
python3 setup/setup.py --os windows --dry-run   # preview the Windows plan
```

The repo **must** live at `~/git/personalemacs`: the git aliases,
`.zshrc` and `.spacemacs` refer to that path. Cloned somewhere else, setup
links `~/git/personalemacs` to it.

Then the steps that need you are at the end of this page:
[after the script](#after-the-script).

## What each step does (and how to do it by hand)

### 1. repo-path

The repo at `~/git/personalemacs` (see above).

### 2. apt: system packages

```sh
sudo apt install -y git curl wget zsh vim xclip ripgrep gh python3 python3-pip \
  perl unzip fontconfig emacs fonts-dejavu-core \
  build-essential autoconf automake pkg-config \
  libpoppler-glib-dev libpoppler-private-dev libpng-dev zlib1g-dev \
  clangd gdb tesseract-ocr qutebrowser
```

- `emacs`: Mint 22's is 29.3, the version this config is tested on.
- `xclip`: zsh's vi-mode `y` / `p` use the system clipboard through it.
- `fonts-dejavu-core`: Claude's box-drawing characters (`─ │ ┌`) come from
  DejaVu Sans Mono. Space Mono has none, and the fallback font's wider
  glyphs pushed Claude's input box off screen.
- `build-essential` … `zlib1g-dev`: pdf-tools builds its PDF server
  (`epdfinfo`) the first time you open a PDF in Emacs.
- `gh`: GitHub CLI, used to log in for `git push` and to file issues.
- `clangd`, `gdb`: C in ide-mode (`SPC a i`): completion, errors as you
  type and go-to-definition; `SPC a i d` debugs in gdb.
- `tesseract-ocr`: reads the text in pictures pasted to the AI pane
  (`SPC a i p`, `SPC a i o`).
- `qutebrowser`: the web browser, driven with vim keys. Its settings are
  `home/.config/qutebrowser/config.py` (the links step puts them in
  place); keys in the [cheat sheet](cheatsheet.md#qutebrowser).

### 3. fonts: Space Mono

The Emacs font (`dotspacemacs-default-font` in `home/.spacemacs`):

```sh
mkdir -p ~/.local/share/fonts/SpaceMono && cd ~/.local/share/fonts/SpaceMono
for s in Regular Bold Italic BoldItalic; do
  curl -fsSLO "https://raw.githubusercontent.com/google/fonts/main/ofl/spacemono/SpaceMono-$s.ttf"
done
fc-cache -f
```

### 4. oh-my-zsh

```sh
RUNZSH=no CHSH=no sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended --keep-zshrc
```

`--keep-zshrc` because ours comes from `home/.zshrc` (step 7). The theme,
`nebirhos`, ships with oh-my-zsh.

### 5. shell: zsh as the login shell

```sh
chsh -s "$(which zsh)"     # takes effect at your next login
```

### 6. secrets: `~/.secrets.zsh`

API keys never go in the repo. `home/.zshrc` sources `~/.secrets.zsh` if it
exists. The file is yours only (`chmod 600`) and never committed (`.gitignore`
also refuses `.secrets*`). If an old `~/.zshrc` has `export ..._KEY=` /
`_TOKEN=` / `_SECRET=` / `_PASSWORD=` lines, setup moves them there before
step 7 replaces it, and prints only the names.

```sh
touch ~/.secrets.zsh && chmod 600 ~/.secrets.zsh
echo 'export ANTHROPIC_API_KEY="sk-ant-..."' >> ~/.secrets.zsh   # gptel chat in Emacs
```

### 7. links: dotfiles into `~`

Every file in `home/` gets a symlink at the same place in `~`, so editing
`~/.zshrc` edits the repo's file:

| in `~` | → repo file | what it is |
|---|---|---|
| `.spacemacs` | `home/.spacemacs` | the Spacemacs config |
| `.zshrc` | `home/.zshrc` | oh-my-zsh, vi mode, big shared history, Emacs terminal dir tracking |
| `.zsh-clipboard.zsh` | `home/.zsh-clipboard.zsh` | vi-mode `y` / `p` use the system clipboard |
| `.vimrc` | `home/.vimrc` | Vundle plugins, Monokai, no swap files |
| `.vim/sparkup-py3` | `home/.vim/sparkup-py3` | runs the sparkup plugin with python3 |
| `.claude/keybindings.json` | `home/.claude/keybindings.json` | Claude Code: `j` / `k` in yes/no prompts |
| `.config/qutebrowser/config.py` | `home/.config/qutebrowser/config.py` | qutebrowser: vim keys, text boxes edited in Emacs |

By hand, for one file: `ln -s ~/git/personalemacs/home/.zshrc ~/.zshrc`
(move the old one aside first).

### 8. git

```sh
git config --global include.path '~/git/personalemacs/git/aliases.gitconfig'   # git summary, last, since...
git -C ~/git/personalemacs config core.hooksPath .githooks                     # tests before pushing to master
git config --global user.name "..." && git config --global user.email "..."
```

### 9. spacemacs

```sh
git clone --branch develop https://github.com/syl20bnr/spacemacs ~/.emacs.d
```

A `~/.emacs` or `~/.emacs.el` would be read instead of Spacemacs: setup moves
them to the backup folder.

### 10. vim

```sh
git clone https://github.com/VundleVim/Vundle.vim.git ~/.vim/bundle/Vundle.vim
vim +PluginInstall +qall
```

### 11. claude: Claude Code

```sh
curl -fsSL https://claude.ai/install.sh | bash
```

It installs into `~/.local/bin`, which `home/.zshrc` puts on the `PATH`.

### 12. texlab

The LaTeX language server (completion and errors in `.tex` files):

```sh
curl -fsSL https://github.com/latex-lsp/texlab/releases/latest/download/texlab-x86_64-linux.tar.gz \
  | tar -xz -C ~/.local/bin texlab
```

### 13. latex: TeX Live

Full scheme without documentation (~5 GB), installed as you (no sudo) into
`~/texlive/<year>`, with its programs linked into `~/.local/bin`:

```sh
mirror=https://mirrors.mit.edu/CTAN    # mirror.ctan.org picks a random one; some fail TLS checks
cd /tmp && curl -fsSLO $mirror/systems/texlive/tlnet/install-tl-unx.tar.gz
tar -xzf install-tl-unx.tar.gz && cd install-tl-2*
cat > texlive.profile <<EOF
selected_scheme scheme-full
TEXDIR $HOME/texlive/$(date +%Y)
TEXMFHOME $HOME/texmf
instopt_adjustpath 1
tlpdbopt_sys_bin $HOME/.local/bin
tlpdbopt_install_docfiles 0
tlpdbopt_install_srcfiles 0
instopt_letter 1
EOF
perl install-tl --profile=texlive.profile --location=$mirror/systems/texlive/tlnet
```

Add packages later with `tlmgr install <name>`.

### 14. fingerprint: the ThinkPad's reader, for sudo and login

Only on a machine with the `06cb:00a2` reader (`lsusb`; ThinkPad L380 Yoga),
and optional: `--skip fingerprint`. libfprint has no driver for it, so
`setup/fingerprint.sh` installs an unmerged one
([python-validity PR #261](https://github.com/uunicorn/python-validity/pull/261))
at a fixed commit, behind open-fprintd with a security patch
(`setup/fingerprint.patch`).

```sh
sudo setup/fingerprint.sh install
sudo fprintd-enroll -f right-index-finger $USER   # six touches, moving a little
fprintd-verify                # a miss now and then is normal
fprintd-verify                # with another finger: must say verify-no-match
sudo setup/fingerprint.sh on  # setup.py does this too
```

- The password always works; `sudo` asks for it after a missed touch or 10 s.
- `sudo setup/fingerprint.sh off` goes back to password only, `uninstall`
  removes everything.
- `enroll-failed` after six good touches: that finger is already enrolled.
  Run `fprintd-delete $USER` first.
- Logging in by finger doesn't unlock the keyring: it asks for the password.
- The reader must be paired with this laptop (it is if Windows ever ran on it).

### 15. ccs: Code Composer Studio 12.8.1 (C2000)

Skipped if `~/ti/ccs1281` (or `/opt/ti/ccs1281`) already has CCS. TI tests
CCS on Ubuntu up to 22.04; on 24.04 it works with three extra packages, one
of which (`libtinfo5`) is gone from 24.04 and comes from 22.04:

```sh
sudo apt install -y libc6-i386 libusb-0.1-4
cd ~/Downloads && curl -fsSLO http://archive.ubuntu.com/ubuntu/pool/universe/n/ncurses/libtinfo5_6.3-2ubuntu0.4_amd64.deb
sha256sum libtinfo5_6.3-2ubuntu0.4_amd64.deb   # ced0914b...5495a28, from Ubuntu's package index
sudo apt install -y ./libtinfo5_6.3-2ubuntu0.4_amd64.deb
```

Then the offline installer (1.35 GB), installed as you, not root, with only
C2000 support (`PF_C28`; `./ccs_setup_*.run --help` lists the others):

```sh
mkdir -p ~/Downloads/ccs-12.8.1 && cd ~/Downloads/ccs-12.8.1
curl -fLO https://dr-download.ti.com/software-development/ide-configuration-compiler-or-debugger/MD-J1VdearkvK/12.8.1/CCS12.8.1.00005_linux-x64.tar.gz
sha256sum CCS12.8.1.00005_linux-x64.tar.gz      # compare with TI's download page
tar -xzf CCS12.8.1.00005_linux-x64.tar.gz && cd CCS12.8.1.00005_linux-x64
./ccs_setup_12.8.1.00005.run --mode unattended --prefix ~/ti/ccs1281 --enable-components PF_C28
sudo ~/ti/ccs1281/ccs/install_scripts/install_drivers.sh   # USB rules for XDS debug probes
```

Unplug and replug the board after the driver script. Setup keeps the
download in `~/Downloads/ccs-12.8.1/`, so a rerun doesn't fetch it again.
It includes the C2000 compiler (`ccs/tools/compiler/ti-cgt-c2000_*`).

## Windows

Everything except Code Composer Studio runs inside WSL2 (Ubuntu 24.04,
which Linux Mint 22 is built on): zsh, Emacs with Claude's terminal,
ansi-term and xclip all need a Linux system. Emacs still opens as a normal
window on the Windows desktop (WSLg). CCS installs on Windows itself,
because USB debug probes work there without extra tools.

In an **Administrator** PowerShell:

```powershell
winget install -e --id Python.Python.3.12
# open a new Administrator PowerShell so python is on the PATH, then:
curl.exe -fsSLO https://raw.githubusercontent.com/whvod/personalemacs/master/setup/setup.py
python setup.py --dry-run
python setup.py
```

On Windows the script needs only itself, not the whole repo. Its steps:

1. **wsl**: `wsl --install --distribution Ubuntu-24.04`. Restart Windows if
   it asks. Open Ubuntu 24.04 from the Start menu once to pick a Linux
   username and password. Then run `python setup.py` again.
2. **linux-setup**: inside Ubuntu, installs git, clones this repo to
   `~/git/personalemacs` and runs `setup.py` there: every Linux step on this
   page except `ccs`. It asks for your Linux password.
3. **ccs**: downloads `CCS12.8.1.00005_win64.zip` (1.4 GB, size checked) and
   runs `ccs_setup_12.8.1.00005.exe --mode unattended --prefix C:\ti\ccs1281
   --enable-components PF_C28`. Skipped if `C:\ti\ccs1281` has CCS already.
   The installer asks for permission to install the probe drivers.

Afterwards, inside Ubuntu: `claude` to log in, `gh auth login`, keys in
`~/.secrets.zsh`, then start `emacs &`. WSLg also puts Linux apps in the
Windows Start menu.

Not tested on a real Windows PC yet. GitHub Actions runs the Windows plan's
dry run and `--list` on a Windows machine with every push, but installs
nothing there.

## After the script

These need you, so the script only reminds you:

1. **Log out and back in**, so zsh is your shell.
2. **`claude`**: log in to Claude Code.
3. **`gh auth login`, then `gh auth setup-git`**: GitHub login, so `git push`
   over https works (it writes the credential helper into `~/.gitconfig`).
4. **API keys** into `~/.secrets.zsh`.
5. **Start Emacs and wait.** Spacemacs downloads its packages on the first
   run (several minutes). If it seems stuck on one package, restart Emacs:
   it carries on where it stopped. The first PDF you open asks to build
   pdf-tools: answer `y`.
6. **Check:** `.unit_tests/run.sh` from the repo should end with
   `all test suites passed`.

Optional: Copilot for the rubber duck (`npm install -g @github/copilot`, then
`copilot login`; needs Node.js). See `issues/TODO.org`, item 06.
