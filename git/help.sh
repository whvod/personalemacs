#!/bin/sh
# Help for the custom git commands, read from git/aliases.gitconfig so it
# can't drift from the aliases: each alias's `#:` line is its one-line help,
# the other comment lines above it are its notes.
#
#   help.sh            every command with its notes and examples (git custom)
#   help.sh --short    one line each, in the style of `git -h` (help.zsh
#                      appends this to git's own `git -h`)

dir=$(cd "$(dirname "$0")" && pwd)
aliases="$dir/aliases.gitconfig"
ai_commit="$dir/../quirky/git-ai-commit"
mode=${1:---long}

case $mode in
  --short|--long) ;;
  *) echo "usage: git custom [--short]" >&2; exit 129 ;;
esac

[ "$mode" = --short ] && printf '\nyour custom commands (see '"'"'git custom'"'"' for the full notes)\n' ||
  printf 'Custom git commands (from %s)\n' "$aliases"

awk -v mode="$mode" '
  /^\[alias\]/ { in_alias = 1; next }
  !in_alias { next }
  /^\t#: /  { short = substr($0, 5); next }
  /^\t#/    { line = $0; sub(/^\t# ?/, "", line); notes = notes "      " line "\n"; next }
  /^\t[A-Za-z0-9-]+ = / {
    name = $1
    if (mode == "--short") printf "   %-13s%s\n", name, short
    else printf "\n   git %s: %s\n%s", name, short, notes
    short = ""; notes = ""; next
  }
  { notes = "" }
' "$aliases"

if [ -x "$ai_commit" ]; then
  if [ "$mode" = --short ]; then
    printf '   %-13s%s\n' 'commit --ai' 'Have Claude write the commit message; commits only on y (zsh)'
  else
    printf '\n   git commit --ai: Claude writes a detailed commit message; commits only on y\n'
    printf '      Needs zsh (quirky/ai-commit.zsh). -m "why" is your note to Claude.\n'
    printf '      Also as git ai-commit. Settings: see the top of quirky/git-ai-commit.\n'
  fi
fi
exit 0
