# Created by newuser for 5.9

# prompt configuration
# The desktop writes this copy with the wallpaper's colours. Starship reads it again for every prompt.
[[ -s ~/.local/state/desktop/prompt.toml ]] && export STARSHIP_CONFIG=~/.local/state/desktop/prompt.toml
eval "$(starship init zsh)"

autoload -Uz compinit
compinit

# fzf configuration
eval "$(fzf --zsh)"

# zinit configuration
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
[ ! -d $ZINIT_HOME ] && mkdir -p "$(dirname $ZINIT_HOME)"
[ ! -d $ZINIT_HOME/.git ] && git clone https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
source "${ZINIT_HOME}/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit

# zsh plugins
zinit light zsh-users/zsh-syntax-highlighting
zinit light zsh-users/zsh-completions
zinit light zsh-users/zsh-autosuggestions
zinit light Aloxaf/fzf-tab
zinit light olets/zsh-transient-prompt

# Transient Prompt Configuration for Starship
TRANSIENT_PROMPT_PROMPT='$(starship prompt --terminal-width="$COLUMNS" --keymap="${KEYMAP:-}" --status="$STARSHIP_CMD_STATUS" --pipestatus="${STARSHIP_PIPE_STATUS[*]}" --cmd-duration="${STARSHIP_DURATION:-}" --jobs="$STARSHIP_JOBS_COUNT")'
TRANSIENT_PROMPT_RPROMPT='$(starship prompt --right --terminal-width="$COLUMNS" --keymap="${KEYMAP:-}" --status="$STARSHIP_CMD_STATUS" --pipestatus="${STARSHIP_PIPE_STATUS[*]}" --cmd-duration="${STARSHIP_DURATION:-}" --jobs="$STARSHIP_JOBS_COUNT")'
TRANSIENT_PROMPT_TRANSIENT_PROMPT='$(starship module character)'

# snippets
zinit snippet OMZP::git
zinit snippet OMZP::sudo
zinit snippet OMZP::command-not-found

# Basic options
setopt autocd
setopt interactivecomments
setopt magicequalsubst
setopt nonomatch
setopt notify
setopt numericglobsort
setopt promptsubst

# Environment Variables
# ------------------------

# History Configuration
HISTSIZE=10000
HISTFILE=~/.zsh_history
SAVEHIST=$HISTSIZE
HISTDUP=erase
setopt appendhistory
setopt sharehistory
setopt hist_ignore_space
setopt hist_ignore_all_dups
setopt hist_save_no_dups
setopt hist_ignore_dups
setopt hist_find_no_dups

# Completion Styling
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' menu select
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls --color $realpath'

# aliases
alias update="sudo pacman -Syu"
alias btop="btop --force-utf"
alias ff="fastfetch"
# The desktop keeps a copy of the fastfetch config in the wallpaper's colours.
fastfetch() {
    local look=~/.local/state/desktop/fastfetch.jsonc
    if [[ -s $look ]]; then command fastfetch -c $look "$@"; else command fastfetch "$@"; fi
}
alias c="clear"
alias q="exit"
alias ..="cd .."
alias grep="grep --color=auto"
alias fgrep="fgrep --color=auto"
alias egrep="egrep --color=auto"
alias ls="lsd"
alias lst="lsd --tree"
alias ga="git add ."
unalias gc
gc(){
    git commit -m "$*"
}

# Modern tool replacements
alias cat="bat"
alias lg="lazygit"
alias v="nvim"
alias nv="nvim ."
alias y="yazi"

# Git Shortcuts
alias gs="git status"
alias gd="git diff"
alias gco="git checkout"
alias gcb="git checkout -b"
alias gp="git push"
alias gl="git pull"
alias glog="git log --oneline -n 10"

# Docker Shortcuts
alias dps="docker ps"
alias dpa="docker ps -a"
alias di="docker images"
alias dcu="docker compose up -d"
alias dcd="docker compose down"

# Helpers
alias path="echo -e \${PATH//:/\\\\n}"

export PATH=$HOME/.local/bin:$PATH