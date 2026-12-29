# dotfiles-cachyos

Private snapshot of Adam's Arch / Hyprland / Kitty / Zsh / Yazi configuration and setup notes, captured right after **Step 4.2** (ready for PC-specific tweaking before **Step 4.3 — Window layouts and tiling behavior**).

## What's Inside

- `dotfiles/` — Allowlisted user configs (`.zshenv`, `.gitconfig`, `~/.config/{bat,btop,dust,eza,fd,git,hypr,kitty,lazygit,ncdu,oh-my-posh,ripgrep,systemd/user/ssh-agent.service,tealdeer,waybar,yazi,zsh}`).
  - **Excluded:** SSH keys, GPG material, browser profiles, cookies, AI app data, shell history, caches, and `/etc`.
  - Note: `dotfiles/.gitconfig` contains your Git identity (`user.name` / `user.email`) — keep this repository **private**.
- `project/asahi-setup-gemini/` — Project docs (`GEMINI.md`, `roadmap.md`, `configuration-changelog.md`, `master-reference.md`, `system-inventory/`).
- `packages-repo.txt` / `packages-aur.txt` — Portable package lists filtered from live `pacman -Qqen` / `pacman -Qqem` (no Asahi/ARM/boot packages).
- `install.sh` — Idempotent installer with `--pc` adjustments and automatic backups of any overwritten files.

## Push to a Private Remote (GitHub / GitLab)

`gh` was not installed on the MacBook, so this repo was initialized locally with mode `700`. To host it privately:

1. Create an empty **private** repository (e.g. `dotfiles-cachyos`) on GitHub or GitLab.
2. From the MacBook:
   ```sh
   cd ~/dotfiles-cachyos
   git remote add origin git@github.com:<YOUR_USER>/dotfiles-cachyos.git
   git push -u origin main
   ```

## Fresh CachyOS PC Setup

```sh
git clone git@github.com:<YOUR_USER>/dotfiles-cachyos.git ~/dotfiles-cachyos
cd ~/dotfiles-cachyos
./install.sh --dry-run --pc   # preview first
./install.sh --pc             # install packages, copy dotfiles, apply PC tweaks
```

### Flags

| Flag | Effect |
|---|---|
| `--pc` | Disables the MacBook `eDP-1` monitor rule (uses wildcard fallback), replaces the `macsmc-ac` battery check in `hypridle.conf`, and lets `btop` auto-detect the network interface |
| `--dry-run` | Prints every action without modifying files or installing packages |
| `--skip-packages` | Skip `pacman` repo packages |
| `--skip-aur` | Skip AUR packages (`paru`) |
| `--skip-services` | Skip enabling `ssh-agent.service` |
| `--skip-shell` | Skip `chsh -s /usr/bin/zsh` |

## PC Checklist Before Starting Step 4.3

1. Verify Hyprland version is `0.55+` (ideally `0.57.x`): `hyprctl version`
2. Check monitor names/modes: `hyprctl monitors all` — add an explicit rule **after** the wildcard fallback in `~/.config/hypr/modules/monitors.lua`.
3. Check `~/.config/hypr/modules/keybinds.lua`: remove or adapt `kbd_backlight` and `XF86Search` if your PC keyboard doesn't have them (`brightnessctl --list`).
4. Check `~/.config/hypr/hypridle.conf`: confirm suspend behavior (desktop vs. laptop AC path from `ls /sys/class/power_supply/`).
5. Check `~/.config/waybar/config.jsonc`: no MacBook notch on a PC, so `height: 30` is already fine.
6. Log in to **Hyprland (UWSM)** from your display manager and verify:
   ```sh
   hyprctl configerrors
   systemctl --user status hypridle hyprpolkitagent mako xdg-desktop-portal-hyprland ssh-agent
   ```
7. Review `~/Documents/asahi-setup-gemini/GEMINI.md` and note PC hardware differences before continuing with **Step 4.3**.
