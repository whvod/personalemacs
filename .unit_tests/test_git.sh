# The custom git commands (git/aliases.gitconfig, git/*.sh), run against a
# throwaway repo with a fake GitHub (a bare repo) and commits at known times:
#
#   a.txt  3 days ago   pushed
#   b.txt  2 days ago   pushed
#   c.txt  1 hour ago   committed, not pushed
#   b.txt  edited, not staged
#   d.txt  new, staged
#
# HOME points at a temp folder, so your real ~/.gitconfig is never touched.

. "$(dirname "$0")/lib.sh"

repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# The aliases call $HOME/git/personalemacs/git/*.sh, so put the repo there.
export HOME="$tmp/home"
export GIT_CONFIG_NOSYSTEM=1 TMPDIR="$tmp"
unset GIT_VIEW
mkdir -p "$HOME/git"
ln -s "$repo" "$HOME/git/personalemacs"
git config --global include.path "$repo/git/aliases.gitconfig"
git config --global user.name test
git config --global user.email test@example.com
git config --global init.defaultBranch master

now=$(date +%s)
commit() { # commit FILE SECONDS_AGO
  echo "$1" > "$1"
  git add "$1"
  GIT_AUTHOR_DATE="$(($now - $2)) +0000" GIT_COMMITTER_DATE="$(($now - $2)) +0000" \
    git commit -q -m "add $1"
}

git init -q --bare "$tmp/github.git"
git clone -q "$tmp/github.git" "$tmp/work" 2>/dev/null
cd "$tmp/work" || exit 1
commit a.txt 259200
commit b.txt 172800
git push -q origin master
commit c.txt 3600
echo changed >> b.txt
echo new > d.txt
git add d.txt

echo '# git last'
same 'git last = git diff HEAD~1 HEAD' "$(git last)" "$(git diff HEAD~1 HEAD)"
same 'git last 2 lists both commits' "$(git last 2 --name-only)" "b.txt
c.txt"
same 'git last --stat (flag, no number) means 1' "$(git last --name-only)" "c.txt"

echo '# git staged / unpushed'
same 'git staged = only the staged file' "$(git staged --name-only)" "d.txt"
same 'git unpushed = commits + uncommitted edits' "$(git unpushed --name-only)" "b.txt
c.txt
d.txt"

echo '# git since'
same 'git since "2 hours ago" starts after the 2-day-old commit' \
  "$(git since '2 hours ago' --name-only)" "b.txt
c.txt
d.txt"
same 'git since 1.day.ago (dots instead of spaces)' "$(git since 1.day.ago --name-only)" "b.txt
c.txt
d.txt"
for bad in banana '5 min ago' '2 horus ago' tomorrow; do
  out=$(git since "$bad" 2>&1)
  st=$?
  contains "git since \"$bad\" says BAD INPUT" "$out" 'BAD INPUT'
  [ "$st" -ne 0 ] && ok "git since \"$bad\" exits non-zero" || fail "git since \"$bad\" exits non-zero"
done
contains 'BAD INPUT names the unknown word' "$(git since '5 min ago' 2>&1)" '"min"'
contains 'BAD INPUT suggests working phrases' "$(git since banana 2>&1)" 'git since "2 hours ago"'
contains 'git since with no argument shows usage' "$(git since 2>&1)" 'usage: git since'
contains 'git since before the first commit says so' "$(git since 1990-01-01 2>&1)" 'no commit before'

echo '# git summary'
s=$(git summary)
contains 'summary: ahead count' "$s" '1 ahead, 0 behind'
contains 'summary: staged section' "$s" '* Staged (next commit)'
contains 'summary: not staged section' "$s" '* Not staged'
contains 'summary: unpushed commits' "$s" '- '"$(git rev-parse --short HEAD)"' add c.txt'
lacks 'summary: no untracked section when there are none' "$s" '* Untracked'

echo '# opening in Emacs (git/view.sh)'
mkdir -p "$tmp/bin"
printf '#!/bin/sh\nexit 1\n' > "$tmp/bin/emacsclient"     # Emacs not running
chmod +x "$tmp/bin/emacsclient"
if command -v script >/dev/null 2>&1; then
  # script(1) gives the command a terminal, like typing it yourself.
  v=$(PATH="$tmp/bin:$PATH" PAGER=cat script -qc 'git last' /dev/null | tr -d '\r')
  contains 'terminal: header names the command' "$v" '# git last-1'
  contains 'terminal: header lists the commits' "$v" 'add c.txt'
  contains 'terminal: header lists the files' "$v" '# files:'
  contains 'terminal: the diff follows' "$v" 'diff --git a/c.txt b/c.txt'
  check 'terminal: saved under $TMPDIR/git-view/' sh -c "ls '$tmp'/git-view/work-last-1-*.diff"

  printf '#!/bin/sh\nprintf "%%s\\n" "$*" > "%s/emacsclient-args"\n' "$tmp" > "$tmp/bin/emacsclient"
  v=$(PATH="$tmp/bin:$PATH" script -qc 'git last' /dev/null | tr -d '\r')
  contains 'Emacs running: says it opened there' "$v" 'opened in Emacs'
  contains 'Emacs running: asks Emacs to open the view' "$(cat "$tmp/emacsclient-args")" 'my/git-view-open'

  git stash -q
  v=$(PATH="$tmp/bin:$PATH" script -qc 'git staged' /dev/null | tr -d '\r')
  contains 'nothing to show: says so instead of an empty view' "$v" 'nothing to show'
  git stash pop -q
else
  echo '  skip  script (util-linux) not installed: terminal tests'
fi

echo '# docs'
readme=$(cat "$repo/docs/cheatsheet.md")
for name in $(git config -f "$repo/git/aliases.gitconfig" --name-only --get-regexp '^alias\.' | sed 's/^alias\.//'); do
  contains "cheat sheet documents git $name" "$readme" "\`git $name"
done

finish
