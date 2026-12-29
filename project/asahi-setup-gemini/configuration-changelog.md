# Configuration handoff and changelog

## Historical baseline — December 28–29, 2026

The accompanying master reference was produced from a home archive before the subsequent system audit. It documents 6 custom callable shell functions, 4 ZLE functions, 53 unique Zsh aliases, 35 Kitty mappings, 51 Hyprland bindings and 5 Yazi mappings at that time. Do not treat counts as current. The accompanying package snapshot has 750 packages, 106 explicit, 4 foreign (antigravity, helium-browser-bin, oh-my-posh, paru), 2 then-orphaned (go, rust). User selected removal candidates htop, net-tools, nwg-dock-hyprland, nwg-displays, dolphin, glmark2, mesa-demos, ex-vi-compat, go; actual removals not confirmed. Rust may need marking explicit if retained.

## System changes since home snapshot

| Area | Path or unit | Status / intent |
|---|---|---|
| GRUB | /etc/default/grub | Observed original timeout 5, quiet loglevel=3, notch enabled. Proposed timeout 2, recovery entries, menu colors; not confirmed. |
| Pacman | /etc/pacman.conf, /etc/pacman.d/hooks/99-package-inventory.hook | Proposed usability options and optional inventory hook; not confirmed. Step 1 skipped. |
| CPU | /usr/local/bin/asahi-power-profile, /etc/systemd/system/asahi-power-profile.service, /etc/udev/rules.d/99-asahi-power-profile.rules | Service enabled observed. Intended schedutil on battery, performance on AC for policy2/6; policy0 schedutil in proposed script. User may prefer all cores performance on AC; inspect actual script. macsmc-ac type Mains verified. No aliases requested. |
| Battery | /etc/systemd/system/asahi-battery.service | Enabled observed. Proposed 75% start / 80% end; verify actual sysfs values and service success. Estimated health 82.4% from supplied capacity values. |
| Idle | /etc/systemd/logind.conf.d/10-laptop.conf, ~/.config/hypr/hypridle.conf | Proposed lid suspend, 3 min dim, 5 min lock, 6 min display off, 15 min suspend on battery only. Not verified. |
| System services | sshd, systemd-homed, systemd-networkd, first-boot | No longer running/enabled as applicable in observed follow-up. NetworkManager and resolved retained. |
| Timers | fstrim.timer, paccache.timer | Scheduled in observed output, alongside man-db, tmpfiles, shadow and keyring sync. |
| DNS/MAC | /etc/NetworkManager/conf.d/20-mac-randomization.conf, /etc/systemd/resolved.conf.d/10-dns.conf, optional NM DNS override and resolv.conf symlink | User requested rotating MAC on reconnect and 1.1.1.1. Proposed per-profile DNS and opportunistic DoT; verify actual state and Eduroam compatibility. |
| Bluetooth | /etc/bluetooth/main.conf | Proposed privacy and pairing defaults, not verified. |
| Firewall | ufw.service, /etc/default/ufw, /etc/ufw/ | User chose UFW. Intended deny incoming/routed, allow outgoing, IPv6 enabled, low logging. Verify active rules and no competing firewall. |
| SSH | ~/.ssh/config, ~/.config/systemd/user/ssh-agent.service, ~/.zshenv | Proposed shared agent at $XDG_RUNTIME_DIR/ssh-agent.socket. User reported ssh-add could not connect; fix suggested, no success confirmed. Never inspect private key contents. |
| Logs | /etc/systemd/journald.conf.d/10-storage.conf | Optional retention limits suggested, not confirmed. |

## Outstanding terminal audit

Check persistent history, plugin order (Fzf/Zoxide before autosuggestions, syntax highlighting last), duplicate lg alias, ZDOTDIR bootstrap (inherited ZDOTDIR may bypass ~/.zshenv), frg filename/line handling, fman section preservation, interactive environment placement, autosuggestion length. The ZDOTDIR issue may explain the SSH_AUTH_SOCK reload problem. Check before changing. Preserve intentional omissions. Waybar center title may conflict with notch; inspect current bar. Review lock-screen permissions for launcher/microphone bindings.

## New changes

### 2026-12-29 — Step 4.1: Modular Hyprland Lua configuration
- **Files modified:** `~/.config/hypr/hyprland.lua` (converted into entry point with explicit `require("modules.*")` calls).
- **Files created:** `~/.config/hypr/modules/{vars,env,monitors,autostart,appearance,animations,layouts,input,keybinds,rules}.lua` (owned by `adam:adam`).
- **Behavior changes (Option B, approved):**
  - Removed broken `nwg-dock-hyprland -d` autostart line (`nwg-dock-hyprland` package is not installed; pre-existing PID 797 may remain until logout/restart).
  - Repointed `vars.fileManager` (`Super+E`) from removed `dolphin` to `kitty -e yazi`.
  - All other settings, comments, and 51 bindings preserved verbatim; mixed tab/space indentation cleaned up in `input.lua` and `keybinds.lua`.
- **Rationale:** Matches roadmap steps 4.2–4.11 1-to-1; leverages Hyprland 0.57.2's scope-isolated `require()` and avoids global state via `modules/vars.lua`.
- **Backup / Approval:** User explicitly approved 10-file layout, Option B cleanup, and **no backup file**.
- **Validation:**
  - `luac -p ~/.config/hypr/hyprland.lua ~/.config/hypr/modules/*.lua` → `luac OK`.
  - `hyprctl reload` → `ok`; `hyprctl configerrors` → empty.
  - `hyprctl binds` count → `51` (unchanged from pre-change snapshot); `Super+E` registered via `HL.Dispatcher(exec_cmd)`.
  - Verified live options (`gaps_in=4`, `gaps_out=12`, `border_size=1`, `rounding=8`, `inactive_opacity=0.9`, `natural_scroll=true`, `clickfinger_behavior=true`, `disable_hyprland_logo=true`, `force_default_wallpaper=0`) unchanged.
- **Rollback (no backup file per user request):** Concatenate the contents of `modules/*.lua` back into `~/.config/hypr/hyprland.lua` (replacing `vars.*` in `keybinds.lua` with `local` variables, optionally restoring `nwg-dock-hyprland -d` / `dolphin`), remove `~/.config/hypr/modules/`, and run `hyprctl reload`. Or compare against stock `/usr/share/hypr/hyprland.lua`.
- **Live observations noted (not changed):** `hypridle.conf` exists and `hypridle.service`, `hyprpolkitagent.service`, `mako.service`, `ssh-agent.service`, and `xdg-desktop-portal-*.service` are active under UWSM (`uwsm start -e -D Hyprland hyprland.desktop`). `XF86AudioMicMute` and `XF86Search` had already had `locked = true` removed prior to Step 4.1. `hyprshutdown` is not installed (`Super+M` falls back safely).


### 2026-12-29 — Step 4.2: Monitor, scaling and notch management
- **Files modified:** `~/.config/hypr/modules/monitors.lua`.
- **Changes (approved):**
  - Placed wildcard fallback `hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })` **first** because Hyprland 0.57.2 applies matching `hl.monitor()` calls in order (last match wins; placing it after `eDP-1` caused `auto` = `1.3333334` to override `eDP-1`).
  - Enabled `debug.disable_scale_checks = true` (Option B) for `scale = 1.5` on `3024x1964` (`1964 / 1.5 = 1309.33`).
  - Set `eDP-1` to `3024x1964@120`, `position = "0x0"`, `scale = 1.5`.
  - Left `reserved_area` unset (will match Waybar height to ~`50 px` in Step 10) and `xwayland.force_zero_scaling` at default `false`.
  - Omitted `vrr`/`hdr` (`hyprctl monitors all` reports `vrrCapable: no`, `hdr: no`, `bt2020: no`).
- **Validation:**
  - `luac -p ~/.config/hypr/modules/monitors.lua` → `luac OK`.
  - `hyprctl reload` → `ok`; `hyprctl configerrors` → empty.
  - `hyprctl monitors all` → `eDP-1` at `3024x1964@120.00000`, `scale: 1.5`, `reserved: 0 30 0 0`.
  - `hyprctl layers` → Waybar spans `0 0 2016 30`.
- **External display note:** `apple-dcp` drove `HDMI-A-1` at `1920x1080@240` earlier (`01:05:37`) before unplug (`01:06:32`). The USB-C hub plugged into `port0` at `01:06:39` enumerated USB 2.1/3.1 hub + card reader only — no DP Alt Mode altmode or Thunderbolt display enumerated yet.
- **Rollback:** Set `scale = 2` (or `1.3333333`), remove the `debug.disable_scale_checks` block, and run `hyprctl reload`.

### 2026-12-29 — Step 4.2 update: Revert `eDP-1` scale to `2`
- **Files modified:** `~/.config/hypr/modules/monitors.lua`.
- **Changes (approved):** Reset `eDP-1` to `scale = 2` (`1512x982` logical; notch `37` logical px → `37-38 px` Waybar in Step 10) and removed `debug.disable_scale_checks = true`. Kept wildcard fallback rule first.
- **Validation:** `luac -p` → `luac OK`; `hyprctl reload` → `ok`; `hyprctl configerrors` → empty; `debug:disable_scale_checks` → `false (set: false)`; `eDP-1` → `3024x1964@120.00000`, `scale: 2`; Waybar → `0 0 1512 30`.
