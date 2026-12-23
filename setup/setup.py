#!/usr/bin/env python3
"""Set up a fresh machine as this one.

Linux Mint 22 / Ubuntu 24.04: zsh + oh-my-zsh, Emacs + Spacemacs, Vim +
Vundle, Claude Code, TeX Live, fonts, git aliases, Code Composer Studio
(C2000), and the dotfiles in home/ linked into ~.

Windows 10/11: installs WSL2 with Ubuntu 24.04 and runs this same Linux
setup inside it (Emacs opens in a normal window through WSLg), then
installs Code Composer Studio natively on Windows, where USB debug probes
just work. Run from an Administrator PowerShell.

    python3 setup/setup.py --dry-run     # show what would happen, change nothing
    python3 setup/setup.py               # do it (asks for sudo / your password)
    python3 setup/setup.py --list        # the steps, and which are done
    python3 setup/setup.py --only links,git
    python3 setup/setup.py --skip latex  # TeX Live is ~5 GB and takes a while
    python3 setup/setup.py --os windows --dry-run   # preview another system's plan

Every step checks first and skips itself when it's already done, so running
this again is safe. Files it would replace in ~ are moved to
~/.dotfiles-backup/<date-time>/ first. Standard library only: a fresh Mint
already has python3.

docs/setup.md explains each step and how to do it by hand.
"""

import argparse
import hashlib
import os
import platform
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import time
import urllib.request
import zipfile
from pathlib import Path, PureWindowsPath

REPO = Path(__file__).resolve().parent.parent
HOME = Path(os.environ.get("HOME") or Path.home())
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
    # ide-mode (SPC a i): C completion / errors, C debugging, OCR of pasted pictures
    "clangd", "gdb", "tesseract-ocr",
    # the browser with vim keys (home/.config/qutebrowser/config.py)
    "qutebrowser",
    # EAF, the browser inside Emacs (SPC a q): its Qt (Chrome engine) and
    # Python parts, and aria2 for its downloads
    "python3-pyqt6", "python3-pyqt6.qtwebengine", "python3-epc", "python3-sexpdata",
    "python3-tld", "python3-socks", "python3-lxml", "libxcb-cursor0", "wmctrl", "aria2",
]

SPACE_MONO = ["Regular", "Bold", "Italic", "BoldItalic"]
SPACE_MONO_URL = "https://raw.githubusercontent.com/google/fonts/main/ofl/spacemono/SpaceMono-{}.ttf"
OH_MY_ZSH_URL = "https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh"
CLAUDE_INSTALL = "curl -fsSL https://claude.ai/install.sh | bash"
SPACEMACS_URL = "https://github.com/syl20bnr/spacemacs"
VUNDLE_URL = "https://github.com/VundleVim/Vundle.vim.git"
# EAF and its browser app; home/.spacemacs loads them from EAF_DIR.
EAF_URL = "https://github.com/emacs-eaf/emacs-application-framework.git"
EAF_BROWSER_URL = "https://github.com/emacs-eaf/eaf-browser.git"
EAF_DIR = HOME / ".emacs.d/site-lisp/emacs-application-framework"
# The browser's JavaScript (dark mode, reader mode), which EAF gets with npm:
# there's no node here, so the npm registry's tarballs, at the versions in
# app/browser/package-lock.json, unpacked into app/browser/node_modules.
EAF_BROWSER_NPM = {
    "darkreader": "https://registry.npmjs.org/darkreader/-/darkreader-4.9.117.tgz",
    "@mozilla/readability":
        "https://registry.npmjs.org/@mozilla/readability/-/readability-0.6.0.tgz",
}
VIM_PLUGINS = ["Vundle.vim", "vim-fugitive", "ctrlp.vim", "sparkup", "vim-colorschemes"]
TEXLAB_URL = "https://github.com/latex-lsp/texlab/releases/latest/download/texlab-x86_64-linux.tar.gz"
# Fixed mirrors, tried in order: mirror.ctan.org redirects to a random one,
# and some of those fail TLS certificate checks.
CTAN_MIRRORS = ["https://mirrors.mit.edu/CTAN", "https://ctan.math.illinois.edu",
                "https://ftp.fau.de/ctan"]
TLNET = "/systems/texlive/tlnet"

# Code Composer Studio 12.8.1 with C2000 (PF_C28) support only.
CCS_VERSION = "12.8.1.00005"
CCS_BASE = ("https://dr-download.ti.com/software-development/"
            "ide-configuration-compiler-or-debugger/MD-J1VdearkvK/12.8.1/")
CCS_LINUX = {"file": f"CCS{CCS_VERSION}_linux-x64.tar.gz", "size": 1351624099,
             # what TI's server sent on 2026-12-12; TI's download page lists its own
             "sha256": "7994924d77d33278d2f6f2bcef374b6180643d3d16cc16f8500215a51ccf24a0"}
CCS_WINDOWS = {"file": f"CCS{CCS_VERSION}_win64.zip", "size": 1382867969, "sha256": None}
CCS_COMPONENTS = "PF_C28"
# CCS needs these on Ubuntu 24.04 (TI's Linux host support page). libtinfo5
# is gone from 24.04, so it comes from 22.04 (jammy-updates), checked against
# the hash in Ubuntu's package index.
CCS_APT = ["libc6-i386", "libusb-0.1-4"]
LIBTINFO5 = {"url": "http://archive.ubuntu.com/ubuntu/pool/universe/n/ncurses/"
                    "libtinfo5_6.3-2ubuntu0.4_amd64.deb",
             "sha256": "ced0914b02b9ea9b1a221c1d273eb454dbb2630a9a2976043044a99be5495a28"}

# The ThinkPad L380 Yoga's reader: setup/fingerprint.sh has its driver.
FINGERPRINT_USB = ("06cb", "00a2")
FINGERPRINT_DIR = Path("/opt/fingerprint")

WSL_DISTRO = "Ubuntu-24.04"   # what Mint 22 is built on
REPO_URL = "https://github.com/whvod/personalemacs.git"


def in_wsl():
    try:
        return "microsoft" in Path("/proc/version").read_text().lower()
    except OSError:
        return False


class RebootNeeded(Exception):
    pass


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
    def __init__(self, dry_run, os_name, skip=()):
        self.dry_run = dry_run
        self.os = os_name          # "linux" or "windows"
        self.skip = list(skip)     # passed on to the Linux setup inside WSL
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
            total = int(r.headers.get("Content-Length") or 0)
            done, shown = 0, -1
            while chunk := r.read(1 << 20):
                f.write(chunk)
                done += len(chunk)
                if total > 50_000_000 and done * 10 // total != shown:
                    shown = done * 10 // total
                    self.say(f"  {shown * 10}%  ({done >> 20} of {total >> 20} MB)")

    @staticmethod
    def sha256(path):
        h = hashlib.sha256()
        with open(path, "rb") as f:
            while chunk := f.read(1 << 20):
                h.update(chunk)
        return h.hexdigest()

    def fetch_checked(self, url, dest, size=None, sha256=None):
        """Download URL to DEST unless a good copy is already there; check
        its size and hash. Big installers are kept, so a rerun skips this."""
        def good():
            return (dest.exists() and (size is None or dest.stat().st_size == size)
                    and (sha256 is None or self.sha256(dest) == sha256))
        if not self.dry_run and good():
            self.say(f"using the copy already in {dest}")
            return
        self.download(url, dest)
        if self.dry_run:
            self.say("would check its size" + (" and SHA-256" if sha256 else ""))
            return
        if not good():
            dest.unlink(missing_ok=True)
            raise OSError(f"{dest.name}: size or SHA-256 doesn't match; deleted it")
        self.say("size" + (" and SHA-256" if sha256 else "") + " OK")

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
        import pwd  # Unix only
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

    def done_eaf(self):
        browser = EAF_DIR / "app/browser"
        return ((EAF_DIR / "eaf.el").exists() and (browser / "eaf-browser.el").exists()
                and all((browser / "node_modules" / name / "package.json").exists()
                        for name in EAF_BROWSER_NPM))

    def do_eaf(self):
        # EAF's own install-eaf.py would pip-install a second Qt; the apt
        # packages above already have it.
        if not (EAF_DIR / "eaf.el").exists():
            self.run(["git", "clone", "--depth", "1", EAF_URL, str(EAF_DIR)])
        browser = EAF_DIR / "app/browser"
        if not (browser / "eaf-browser.el").exists():
            self.run(["git", "clone", "--depth", "1", EAF_BROWSER_URL, str(browser)])
        for name, url in EAF_BROWSER_NPM.items():
            dest = browser / "node_modules" / name
            if (dest / "package.json").exists():
                continue
            with tempfile.TemporaryDirectory() as tmp:
                archive = Path(tmp) / "package.tgz"
                self.download(url, archive)
                if self.dry_run:
                    self.say(f"would unpack {name} into {dest}")
                    continue
                # npm tarballs hold everything under package/.
                with tarfile.open(archive) as tar:
                    tar.extractall(tmp, filter="data")
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.move(str(Path(tmp) / "package"), str(dest))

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

    @staticmethod
    def has_fingerprint_reader():
        for vendor in Path("/sys/bus/usb/devices").glob("*/idVendor"):
            try:
                usb = (vendor.read_text().strip(),
                       (vendor.parent / "idProduct").read_text().strip())
            except OSError:
                continue
            if usb == FINGERPRINT_USB:
                return True
        return False

    def done_fingerprint(self):
        # Only "installed": turned off by hand (fingerprint.sh off) stays off.
        return FINGERPRINT_DIR.is_dir() or not self.has_fingerprint_reader()

    def do_fingerprint(self):
        script = str(REPO / "setup" / "fingerprint.sh")
        self.run(["sudo", script, "install"])
        self.run(["sudo", script, "on"])
        self.say("then enroll: sudo fprintd-enroll -f right-index-finger $USER")
        self.say(f"password only again: sudo {script} off")

    # ---- Code Composer Studio ------------------------------------------------
    def native(self):
        """True when planning for the system this script is running on."""
        return self.os == ("windows" if platform.system() == "Windows" else "linux")

    def ccs_dirs(self):
        if self.os == "windows":
            drive = os.environ.get("SystemDrive", "C:") + "\\"
            # PureWindowsPath so a preview from Linux prints C:\ti\ccs1281
            return [PureWindowsPath(drive, "ti", "ccs1281")]
        return [HOME / "ti" / "ccs1281", Path("/opt/ti/ccs1281")]

    def done_ccs(self):
        if not self.native():
            return False
        if self.os == "linux" and in_wsl():
            return True    # CCS goes on Windows itself (the windows run does it)
        exe = "ccstudio.exe" if self.os == "windows" else "ccstudio"
        return any(Path(d, "ccs", "eclipse", exe).exists() for d in self.ccs_dirs())

    def do_ccs(self):
        cache = HOME / "Downloads" / "ccs-12.8.1"
        prefix = self.ccs_dirs()[0]
        self.say(f"Code Composer Studio {CCS_VERSION}, C2000 only, into {prefix} "
                 "(1.4 GB download)")
        if self.os == "linux":
            self.ccs_linux_deps(cache)
            info = CCS_LINUX
        else:
            info = CCS_WINDOWS
        archive = cache / info["file"]
        self.fetch_checked(CCS_BASE + info["file"], archive, info["size"], info["sha256"])
        setup_name = f"ccs_setup_{CCS_VERSION}" + (".exe" if self.os == "windows" else ".run")
        if self.dry_run:
            self.say(f"would unpack it and run {setup_name} --mode unattended "
                     f"--prefix {prefix} --enable-components {CCS_COMPONENTS}")
            if self.os == "linux":
                self.say(f"would run: sudo {prefix}/ccs/install_scripts/install_drivers.sh")
            return
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            if self.os == "linux":
                with tarfile.open(archive) as tar:
                    tar.extractall(tmp, filter="data")
            else:
                with zipfile.ZipFile(archive) as z:
                    z.extractall(tmp)
            installer = next(tmp.rglob(setup_name))
            # As you, not root (TI's advice on Linux). On Windows the
            # installer asks for permission to install the probe drivers.
            self.run([str(installer), "--mode", "unattended", "--prefix", str(prefix),
                      "--enable-components", CCS_COMPONENTS])
        if self.os == "linux":
            # USB permissions for XDS debug probes (udev rules).
            self.run(["sudo", str(Path(prefix, "ccs", "install_scripts", "install_drivers.sh"))])
            self.say("unplug and replug the board so the new USB rules apply")

    def ccs_linux_deps(self, cache):
        missing = [p for p in CCS_APT if not self.apt_installed(p)]
        if missing:
            self.run(["sudo", "apt-get", "install", "-y", *missing])
        if not self.apt_installed("libtinfo5"):
            deb = cache / LIBTINFO5["url"].rsplit("/", 1)[1]
            self.fetch_checked(LIBTINFO5["url"], deb, sha256=LIBTINFO5["sha256"])
            self.run(["sudo", "apt-get", "install", "-y", str(deb)])

    @staticmethod
    def apt_installed(pkg):
        try:
            r = subprocess.run(["dpkg-query", "-W", "-f=${Status}", pkg],
                               capture_output=True, text=True)
        except OSError:
            return False
        return "install ok installed" in r.stdout

    # ---- Windows: WSL ---------------------------------------------------------
    @staticmethod
    def wsl(*args):
        """Run wsl.exe; its own output is UTF-16. None if there's no wsl.exe."""
        try:
            r = subprocess.run(["wsl.exe", *args], capture_output=True)
        except OSError:
            return None
        out = r.stdout
        text = out.decode("utf-16-le", "ignore") if b"\x00" in out else out.decode(errors="ignore")
        return r.returncode, text.replace("\x00", "")

    def done_wsl(self):
        r = self.wsl("--list", "--quiet")
        return bool(r) and r[0] == 0 and WSL_DISTRO in r[1].split()

    def do_wsl(self):
        self.say(f"installs WSL2 and {WSL_DISTRO}; needs an Administrator terminal")
        self.run(["wsl.exe", "--install", "--distribution", WSL_DISTRO])
        if not self.dry_run:
            raise RebootNeeded(
                f"Restart Windows if it asks. Then open {WSL_DISTRO} from the Start menu once to\n"
                "pick a Linux username and password, and run this script again.")

    def linux_setup_cmd(self):
        skip = ",".join(["ccs", *[s for s in self.skip if s != "ccs"]])
        return ("sudo apt-get update && sudo apt-get install -y git python3 && "
                f"{{ [ -d ~/git/personalemacs ] || git clone {REPO_URL} ~/git/personalemacs; }} && "
                f"python3 ~/git/personalemacs/setup/setup.py --skip {skip}")

    def done_linux_setup(self):
        r = self.wsl("--distribution", WSL_DISTRO, "--", "sh", "-c",
                     "test -L ~/.spacemacs && test -e ~/.emacs.d/core/core-spacemacs.el")
        return bool(r) and r[0] == 0

    def do_linux_setup(self):
        self.say(f"runs this setup inside {WSL_DISTRO} (asks for your Linux password)")
        self.run(["wsl.exe", "--distribution", WSL_DISTRO, "--", "bash", "-lc",
                  self.linux_setup_cmd()])

    # (name, systems it runs on, what it does)
    STEPS = [
        ("wsl", "windows", f"WSL2 with {WSL_DISTRO} (restart Windows afterwards)"),
        ("linux-setup", "windows", f"this repo's Linux setup, run inside {WSL_DISTRO}"),
        ("repo-path", "linux", "the repo is at ~/git/personalemacs (paths in the config expect it)"),
        ("apt", "linux", "system packages: git, zsh, vim, emacs, qutebrowser, EAF's Qt, xclip, gh, build tools..."),
        ("fonts", "linux", "Space Mono font in ~/.local/share/fonts"),
        ("oh-my-zsh", "linux", "oh-my-zsh in ~/.oh-my-zsh (theme nebirhos ships with it)"),
        ("shell", "linux", "zsh as your login shell"),
        ("secrets", "linux", "~/.secrets.zsh for API keys (moves them out of an old ~/.zshrc)"),
        ("links", "linux", "link home/* into ~ (.zshrc, .spacemacs, .vimrc, ...)"),
        ("git", "linux", "git aliases included from ~/.gitconfig; repo's pre-push tests on"),
        ("spacemacs", "linux", "Spacemacs (develop) cloned into ~/.emacs.d"),
        ("eaf", "linux", "EAF's browser, for web pages inside Emacs (SPC a q)"),
        ("vim", "linux", "Vundle and the Vim plugins from ~/.vimrc"),
        ("claude", "linux", "Claude Code CLI (official installer)"),
        ("texlab", "linux", "texlab, the LaTeX language server, in ~/.local/bin"),
        ("latex", "linux", "TeX Live (big) in ~/texlive, programs in ~/.local/bin"),
        ("fingerprint", "linux", "fingerprint for sudo and login, if this laptop has the "
                                 "06cb:00a2 reader (optional: --skip fingerprint)"),
        ("ccs", "linux windows", "Code Composer Studio 12.8.1 for C2000 (on Windows itself, not in WSL)"),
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

NEXT_STEPS_WINDOWS = f"""
Next, by hand:
  - open {WSL_DISTRO} from the Start menu, then inside it: claude (log in),
    gh auth login && gh auth setup-git, and API keys in ~/.secrets.zsh
  - start Emacs from inside {WSL_DISTRO} (emacs &); WSLg also puts it in the
    Windows Start menu. The first start downloads Spacemacs's packages
  - Code Composer Studio is in the Start menu
See docs/setup.md for details.
"""


def main(argv=None):
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("--dry-run", action="store_true", help="print what would happen, change nothing")
    p.add_argument("--list", action="store_true", help="list the steps and which are done")
    p.add_argument("--only", help="comma-separated steps to run")
    p.add_argument("--skip", help="comma-separated steps to leave out")
    p.add_argument("--os", choices=["linux", "windows"],
                   help="plan for this system (default: this machine's); with --dry-run "
                        "you can preview another system's steps")
    args = p.parse_args(argv)
    this_os = "windows" if platform.system() == "Windows" else "linux"
    os_name = args.os or this_os
    if os_name != this_os and not (args.dry_run or args.list):
        p.error(f"this machine is {this_os}; --os {os_name} only works with --dry-run or --list")

    names = [n for n, _, _ in Setup.STEPS]
    def parse(value):
        chosen = [s.strip() for s in value.split(",") if s.strip()] if value else []
        bad = [s for s in chosen if s not in names]
        if bad:
            p.error(f"unknown step(s): {', '.join(bad)}. Steps: {', '.join(names)}")
        return chosen
    only, skip = parse(args.only), parse(args.skip)

    s = Setup(dry_run=args.dry_run or args.list, os_name=os_name, skip=skip)
    if args.dry_run:
        print(f"DRY RUN ({os_name}): nothing will be changed.\n")
    failed = []
    for name, systems, desc in Setup.STEPS:
        if os_name not in systems.split():
            continue
        if (only and name not in only) or name in skip:
            continue
        done = s.check(name)
        print(f"[{'done' if done else 'todo'}] {name}: {desc}")
        if done or args.list:
            continue
        try:
            s.do(name)
        except RebootNeeded as e:
            print(f"\n{e}")
            return 0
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
        print(NEXT_STEPS_WINDOWS if os_name == "windows" else NEXT_STEPS)
    return 0


if __name__ == "__main__":
    sys.exit(main())
