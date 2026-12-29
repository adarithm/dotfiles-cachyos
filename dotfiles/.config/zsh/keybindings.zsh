# Enable Vi editing
bindkey -v

# Escape sequence timeout (200ms)
KEYTIMEOUT=20

# Allow backspacing over previously entered text
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char

# Quickly enter normal mode
bindkey -M viins 'jk' vi-cmd-mode

# History search widgets
autoload -Uz up-line-or-beginning-search
autoload -Uz down-line-or-beginning-search

zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

# Insert mode
bindkey -M viins '^[[A' up-line-or-beginning-search
bindkey -M viins '^[[B' down-line-or-beginning-search

# Normal mode
bindkey -M vicmd 'k' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search

# Reverse history search
bindkey -M viins '^R' history-incremental-search-backward

# Change cursor shape based on Vi mode
function zle-keymap-select {
    case $KEYMAP in
        vicmd)
            printf '\e[2 q'
            ;;
        viins|main)
            printf '\e[6 q'
            ;;
    esac
}

function zle-line-init {
    zle -K viins
    printf '\e[6 q'
}

zle -N zle-keymap-select
zle -N zle-line-init

# Clear terminal
bindkey -M viins '^L' clear-screen
bindkey -M vicmd '^L' clear-screen

# Word navigation
bindkey -M viins '^[[1;5D' backward-word
bindkey -M viins '^[[1;5C' forward-word

# Home and End
bindkey -M viins '^[[H' beginning-of-line
bindkey -M viins '^[[F' end-of-line

# Delete
bindkey -M viins '^[[3~' delete-char

# Edit command in Neovim
autoload -Uz edit-command-line
zle -N edit-command-line

bindkey -M vicmd 'v' edit-command-line
bindkey -M viins '^X^E' edit-command-line

# Launch terminal file manager
_yazi_widget() {
    zle -I
    y
    zle reset-prompt
}

zle -N _yazi_widget

bindkey -M viins '^O' _yazi_widget
bindkey -M vicmd '^O' _yazi_widget
