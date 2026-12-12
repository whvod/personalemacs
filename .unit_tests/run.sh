#!/bin/sh
# Run every test suite in .unit_tests/. Exits 0 only if all of them pass.
# Used by GitHub Actions (.github/workflows/tests.yml) and by the pre-push
# hook (.githooks/pre-push) before anything goes to master.
#
# Needs: git, emacs, python3, make; zsh and script (util-linux) are optional.
#   .unit_tests/run.sh

cd "$(dirname "$0")/.." || exit 1
failed=

suite() {
  name=$1
  shift
  printf '\n=== %s\n' "$name"
  if "$@"; then
    printf -- '--- %s: passed\n' "$name"
  else
    printf -- '--- %s: FAILED\n' "$name"
    failed="$failed
  - $name"
  fi
}

suite 'syntax (scripts parse)' sh .unit_tests/test_syntax.sh
suite 'git commands (git/)'     sh .unit_tests/test_git.sh
suite 'spacemacs (home/.spacemacs)'  emacs -Q --batch -l .unit_tests/test_spacemacs.el \
                                  -f ert-run-tests-batch-and-exit
suite 'setup (setup/setup.py)'  python3 -I .unit_tests/test_setup.py
suite 'quirky (pet, git commit --ai)' make -s -C quirky test

if [ -n "$failed" ]; then
  printf '\nFAILED:%s\n' "$failed"
  exit 1
fi
printf '\nall test suites passed\n'
