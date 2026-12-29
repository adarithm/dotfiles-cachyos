fe() {
    local -a files

    files=("${(@f)$(fd --type f --hidden --exclude .git . "${1:-.}" |
        fzf --multi \
            --preview 'bat --color=always --style=numbers {}')}")

    (( ${#files} )) && [[ -n "$files[1]" ]] &&
        nvim -- "${files[@]}"
}

fcd() {
    local dir

    dir=$(fd --type d --hidden --exclude .git . "${1:-.}" |
        fzf --no-multi \
            --preview 'eza --tree --level=3 --icons=always --color=always {}') ||
        return

    [[ -n "$dir" ]] && cd -- "$dir"
}

frg() {
    local selected rest file line

    selected=$(rg --with-filename --no-heading --line-number --color=always -- "$@" |
        fzf --ansi --no-multi \
            --delimiter ':' \
            --preview 'if [ -f {1} ]; then case {2} in ""|*[!0-9]*) bat --color=always {1} ;; *) bat --color=always --highlight-line {2} {1} ;; esac; fi' \
            --preview-window 'right:60%:+{2}-/2') ||
        return

    [[ -n "$selected" ]] || return

    if [[ "$selected" == *:*:* ]]; then
        file="${selected%%:*}"
        rest="${selected#*:}"
        line="${rest%%:*}"
        if [[ -f "$file" && "$line" =~ '^[0-9]+$' ]]; then
            nvim "+$line" -- "$file"
            return
        fi
    fi

    if [[ -f "$selected" ]]; then
        nvim -- "$selected"
        return
    fi

    file="${selected%%:*}"
    if [[ "$selected" == *:* && -f "$file" ]]; then
        nvim -- "$file"
        return
    fi

    print -u2 -- "frg: could not parse file/line from selection: $selected"
    return 1
}

fman() {
    local selected page section

    selected=$(man -k . | fzf --no-multi) || return
    [[ -n "$selected" ]] || return

    page="${${selected%%[[:space:]]*}%,}"
    if [[ "${selected%% - *}" =~ '\(([^)[:space:]]+)\)' ]]; then
        section="${match[1]}"
        man "$section" "$page"
    else
        man "$page"
    fi
}

fpkg() {
    pacman -Qq |
        fzf --no-multi \
            --preview 'pacman -Qi {}' \
            --preview-window=right:65%
}

# Yazi directory synchronization
y() {
    local tmp="$(mktemp -t yazi-cwd.XXXXXX)"
    local cwd

    yazi "$@" --cwd-file="$tmp"

    if cwd="$(command cat -- "$tmp")" &&
        [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
        builtin cd -- "$cwd"
    fi

    rm -f -- "$tmp"
}
