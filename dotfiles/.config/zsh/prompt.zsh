# Oh My Posh
if (( $+commands[oh-my-posh] )); then
    eval "$(oh-my-posh init zsh \
        --config "$XDG_CONFIG_HOME/oh-my-posh/gruvbox.toml")"
else
    PROMPT='%F{green}%n%f %F{blue}%~%f %# '
fi
