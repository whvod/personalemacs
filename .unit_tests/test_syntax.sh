# Every script in the repo at least parses: a typo that breaks a whole
# script fails here, before anyone runs it.

. "$(dirname "$0")/lib.sh"

for f in git/*.sh ide/*.sh setup/*.sh .unit_tests/*.sh .githooks/*; do
  [ -f "$f" ] && check "sh -n $f" sh -n "$f"
done

if command -v zsh >/dev/null 2>&1; then
  for f in quirky/ai-commit.zsh git/help.zsh home/.zshrc home/.zsh-clipboard.zsh; do
    check "zsh -n $f" zsh -n "$f"
  done
else
  echo '  skip  zsh not installed: quirky/ai-commit.zsh'
fi

for f in quirky/git-ai-commit quirky/ai_backends.py setup/setup.py \
         home/.config/qutebrowser/config.py; do
  check "python parses $f" python3 -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' "$f"
done

check 'git reads git/aliases.gitconfig' git config -f git/aliases.gitconfig --get-regexp '^alias\.'

finish
