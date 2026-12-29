# History
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"
HISTSIZE=50000
SAVEHIST=50000

setopt EXTENDED_HISTORY
setopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

# Directory navigation
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS
setopt PUSHD_SILENT
setopt PUSHD_MINUS
setopt CDABLE_VARS

DIRSTACKSIZE=30

# Globbing
setopt EXTENDED_GLOB
setopt GLOB_DOTS
setopt NUMERIC_GLOB_SORT
setopt NOMATCH

# Interactive behavior
setopt INTERACTIVE_COMMENTS
setopt CORRECT
setopt COMPLETE_IN_WORD
setopt NO_BEEP
setopt NO_FLOW_CONTROL
setopt LONG_LIST_JOBS
setopt NOTIFY

# Manual page highlighting
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"
