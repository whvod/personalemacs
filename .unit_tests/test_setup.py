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


class SetupTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.home = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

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


if __name__ == "__main__":
    unittest.main(verbosity=2)
