#!/usr/bin/env python3
"""Set up a fresh Linux Mint (22.x) machine as this one: zsh + oh-my-zsh,
Emacs + Spacemacs, Vim + Vundle, Claude Code, TeX Live, fonts, git aliases,
and the dotfiles in home/ linked into ~.

    python3 setup/setup.py --dry-run     # show what would happen, change nothing
    python3 setup/setup.py               # do it (asks for sudo / your password)
    python3 setup/setup.py --list        # the steps, and which are done
    python3 setup/setup.py --only links,git
    python3 setup/setup.py --skip latex  # TeX Live is ~5 GB and takes a while

Every step checks first and skips itself when it's already done, so running
this again is safe. Files it would replace in ~ are moved to
~/.dotfiles-backup/<date-time>/ first. Standard library only: a fresh Mint
already has python3.

docs/setup.md explains each step and how to do it by hand.
"""

import argparse
import os
import pwd
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import time
import urllib.request
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
HOME = Path(os.environ["HOME"])
# git/aliases.gitconfig, home/.zshrc and home/.spacemacs refer to the repo
# by this path.
REPO_HOME = HOME / "git" / "personalemacs"

APT_PACKAGES = [
    # basics
    "git", "curl", "wget", "zsh", "vim", "xclip", "ripgrep", "gh",
    "python3", "python3-pip", "perl", "unzip", "fontconfig",
    # Emacs 29 (Mint 22 / Ubuntu 24.04 ships 29.3, the version this is tested on)
    "emacs",
    # Claude's box-drawing characters come from DejaVu Sans Mono
    "fonts-dejavu-core",
    # pdf-tools builds its epdfinfo server on first use
    "build-essential", "autoconf", "automake", "pkg-config",
    "libpoppler-glib-dev", "libpoppler-private-dev", "libpng-dev", "zlib1g-dev",
]

SPACE_MONO = ["Regular", "Bold", "Italic", "BoldItalic"]
SPACE_MONO_URL = "https://raw.githubusercontent.com/google/fonts/main/ofl/spacemono/SpaceMono-{}.ttf"
OH_MY_ZSH_URL = "https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh"
CLAUDE_INSTALL = "curl -fsSL https://claude.ai/install.sh | bash"
SPACEMACS_URL = "https://github.com/syl20bnr/spacemacs"
VUNDLE_URL = "https://github.com/VundleVim/Vundle.vim.git"
VIM_PLUGINS = ["Vundle.vim", "vim-fugitive", "ctrlp.vim", "sparkup", "vim-colorschemes"]
TEXLAB_URL = "https://github.com/latex-lsp/texlab/releases/latest/download/texlab-x86_64-linux.tar.gz"
# Fixed mirrors, tried in order: mirror.ctan.org redirects to a random one,
# and some of those fail TLS certificate checks.
CTAN_MIRRORS = ["https://mirrors.mit.edu/CTAN", "https://ctan.math.illinois.edu",
                "https://ftp.fau.de/ctan"]
TLNET = "/systems/texlive/tlnet"

# A line in an old ~/.zshrc that sets a secret: moved to ~/.secrets.zsh.
SECRET_LINE = re.compile(
    r"^\s*export\s+[A-Za-z0-9_]*(KEY|TOKEN|SECRET|PASSWORD|PASSWD)[A-Za-z0-9_]*=")

SECRETS_TEMPLATE = """\
# ~/.secrets.zsh: API keys and tokens. Sourced by ~/.zshrc.
# Private to you (chmod 600) and never committed: it lives only in ~.
#
# export ANTHROPIC_API_KEY="sk-ant-..."    # gptel chat in Emacs (SPC a c g)
"""


class Setup:
    def __init__(self, dry_run):
        self.dry_run = dry_run
        self.backup_dir = HOME / ".dotfiles-backup" / time.strftime("%Y%m%d-%H%M%S")

    # ---- helpers ------------------------------------------------------------
    def say(self, msg):
        print(f"    {msg}")

    def run(self, cmd, check=True, env=None, cwd=None):
        """Run CMD (a list, or a string for the shell). Dry run: only print it."""
        shown = cmd if isinstance(cmd, str) else " ".join(cmd)
        if self.dry_run:
            self.say(f"would run: {shown}")
            return
        self.say(f"$ {shown}")
        full_env = dict(os.environ, **(env or {}))
        subprocess.run(cmd, shell=isinstance(cmd, str), check=check,
                       env=full_env, cwd=cwd)

    def download(self, url, dest):
        if self.dry_run:
            self.say(f"would download {url} -> {dest}")
            return
        self.say(f"download {url}")
        dest.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen(url, timeout=60) as r, open(dest, "wb") as f:
            shutil.copyfileobj(r, f)

    def backup(self, path):
        """Move PATH (file, folder or link) aside into the backup folder."""
        rel = path.relative_to(HOME)
        dest = self.backup_dir / rel
        if self.dry_run:
            self.say(f"would back up {path} -> {dest}")
            return
        dest.parent.mkdir(parents=True, exist_ok=True)
        shutil.move(str(path), str(dest))
        self.say(f"backed up {path} -> {dest}")

    # ---- steps: each has a done_<name> check and a do_<name> action ---------
    def done_repo_path(self):
        return REPO_HOME.resolve() == REPO

    def do_repo_path(self):
        if REPO_HOME.exists() or REPO_HOME.is_symlink():
            sys.exit(f"{REPO_HOME} exists but isn't this repo ({REPO}).\n"
                     f"Move one of them so the repo is at {REPO_HOME}.")
        if self.dry_run:
            self.say(f"would link {REPO_HOME} -> {REPO}")
            return
        REPO_HOME.parent.mkdir(parents=True, exist_ok=True)
        REPO_HOME.symlink_to(REPO)
        self.say(f"linked {REPO_HOME} -> {REPO}")

    def missing_apt(self):
        missing = []
        for pkg in APT_PACKAGES:
            r = subprocess.run(["dpkg-query", "-W", "-f=${Status}", pkg],
                               capture_output=True, text=True)
            if "install ok installed" not in r.stdout:
                missing.append(pkg)
        return missing

    def done_apt(self):
        return not self.missing_apt()

    def do_apt(self):
        missing = self.missing_apt()
        self.say("missing: " + " ".join(missing))
        self.run(["sudo", "apt-get", "update"])
        self.run(["sudo", "apt-get", "install", "-y", *missing])

    def font_dir(self):
        return HOME / ".local/share/fonts/SpaceMono"

    def done_fonts(self):
        return all((self.font_dir() / f"SpaceMono-{s}.ttf").exists() for s in SPACE_MONO)

    def do_fonts(self):
        for style in SPACE_MONO:
            dest = self.font_dir() / f"SpaceMono-{style}.ttf"
            if not dest.exists():
                self.download(SPACE_MONO_URL.format(style), dest)
        self.run(["fc-cache", "-f"])

    def done_oh_my_zsh(self):
        return (HOME / ".oh-my-zsh/oh-my-zsh.sh").exists()

    def do_oh_my_zsh(self):
        with tempfile.TemporaryDirectory() as tmp:
            script = Path(tmp) / "install.sh"
            self.download(OH_MY_ZSH_URL, script)
            # --keep-zshrc: ours comes from home/.zshrc (links step).
            # RUNZSH/CHSH=no: don't start a shell or change it here.
            self.run(["sh", str(script), "--unattended", "--keep-zshrc"],
                     env={"RUNZSH": "no", "CHSH": "no"})

    def done_shell(self):
        return pwd.getpwuid(os.getuid()).pw_shell.endswith("/zsh")

    def do_shell(self):
        zsh = shutil.which("zsh") or "/usr/bin/zsh"
        self.say("asks for your password; takes effect at your next login")
        self.run(["chsh", "-s", zsh])

    def secrets_file(self):
        return HOME / ".secrets.zsh"

    def old_zshrc_secrets(self):
        """Secret lines in a ~/.zshrc that isn't our link yet."""
        zshrc = HOME / ".zshrc"
        if zshrc.is_symlink() or not zshrc.is_file():
            return []
        return [l for l in zshrc.read_text(errors="replace").splitlines()
                if SECRET_LINE.match(l)]

    def done_secrets(self):
        return self.secrets_file().exists() and not self.old_zshrc_secrets()

    def do_secrets(self):
        path = self.secrets_file()
        found = self.old_zshrc_secrets()
        existing = path.read_text() if path.exists() else SECRETS_TEMPLATE
        new = [l for l in found if l not in existing.splitlines()]
        if found:
            # Print names only, never the values.
            names = [l.split("=", 1)[0].split()[-1] for l in found]
            self.say(f"moving from ~/.zshrc to {path}: {', '.join(names)}")
        if self.dry_run:
            self.say(f"would write {path} (chmod 600)")
            return
        text = existing
        if new:
            text = text.rstrip("\n") + "\n\n# moved from the old ~/.zshrc by setup.py\n" \
                   + "\n".join(new) + "\n"
        path.write_text(text)
        path.chmod(0o600)
        self.say(f"wrote {path} (chmod 600)")

    def link_pairs(self):
        """(repo file, place in ~) for every file under home/."""
        src_root = REPO / "home"
        for src in sorted(src_root.rglob("*")):
            if src.is_file():
                yield src, HOME / src.relative_to(src_root)

    def done_links(self):
        return all(dest.is_symlink() and dest.resolve() == src.resolve()
                   for src, dest in self.link_pairs())

    def do_links(self):
        for src, dest in self.link_pairs():
            if dest.is_symlink() and dest.resolve() == src.resolve():
                continue
            if dest.exists() or dest.is_symlink():
                self.backup(dest)
            if self.dry_run:
                self.say(f"would link {dest} -> {src}")
                continue
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.symlink_to(src)
            self.say(f"linked {dest} -> {src}")

    def git_get(self, *args):
        r = subprocess.run(["git", *args], capture_output=True, text=True)
        return r.stdout.split("\n") if r.returncode == 0 else []

    def aliases_include(self):
        return "~/git/personalemacs/git/aliases.gitconfig"

    def done_git(self):
        includes = self.git_get("config", "--global", "--get-all", "include.path")
        hooks = self.git_get("-C", str(REPO), "config", "core.hooksPath")
        return self.aliases_include() in includes and ".githooks" in hooks

    def do_git(self):
        includes = self.git_get("config", "--global", "--get-all", "include.path")
        if self.aliases_include() not in includes:
            self.run(["git", "config", "--global", "--add", "include.path",
                      self.aliases_include()])
        self.run(["git", "-C", str(REPO), "config", "core.hooksPath", ".githooks"])
        for key in ("user.name", "user.email"):
            if not any(self.git_get("config", "--global", key)):
                self.say(f"note: set your {key}: git config --global {key} \"...\"")

    def done_spacemacs(self):
        return (HOME / ".emacs.d/core/core-spacemacs.el").exists()

    def do_spacemacs(self):
        emacs_d = HOME / ".emacs.d"
        if emacs_d.exists() or emacs_d.is_symlink():
            self.backup(emacs_d)
        # Emacs would read these instead of ~/.emacs.d/init.el.
        for f in (".emacs", ".emacs.el"):
            if (HOME / f).exists():
                self.backup(HOME / f)
        self.run(["git", "clone", "--branch", "develop", SPACEMACS_URL, str(emacs_d)])
        self.say("first Emacs start downloads the packages (several minutes)")

    def done_vim(self):
        bundle = HOME / ".vim/bundle"
        return all((bundle / p).is_dir() for p in VIM_PLUGINS)

    def do_vim(self):
        vundle = HOME / ".vim/bundle/Vundle.vim"
        if not vundle.is_dir():
            self.run(["git", "clone", VUNDLE_URL, str(vundle)])
        # Silent, non-interactive Vim: install the plugins in ~/.vimrc and quit.
        self.run(["vim", "-E", "-s", "-u", str(HOME / ".vimrc"),
                  "+PluginInstall", "+qall"], check=False)

    def done_claude(self):
        return (HOME / ".local/bin/claude").exists() or shutil.which("claude") is not None

    def do_claude(self):
        self.run(CLAUDE_INSTALL)
        self.say("then run `claude` once to log in")

    def done_texlab(self):
        return (HOME / ".local/bin/texlab").exists()

    def do_texlab(self):
        with tempfile.TemporaryDirectory() as tmp:
            archive = Path(tmp) / "texlab.tar.gz"
            self.download(TEXLAB_URL, archive)
            if self.dry_run:
                self.say(f"would unpack texlab into {HOME / '.local/bin'}")
                return
            with tarfile.open(archive) as tar:
                member = tar.getmember("texlab")
                member.name = "texlab"
                tar.extract(member, HOME / ".local/bin", filter="data")
            (HOME / ".local/bin/texlab").chmod(0o755)

    def done_latex(self):
        return (HOME / ".local/bin/pdflatex").exists()

    def do_latex(self):
        self.say("TeX Live, full scheme without docs: ~5 GB, 30-60 minutes")
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            archive = tmp / "install-tl-unx.tar.gz"
            for mirror in CTAN_MIRRORS:
                try:
                    self.download(mirror + TLNET + "/install-tl-unx.tar.gz", archive)
                    break
                except OSError as e:
                    self.say(f"{mirror} failed ({e}), trying the next mirror")
            else:
                raise OSError("no CTAN mirror worked")
            if self.dry_run:
                self.say(f"would install TeX Live into {HOME}/texlive/<year>, "
                         f"programs linked into {HOME}/.local/bin")
                return
            with tarfile.open(archive) as tar:
                tar.extractall(tmp, filter="data")
            installer = next(tmp.glob("install-tl-*/install-tl"))
            year = installer.parent.name.split("-")[-1][:4]  # install-tl-20260301
            profile = tmp / "texlive.profile"
            profile.write_text(
                "selected_scheme scheme-full\n"
                f"TEXDIR {HOME}/texlive/{year}\n"
                f"TEXMFHOME {HOME}/texmf\n"
                "instopt_adjustpath 1\n"
                f"tlpdbopt_sys_bin {HOME}/.local/bin\n"
                "tlpdbopt_install_docfiles 0\n"
                "tlpdbopt_install_srcfiles 0\n"
                "instopt_letter 1\n")
            # Packages come from the same mirror the installer did.
            self.run(["perl", str(installer), f"--profile={profile}",
                      f"--location={mirror}{TLNET}"], cwd=installer.parent)

    STEPS = [
        ("repo-path", "the repo is at ~/git/personalemacs (paths in the config expect it)"),
        ("apt", "system packages: git, zsh, vim, emacs, xclip, gh, build tools..."),
        ("fonts", "Space Mono font in ~/.local/share/fonts"),
        ("oh-my-zsh", "oh-my-zsh in ~/.oh-my-zsh (theme nebirhos ships with it)"),
        ("shell", "zsh as your login shell"),
        ("secrets", "~/.secrets.zsh for API keys (moves them out of an old ~/.zshrc)"),
        ("links", "link home/* into ~ (.zshrc, .spacemacs, .vimrc, ...)"),
        ("git", "git aliases included from ~/.gitconfig; repo's pre-push tests on"),
        ("spacemacs", "Spacemacs (develop) cloned into ~/.emacs.d"),
        ("vim", "Vundle and the Vim plugins from ~/.vimrc"),
        ("claude", "Claude Code CLI (official installer)"),
        ("texlab", "texlab, the LaTeX language server, in ~/.local/bin"),
        ("latex", "TeX Live (big) in ~/texlive, programs in ~/.local/bin"),
    ]

    def check(self, name):
        return getattr(self, "done_" + name.replace("-", "_"))()

    def do(self, name):
        getattr(self, "do_" + name.replace("-", "_"))()


NEXT_STEPS = """
Next, by hand (each needs you):
  - log out and back in, so zsh becomes your shell
  - claude                                  # log in to Claude Code
  - gh auth login && gh auth setup-git      # GitHub, for git push over https
  - put API keys in ~/.secrets.zsh
  - start Emacs and wait: Spacemacs installs its packages on the first run.
    The first PDF you open asks to build pdf-tools: answer y.
See docs/setup.md for details.
"""


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("--dry-run", action="store_true", help="print what would happen, change nothing")
    p.add_argument("--list", action="store_true", help="list the steps and which are done")
    p.add_argument("--only", help="comma-separated steps to run")
    p.add_argument("--skip", help="comma-separated steps to leave out")
    args = p.parse_args(argv)

    names = [n for n, _ in Setup.STEPS]
    def parse(value):
        chosen = [s.strip() for s in value.split(",") if s.strip()] if value else []
        bad = [s for s in chosen if s not in names]
        if bad:
            p.error(f"unknown step(s): {', '.join(bad)}. Steps: {', '.join(names)}")
        return chosen
    only, skip = parse(args.only), parse(args.skip)

    s = Setup(dry_run=args.dry_run or args.list)
    if args.dry_run:
        print("DRY RUN: nothing will be changed.\n")
    failed = []
    for name, desc in Setup.STEPS:
        if (only and name not in only) or name in skip:
            continue
        done = s.check(name)
        print(f"[{'done' if done else 'todo'}] {name}: {desc}")
        if done or args.list:
            continue
        try:
            s.do(name)
        except (subprocess.CalledProcessError, OSError) as e:
            print(f"    FAILED: {e}")
            failed.append(name)
    if args.list:
        return 0
    if failed:
        print(f"\nSome steps failed: {', '.join(failed)}. Fix the cause and run again; "
              "finished steps are skipped.")
        return 1
    if not args.dry_run:
        print(NEXT_STEPS)
    return 0


if __name__ == "__main__":
    sys.exit(main())
