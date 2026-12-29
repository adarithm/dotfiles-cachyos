# File listing
alias ls='eza --icons=auto --group-directories-first'
alias l='eza -lh --icons=auto --group-directories-first'
alias ll='eza -lah --icons=auto --group-directories-first'
alias la='eza -a --icons=auto --group-directories-first'
alias llg='eza -lah --git --icons=auto --group-directories-first'

# Tree views
alias lt='eza --tree --level=2 --icons=auto'
alias ltt='eza --tree --level=3 --icons=auto'
alias tree='eza --tree --icons=auto'

# File viewing
alias cat='bat --paging=never'
alias preview='bat'
alias plain='bat --style=plain --paging=never'
alias less='less -R'

# File searching
alias f='fd'
alias ff='fd --type file'
alias fdir='fd --type directory'
alias fh='fd --hidden'
alias fa='fd --hidden --no-ignore'
alias fl='fd --list-details'

# Content searching
alias rgi='rg --ignore-case'
alias rgf='rg --files-with-matches'
alias rgc='rg --count'
alias rga='rg --no-ignore --hidden'
alias rgl='rg --files'
alias rgw='rg --word-regexp'
alias rgs='rg --fixed-strings'

# System monitoring
alias top='btop'
alias monitor='btop'

# Git
alias g='git'
alias gs='git status --short --branch'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit'
alias gcm='git commit -m'
alias gd='git diff'
alias gds='git diff --staged'
alias gp='git push'
alias gpl='git pull'
alias gf='git fetch'
alias gb='git branch'
alias gsw='git switch'
alias gl='git log --oneline --graph --decorate --all'

# Lazygit
alias lg='lazygit'


# Filesystem usage
alias df='duf'
alias disks='duf --only local'
alias mounts='duf --all'

# Directory usage
alias du='dust'
alias du1='dust -d 1'
alias du2='dust -d 2'
alias du3='dust -d 3'
alias duh='dust -d 2 ~'

# Interactive disk analysis
alias diskusage='ncdu -r -x'
alias diskhome='ncdu -r -x ~'
alias diskroot='sudo ncdu -rr -x /'

alias json='jq .'
