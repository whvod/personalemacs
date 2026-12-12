"""setup/setup.py against a throwaway HOME: the dry run changes nothing,
secrets leave ~/.zshrc, dotfiles get linked with backups, a second run is
a no-op. Only offline steps run for real.

    python3 .unit_tests/test_setup.py
"""

import os
import stat
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
SETUP = REPO / "setup" / "setup.py"


def run(home, *args):
    env = dict(os.environ, HOME=str(home))
    return subprocess.run([sys.executable, "-I", str(SETUP), *args],
                          env=env, capture_output=True, text=True)


LINUX = sys.platform.startswith("linux")


class SetupTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.home = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    @unittest.skipUnless(LINUX, "the Linux plan")
    def test_dry_run_changes_nothing(self):
        r = run(self.home, "--dry-run")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertIn("DRY RUN", r.stdout)
        self.assertIn("would link", r.stdout)
        self.assertEqual(list(self.home.iterdir()), [])

    def test_unknown_step_is_refused(self):
        r = run(self.home, "--only", "banana")
        self.assertEqual(r.returncode, 2)
        self.assertIn("unknown step", r.stderr)

    @unittest.skipUnless(LINUX, "symlinks and zsh: Linux only")
    def test_secrets_and_links(self):
        old = "export ZSH=x\nexport FOO_API_KEY=\"secret123\"\nalias ll='ls -l'\n"
        (self.home / ".zshrc").write_text(old)
        r = run(self.home, "--only", "repo-path,secrets,links")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertNotIn("secret123", r.stdout)          # names only, never values

        secrets = self.home / ".secrets.zsh"
        self.assertIn('export FOO_API_KEY="secret123"', secrets.read_text())
        self.assertEqual(stat.S_IMODE(secrets.stat().st_mode), 0o600)

        zshrc = self.home / ".zshrc"
        self.assertTrue(zshrc.is_symlink())
        self.assertEqual(zshrc.resolve(), (REPO / "home/.zshrc").resolve())
        for src in (REPO / "home").rglob("*"):
            if src.is_file():
                dest = self.home / src.relative_to(REPO / "home")
                self.assertEqual(dest.resolve(), src.resolve(), dest)

        backups = list((self.home / ".dotfiles-backup").glob("*/.zshrc"))
        self.assertEqual(len(backups), 1)
        self.assertEqual(backups[0].read_text(), old)

        # Second run: everything already done, nothing backed up again.
        r = run(self.home, "--only", "repo-path,secrets,links")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        self.assertNotIn("[todo]", r.stdout)
        self.assertEqual(len(list((self.home / ".dotfiles-backup").iterdir())), 1)

    def test_windows_plan(self):
        """WSL first, then the Linux setup inside it, then CCS on Windows;
        none of the Linux-only steps."""
        r = run(self.home, "--os", "windows", "--dry-run")
        self.assertEqual(r.returncode, 0, r.stdout + r.stderr)
        steps = [l.split("]")[1].split(":")[0].strip()
                 for l in r.stdout.splitlines() if l.startswith("[")]
        self.assertEqual(steps, ["wsl", "linux-setup", "ccs"])
        self.assertIn("wsl.exe --install --distribution Ubuntu-24.04", r.stdout)
        self.assertIn("--skip ccs", r.stdout)            # no CCS inside WSL
        self.assertIn("C:\\ti\\ccs1281", r.stdout)
        self.assertIn("--enable-components PF_C28", r.stdout)
        self.assertEqual(list(self.home.iterdir()), [])

    @unittest.skipUnless(LINUX, "the Linux plan")
    def test_ccs_skipped_when_installed(self):
        eclipse = self.home / "ti/ccs1281/ccs/eclipse"
        r = run(self.home, "--list", "--only", "ccs")
        self.assertIn("[todo] ccs", r.stdout)
        eclipse.mkdir(parents=True)
        (eclipse / "ccstudio").touch()
        r = run(self.home, "--list", "--only", "ccs")
        self.assertIn("[done] ccs", r.stdout)

    def test_other_os_needs_dry_run(self):
        other = "linux" if sys.platform == "win32" else "windows"
        r = run(self.home, "--os", other)
        self.assertEqual(r.returncode, 2)
        self.assertIn("only works with --dry-run", r.stderr)


if __name__ == "__main__":
    unittest.main(verbosity=2)
