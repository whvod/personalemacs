# help.zsh: `git -h`, `git help` and a bare `git` list the custom commands
# (git/aliases.gitconfig) under git's own list. git has no way to add to
# that text, so this wraps it in zsh. Source from ~/.zshrc, after
# quirky/ai-commit.zsh:
#
#   [[ -r ~/git/personalemacs/git/help.zsh ]] && source ~/git/personalemacs/git/help.zsh
#
# Any git() already defined (like the --ai one) keeps working: every other
# command is passed on to it. Outside zsh, `git custom` shows the same list.

typeset -g _GIT_HELP_SH=${${(%):-%x}:A:h}/help.sh

# Keep the git() defined before this one (once, so re-sourcing is safe).
if (( ${+functions[git]} )) && [[ $functions[git] != *_GIT_HELP_SH* ]]; then
  functions[_git_help_next]=$functions[git]
fi

git() {
  if (( $# == 0 )) || [[ $# == 1 && ( $1 == -h || $1 == help ) ]]; then
    local st
    command git "$@"
    st=$?
    "$_GIT_HELP_SH" --short
    return $st
  elif (( ${+functions[_git_help_next]} )); then
    _git_help_next "$@"
  else
    command git "$@"
  fi
}
