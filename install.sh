#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTFILES_DIR="$REPO_DIR/dotfiles"
PROJECT_DIR="$REPO_DIR/project/asahi-setup-gemini"
BACKUP_STAMP="$(date +%Y%m%d-%H%M%S)"

DO_PC=0
DRY_RUN=0
SKIP_PACKAGES=0
SKIP_AUR=0
SKIP_SERVICES=0
SKIP_SHELL=0

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --pc              Apply portable PC tweaks (fallback monitor, ac/net auto-detect)
  --dry-run         Print actions without making any changes
  --skip-packages   Skip pacman repo package installation
  --skip-aur        Skip AUR package installation (paru)
  --skip-services   Skip enabling systemd user services (ssh-agent.service)
  --skip-shell      Skip changing login shell to /usr/bin/zsh
  -h, --help        Show this help
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --pc)            DO_PC=1 ;;
        --dry-run)       DRY_RUN=1 ;;
        --skip-packages) SKIP_PACKAGES=1 ;;
        --skip-aur)      SKIP_AUR=1 ;;
        --skip-services) SKIP_SERVICES=1 ;;
        --skip-shell)    SKIP_SHELL=1 ;;
        -h|--help)       usage; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 1 ;;
    esac
    shift
done

run() {
    if [[ "$DRY_RUN" -eq 1 ]]; then
        printf '[dry-run] %s\n' "$*"
    else
        "$@"
    fi
}

read_pkg_file() {
    local file="$1"
    grep -vE '^\s*(#|$)' "$file" || true
}

install_file() {
    local src="$1"
    local dst="$2"
    local dst_dir
    dst_dir="$(dirname "$dst")"

    run mkdir -p "$dst_dir"
    if [[ -e "$dst" || -L "$dst" ]]; then
        if cmp -s "$src" "$dst" 2>/dev/null; then
            printf '  [same] %s\n' "$dst"
            return 0
        fi
        printf '  [backup] %s -> %s.bak-%s\n' "$dst" "$dst" "$BACKUP_STAMP"
        run mv "$dst" "${dst}.bak-${BACKUP_STAMP}"
    fi
    printf '  [copy] %s\n' "$dst"
    run cp -a "$src" "$dst"
}

printf '=== dotfiles-cachyos installer ===\n'
printf 'Source: %s\n' "$REPO_DIR"
[[ "$DO_PC" -eq 1 ]] && printf 'Mode:   PC portable (--pc)\n' || printf 'Mode:   exact MacBook snapshot\n'
[[ "$DRY_RUN" -eq 1 ]] && printf 'Dry run enabled — no changes will be written.\n'
echo

# 1. Repo packages
if [[ "$SKIP_PACKAGES" -eq 0 ]]; then
    if command -v pacman >/dev/null 2>&1; then
        mapfile -t repo_pkgs < <(read_pkg_file "$REPO_DIR/packages-repo.txt")
        if [[ "${#repo_pkgs[@]}" -gt 0 ]]; then
            printf '==> Installing %d repo packages via pacman\n' "${#repo_pkgs[@]}"
            run sudo pacman -S --needed "${repo_pkgs[@]}"
        fi
    else
        printf '==> Skipping repo packages (pacman not found)\n'
    fi
fi

# 2. AUR packages
if [[ "$SKIP_AUR" -eq 0 ]]; then
    if command -v paru >/dev/null 2>&1; then
        mapfile -t aur_pkgs < <(read_pkg_file "$REPO_DIR/packages-aur.txt")
        if [[ "${#aur_pkgs[@]}" -gt 0 ]]; then
            printf '==> Installing %d AUR packages via paru\n' "${#aur_pkgs[@]}"
            run paru -S --needed "${aur_pkgs[@]}"
        fi
    else
        printf '==> Skipping AUR packages (paru not found; install manually if desired)\n'
    fi
fi

# 3. Copy dotfiles
printf '==> Copying dotfiles into %s\n' "$HOME"
while IFS= read -r -d '' src; do
    rel="${src#"$DOTFILES_DIR"/}"
    install_file "$src" "$HOME/$rel"
done < <(find "$DOTFILES_DIR" -type f -print0 | sort -z)

# Ensure standard XDG state/cache dirs exist for zsh
run mkdir -p "$HOME/.local/state/zsh" "$HOME/.cache/zsh" "$HOME/.local/share/zoxide"

# 4. Copy project docs
if [[ -d "$PROJECT_DIR" ]]; then
    printf '==> Copying project notes into %s/Documents/asahi-setup-gemini\n' "$HOME"
    while IFS= read -r -d '' src; do
        rel="${src#"$PROJECT_DIR"/}"
        install_file "$src" "$HOME/Documents/asahi-setup-gemini/$rel"
    done < <(find "$PROJECT_DIR" -type f -print0 | sort -z)
fi

# 5. Apply portable PC tweaks when --pc is passed
if [[ "$DO_PC" -eq 1 ]]; then
    printf '==> Applying PC portable adjustments (--pc)\n'

    monitors_file="$HOME/.config/hypr/modules/monitors.lua"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        printf '[dry-run] comment out MacBook eDP-1 block in %s (leaving wildcard fallback active)\n' "$monitors_file"
        printf '[dry-run] adapt macsmc-ac check in %s/hypridle.conf\n' "$HOME/.config/hypr"
        printf '[dry-run] comment out net_iface = "wlan0" in %s/btop.conf\n' "$HOME/.config/btop"
    else
        if [[ -f "$monitors_file" ]]; then
            python3 - "$monitors_file" <<'PY'
import sys, pathlib
p = pathlib.Path(sys.argv[1])
text = p.read_text()
old = '''hl.monitor({
    output   = "eDP-1",
    mode     = "3024x1964@120",
    position = "0x0",
    scale    = 2,
})'''
new = '''-- Disabled by install.sh --pc (MacBook-specific panel).
-- Add your PC monitor rule here after checking `hyprctl monitors all`.
-- hl.monitor({
--     output   = "eDP-1",
--     mode     = "3024x1964@120",
--     position = "0x0",
--     scale    = 2,
-- })'''
if old in text:
    p.write_text(text.replace(old, new, 1))
PY
        fi

        hypridle_file="$HOME/.config/hypr/hypridle.conf"
        if [[ -f "$hypridle_file" ]]; then
            ac_path=""
            for candidate in /sys/class/power_supply/*/online; do
                [[ -e "$candidate" ]] || continue
                ps_dir="$(dirname "$candidate")"
                if [[ -f "$ps_dir/type" ]] && [[ "$(cat "$ps_dir/type")" == "Mains" ]]; then
                    ac_path="$candidate"
                    break
                fi
            done
            if [[ -n "$ac_path" ]]; then
                sed -i "s|/sys/class/power_supply/macsmc-ac/online|$ac_path|g" "$hypridle_file"
                printf '  [pc] hypridle.conf AC sensor -> %s\n' "$ac_path"
            else
                sed -i 's|on-timeout = sh -c .*macsmc-ac.*|# Desktop detected (no Mains sensor): uncomment to suspend after 15 min\n    # on-timeout = systemctl suspend|' "$hypridle_file"
                printf '  [pc] hypridle.conf: no Mains power supply detected; commented battery-only suspend\n'
            fi
        fi

        btop_file="$HOME/.config/btop/btop.conf"
        if [[ -f "$btop_file" ]]; then
            sed -i 's|^net_iface = "wlan0"|# net_iface = "wlan0"|' "$btop_file"
            printf '  [pc] btop.conf: commented net_iface = "wlan0" for auto-detection\n'
        fi
    fi
fi

# 6. Enable ssh-agent user service (UWSM manages hypridle, hyprpolkitagent, mako, portals)
if [[ "$SKIP_SERVICES" -eq 0 ]]; then
    if command -v systemctl >/dev/null 2>&1; then
        printf '==> Enabling ssh-agent.service (user)\n'
        run systemctl --user daemon-reload || true
        run systemctl --user enable --now ssh-agent.service || printf '  [note] Enable ssh-agent.service after logging into your graphical session.\n'
    fi
fi

# 7. Set default login shell to Zsh
if [[ "$SKIP_SHELL" -eq 0 ]]; then
    zsh_bin="$(command -v zsh || true)"
    current_shell="$(getent passwd "$USER" | cut -d: -f7)"
    if [[ -n "$zsh_bin" && "$current_shell" != "$zsh_bin" ]]; then
        printf '==> Changing login shell to %s\n' "$zsh_bin"
        run chsh -s "$zsh_bin"
    else
        printf '==> Login shell already %s\n' "${current_shell:-unknown}"
    fi
fi

# 8. Validate Hyprland Lua syntax
if command -v luac >/dev/null 2>&1 && [[ "$DRY_RUN" -eq 0 ]]; then
    printf '==> Checking Hyprland Lua syntax\n'
    luac -p "$HOME/.config/hypr/hyprland.lua" "$HOME/.config/hypr/modules/"*.lua && printf '  [ok] luac passed\n'
fi

cat <<'EOF'

=== Done! Next checks on your PC before Step 4.3 ===
  1. Verify Hyprland 0.55+ (ideally 0.57.x): hyprctl version
  2. Check monitors & add explicit rule AFTER fallback in ~/.config/hypr/modules/monitors.lua:
       hyprctl monitors all
  3. Review ~/.config/hypr/modules/keybinds.lua for kbd_backlight and XF86Search
  4. Review ~/.config/hypr/hypridle.conf suspend timeout (desktop vs. laptop)
  5. Log in to Hyprland (UWSM) and run:
       hyprctl configerrors
       systemctl --user status hypridle hyprpolkitagent mako xdg-desktop-portal-hyprland ssh-agent
EOF
