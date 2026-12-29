# Initialize completion system
autoload -Uz compinit

# Cache completion definitions
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

# Enable interactive completion menus
zmodload zsh/complist

# Completion strategies
zstyle ':completion:*' completer _complete _match _approximate

# Case-insensitive and partial-word matching
zstyle ':completion:*' matcher-list \
    'm:{a-zA-Z}={A-Za-z}' \
    'r:|[._-]=* r:|=*' \
    'l:|=* r:|=*'

# Allow limited spelling mistakes
zstyle ':completion:*:approximate:*' max-errors 2

# Interactive selection
zstyle ':completion:*' menu select

# Group results by type
zstyle ':completion:*' group-name ''

# Group descriptions
zstyle ':completion:*:descriptions' format '%F{yellow}── %d ──%f'
zstyle ':completion:*:warnings' format '%F{red}No matches found%f'
zstyle ':completion:*:messages' format '%F{blue}%d%f'
zstyle ':completion:*:corrections' format '%F{green}%d%f'

# File colors
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# Vim-style completion navigation
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'l' vi-forward-char

# Cycle through completion results
bindkey -M menuselect '^I' menu-complete
bindkey -M menuselect '^[[Z' reverse-menu-complete

# Cancel selection
bindkey -M menuselect '^G' send-break

# Cache expensive completion results
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path "$XDG_CACHE_HOME/zsh/completion"

# Complete aliases
unsetopt COMPLETE_ALIASES

# Automatically list ambiguous matches
setopt AUTO_LIST
setopt AUTO_MENU
setopt AUTO_PARAM_SLASH
setopt AUTO_PARAM_KEYS

# Do not offer the current directory when using cd
zstyle ':completion:*:cd:*' ignore-parents parent pwd
