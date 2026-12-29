# Autosuggestions
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#665c54'
ZSH_AUTOSUGGEST_USE_ASYNC=1

source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh

# Suggestion acceptance
bindkey -M viins '^F' autosuggest-accept
bindkey -M viins '^[[C' forward-char

# Fzf shell integration
source <(fzf --zsh)

# Explicit Vi-mode bindings
bindkey -M viins '^T' fzf-file-widget
bindkey -M viins '^R' fzf-history-widget
bindkey -M viins '^[c' fzf-cd-widget

bindkey -M vicmd '^T' fzf-file-widget
bindkey -M vicmd '^R' fzf-history-widget
bindkey -M vicmd '^[c' fzf-cd-widget

# Zoxide directory navigation
eval "$(zoxide init zsh)"

# Interactive Zoxide navigation
_zoxide_widget() {
    zi
    zle reset-prompt
}

zle -N _zoxide_widget

bindkey -M viins '^G' _zoxide_widget
bindkey -M vicmd '^G' _zoxide_widget

# Syntax highlighting (load last so it wraps all registered widgets)
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern)

source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# Commands
ZSH_HIGHLIGHT_STYLES[command]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[function]='fg=#b8bb26'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#fb4934'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#fb4934,bold'

# Arguments
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#fabd2f'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#fabd2f'
ZSH_HIGHLIGHT_STYLES[path]='fg=#83a598,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#d3869b'

# Strings
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#8ec07c'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#8ec07c'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#8ec07c'

# Operators
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#fe8019'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#fe8019'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#928374'

# Brackets
ZSH_HIGHLIGHT_STYLES[bracket-error]='fg=#fb4934,bold'
ZSH_HIGHLIGHT_STYLES[bracket-level-1]='fg=#fabd2f'
ZSH_HIGHLIGHT_STYLES[bracket-level-2]='fg=#83a598'
ZSH_HIGHLIGHT_STYLES[bracket-level-3]='fg=#d3869b'
ZSH_HIGHLIGHT_STYLES[bracket-level-4]='fg=#8ec07c'
ZSH_HIGHLIGHT_STYLES[cursor-matchingbracket]='bold'
