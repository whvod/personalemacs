#!/bin/sh
# Run a git command. In a terminal, save its output under /tmp/git-view/
# and open it in Emacs (if Emacs is running) or in a pager. Used by the
# aliases in aliases.gitconfig.
#
# Usage: view.sh NAME EXT [--log RANGE] COMMAND [ARGS...]
#   NAME         label for the header and file name, e.g. last-3
#   EXT          diff (Emacs opens diff-mode) or org (an Org outline)
#   --log RANGE  list the commits in RANGE in the header, e.g. HEAD~3..HEAD
#
# Plain output instead:
#   - when the output goes into a pipe or a file: git last | grep foo
#   - GIT_VIEW=term git last
#
# Files older than a day in /tmp/git-view/ are deleted on the next run.

name=$1 ext=$2
shift 2
range=
if [ "$1" = --log ]; then range=$2; shift 2; fi

if [ ! -t 1 ] || [ "${GIT_VIEW:-}" = term ]; then
  exec "$@"
fi

root=$(git rev-parse --show-toplevel) || exit
repo=$(basename "$root")
branch=$(git branch --show-current)
dir=${TMPDIR:-/tmp}/git-view
mkdir -p "$dir"
find "$dir" -type f -mtime +0 -delete 2>/dev/null
file=$dir/$repo-$name-$(date +%H%M%S).$ext

out=$("$@") || exit
if [ -z "$out" ]; then
  echo "git $name: nothing to show"
  exit 0
fi

{
  if [ "$ext" = diff ]; then
    printf '# git %s · %s (%s) · %s\n' "$name" "$repo" "${branch:-detached}" \
      "$(date '+%Y-%m-%d %H:%M')"
    if [ -n "$range" ]; then
      printf '#\n# commits:\n'
      git log --format='%h %s (%cr)' "$range" | sed 's/^/#   /'
    fi
    # A file list on top, unless the output already is one.
    case " $* " in
      *" --stat"*|*" --name-only"*|*" --name-status"*|*" --numstat"*|*" --shortstat"*|*" -- "*) ;;
      *) printf '#\n# files:\n'
         "$@" --stat | sed 's/^/#  /' ;;
    esac
    printf '#\n# keys: TAB / S-TAB next / previous hunk · } / { next / previous file\n'
    printf '#       RET open this line in the real file · q close\n\n'
  fi
  printf '%s\n' "$out"
} > "$file"

# Escape \ and " for an Emacs Lisp string.
el() { printf '%s' "$1" | sed 's/[\\"]/\\&/g'; }
if command -v emacsclient >/dev/null 2>&1 &&
   emacsclient -n -e "(if (fboundp 'my/git-view-open)
                          (my/git-view-open \"$(el "$file")\" \"$(el "$root")\")
                        (find-file \"$(el "$file")\"))" >/dev/null 2>&1; then
  echo "git $name: opened in Emacs ($file)"
else
  ${PAGER:-less -R} "$file"
fi
