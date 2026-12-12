# Vim y / p in the zsh command line that use the SYSTEM clipboard
# (sourced from ~/.zshrc; needs xclip:  sudo apt install xclip)
#
# Press Esc for vi command mode, then:
#   yy / y{motion} / Y   copy to the clipboard
#   v ... y              visual select, then copy
#   p / P                paste the clipboard after / before the cursor
# Copies also go to ~/clipboard-history.txt (same file Emacs writes),
# except anything that looks like an API key, token, or private key.

(( $+commands[xclip] )) || return 0

_clip_secret_re='sk-[A-Za-z0-9_-]{16,}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_|AKIA[0-9A-Z]{16}|AIza[0-9A-Za-z_-]{30,}|xox[abprs]-|-----BEGIN [A-Z ]*PRIVATE KEY'

_clip_set() {
  print -rn -- "$1" | xclip -selection clipboard -in &>/dev/null
  # history log
  [[ ${#${1//[[:space:]]/}} -le 1 || $1 =~ $_clip_secret_re ]] && return
  ( umask 077
    printf -- '----- %s -----\n%s\n\n' "$(date '+%F %T')" "$1" >> ~/clipboard-history.txt )
}

_clip_yank()      { zle vi-yank;             _clip_set "$CUTBUFFER" }
_clip_yank_line() { zle vi-yank-whole-line;  _clip_set "$CUTBUFFER" }
_clip_put_after() {
  local c; c=$(xclip -selection clipboard -out 2>/dev/null) && CUTBUFFER=$c
  zle vi-put-after
}
_clip_put_before() {
  local c; c=$(xclip -selection clipboard -out 2>/dev/null) && CUTBUFFER=$c
  zle vi-put-before
}
zle -N _clip_yank; zle -N _clip_yank_line
zle -N _clip_put_after; zle -N _clip_put_before

bindkey -M vicmd  'y' _clip_yank
bindkey -M vicmd  'Y' _clip_yank_line
bindkey -M visual 'y' _clip_yank
bindkey -M vicmd  'p' _clip_put_after
bindkey -M vicmd  'P' _clip_put_before
