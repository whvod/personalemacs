# ai-commit.zsh: `git commit ... --ai` writes a detailed message with Claude
# and asks before committing. Source from ~/.zshrc:
#
#   [[ -r ~/git/personalemacs/quirky/ai-commit.zsh ]] && source ~/git/personalemacs/quirky/ai-commit.zsh
#
# Every other git command goes straight to the real git.

typeset -g _AI_COMMIT_BIN=${${(%):-%x}:A:h}/git-ai-commit

git() {
  if [[ $1 == commit ]] && (( ${argv[(Ie)--ai]} )); then
    shift
    "$_AI_COMMIT_BIN" "${(@)argv:#--ai}"
  else
    command git "$@"
  fi
}
