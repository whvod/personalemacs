#!/bin/sh
# git summary as an Org outline, no diffs: branch and ahead/behind GitHub,
# then staged / not staged / untracked files and unpushed commits. Empty
# sections are left out. In Emacs, TAB on a heading folds it.

root=$(git rev-parse --show-toplevel) || exit
branch=$(git branch --show-current)
printf '#+title: git summary · %s (%s) · %s\n' "$(basename "$root")" \
  "${branch:-detached}" "$(date '+%Y-%m-%d %H:%M')"

printf '\n* Branch\n'
if counts=$(git rev-list --left-right --count 'HEAD...@{upstream}' 2>/dev/null); then
  set -- $counts
  printf '%s vs %s: %s ahead, %s behind (as of the last fetch)\n' \
    "${branch:-HEAD}" "$(git rev-parse --abbrev-ref '@{upstream}')" "$1" "$2"
else
  printf '%s: no branch on GitHub to compare with\n' "${branch:-HEAD}"
fi

empty=yes
# block TITLE CMD...: a heading with the command's output as a plain block
block() {
  title=$1; shift
  out=$("$@" 2>/dev/null)
  [ -n "$out" ] || return 0
  empty=
  printf '\n* %s\n#+begin_example\n%s\n#+end_example\n' "$title" "$out"
}
# list TITLE CMD...: a heading with one list item per output line
list() {
  title=$1; shift
  out=$("$@" 2>/dev/null)
  [ -n "$out" ] || return 0
  empty=
  printf '\n* %s\n%s\n' "$title" "$(printf '%s\n' "$out" | sed 's/^/- /')"
}

block 'Staged (next commit)' git diff --cached --stat
block 'Not staged' git diff --stat
list 'Untracked (new files)' git ls-files --others --exclude-standard
list 'Unpushed commits' git log --format='%h %s (%cr)' '@{upstream}..'

if [ -n "$empty" ]; then
  printf '\n* Clean\nNothing staged, changed, untracked or unpushed.\n'
fi
