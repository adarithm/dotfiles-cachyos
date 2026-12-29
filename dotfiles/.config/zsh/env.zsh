# Fzf search commands
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'

# Fzf appearance
export FZF_DEFAULT_OPTS="
    --height=60%
    --layout=reverse
    --border=rounded
    --info=inline
    --cycle
    --multi
    --marker='┃'
    --pointer='❯'
    --prompt='❯ '
    --color=fg:#ebdbb2,bg:#282828
    --color=fg+:#ebdbb2,bg+:#3c3836
    --color=hl:#fabd2f,hl+:#fabd2f
    --color=info:#83a598,prompt:#b8bb26
    --color=pointer:#fb4934,marker:#b8bb26
    --color=spinner:#d3869b,header:#928374
    --color=border:#504945,gutter:#282828
"

# File selection preview
export FZF_CTRL_T_OPTS="
    --preview 'bat --color=always --style=numbers --line-range=:300 {}'
    --preview-window=right:55%:wrap
    --bind 'ctrl-/:toggle-preview'
"

# Directory selection preview
export FZF_ALT_C_OPTS="
    --preview 'eza --tree --color=always --icons=always --level=3 {}'
    --preview-window=right:55%
"

# History search
export FZF_CTRL_R_OPTS="
    --no-multi
    --preview 'echo {}'
    --preview-window=down:3:wrap
    --bind 'ctrl-/:toggle-preview'
"

# Zoxide interactive picker
export _ZO_FZF_OPTS="$FZF_DEFAULT_OPTS
    --no-multi
    --preview 'eza --tree --level=2 --icons=always --color=always {2..}'
    --preview-window=right:55%
"

# jq color scheme
export JQ_COLORS="0;90:0;31:0;32:0;33:0;36:0;37:0;37;1;34"
