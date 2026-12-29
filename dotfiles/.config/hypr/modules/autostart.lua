-------------------
---- AUTOSTART ----
-------------------

-- Note: hypridle, hyprpolkitagent, mako, and xdg-desktop-portal-* are managed
-- as systemd user services under UWSM and do not need to be started here.
hl.on("hyprland.start", function ()
    hl.exec_cmd("waybar")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")  -- Stores only text data
    hl.exec_cmd("wl-paste --type image --watch cliphist store") -- Stores only image data

    hl.exec_cmd([[m="${XDG_STATE_HOME:-$HOME/.local/state}/hyprland-welcome-shown"; [ -e "$m" ] || { mkdir -p "${m%/*}" && touch "$m" && exec hyprland-welcome; }]])
end)
