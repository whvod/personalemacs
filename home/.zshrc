# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# API keys and other secrets live in ~/.secrets.zsh: private (chmod 600),
# never in git. setup/setup.py creates it; add lines like
#   export SOME_API_KEY="..."
[[ -r ~/.secrets.zsh ]] && source ~/.secrets.zsh

# claude, texlab, latexmk... are installed in ~/.local/bin. ~/.profile only
# adds it at login if it already existed then, so make sure here.
[[ -d ~/.local/bin && ":$PATH:" != *":$HOME/.local/bin:"* ]] && export PATH="$HOME/.local/bin:$PATH"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="nebirhos"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change the frequency the auto-updater is run (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line to set how old an update must be before it's applied, manually or via the auto-updater (in days).
# zstyle ':omz:update' cooldown 10

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# Vi keybindings
set -o vi

# "Unlimited" history (zsh has no true unlimited; this is effectively it)
HISTFILE=~/.zsh_history
HISTSIZE=10000000
# shopt -s histappend
SAVEHIST=$HISTSIZE
setopt EXTENDED_HISTORY INC_APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_SPACE

# Ctrl-R history search in both vi insert and command modes
bindkey -M viins '^R' history-incremental-search-backward
bindkey -M vicmd '^R' history-incremental-search-backward

# git commit ... --ai : Claude writes a detailed commit message; commits only on y
# (lives in ~/git/personalemacs/quirky, branch quirkyFeatures)
[[ -r ~/git/personalemacs/quirky/ai-commit.zsh ]] && source ~/git/personalemacs/quirky/ai-commit.zsh

# git -h / git help also list the custom git commands (after ai-commit.zsh,
# whose git() it wraps). Outside zsh: git custom
[[ -r ~/git/personalemacs/git/help.zsh ]] && source ~/git/personalemacs/git/help.zsh

# Emacs ansi-term: after each command, tell Emacs which directory the shell is
# in, so SPC f f / SPC f j / dired start there. term.el reads these escape
# lines silently. User and host must be sent too, or Emacs treats the path as
# remote (/-:user@host:dir). Uses precmd, not chpwd, so a cd inside $(...)
# can't leak escape codes into captured output.
if [[ $INSIDE_EMACS == *,term:* ]]; then
  # The LS_COLORS Emacs hands down (via ~/.spacemacs.env) can arrive mangled.
  (( $+commands[dircolors] )) && eval "$(dircolors -b)"
  _emacs_term_track_dir() {
    [[ $PWD == ${_emacs_term_last_dir-} ]] && return
    _emacs_term_last_dir=$PWD
    printf '\033AnSiTu %s\n\033AnSiTh %s\n\033AnSiTc %s\n' "${USER:-$(id -un)}" "$HOST" "$PWD"
  }
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd _emacs_term_track_dir
fi

# Vim y/p in the command line use the system clipboard (see file for keys)
[[ -r ~/.zsh-clipboard.zsh ]] && source ~/.zsh-clipboard.zsh
