# Roadmap

Status labels: verified = observed output; covered = instructions given, implementation not necessarily confirmed; deferred/skipped = no assumption of completion.

1. System foundations — partially covered, remaining stages explicitly skipped. Boot/partition layout observed; GRUB edits and Pacman changes not confirmed. Kernel/initramfs left alone.
2. Apple Silicon hardware — GPU verified; CPU topology verified; AC governor and battery services later observed enabled, runtime behavior still needs verification. Thermal defaults retained; suspend and audio covered; remaining hardware stages skipped by request.
3. Packages, services and security — package snapshot audited; service cleanup verified (19 enabled, 16 running, zero failed before UFW/SSH-agent work); user service audit deferred. NetworkManager, DNS/MAC, Bluetooth, UFW, SSH covered. SSH agent connection error was addressed but not confirmed resolved. Resource and final cleanup instructions given; results not supplied.
4. Hyprland core — CURRENT, start 4.1.
   - 4.1 Modular Lua configuration structure
   - 4.2 Monitor, scaling and notch management
   - 4.3 Window layouts and tiling behavior
   - 4.4 Workspaces and special workspaces
   - 4.5 Trackpad, input and gestures
   - 4.6 Window rules and application behavior
   - 4.7 Borders, gaps and rounding
   - 4.8 Shadows, blur and transparency
   - 4.9 Custom animation curves
   - 4.10 Gruvbox compositor theme
   - 4.11 Session management and autostart (include deferred 3.3)
   - 4.12 Performance and final validation
5. Keyboard and controls — media keys, Vim navigation, clipboard, screenshots; keyboard backlight binding previously fixed.
6. Terminal integration — revisit outstanding audit findings, not a rebuild.
7. Launcher and desktop integration — Hyprlauncher, default applications, desktop entries.
8. Terminal environment — extensively configured; actual snapshot differs from suggestions. See master reference.
9. Mako notifications and DND (F6).
10. Waybar notch-aware layout and modules.
11. Wallpaper, lock/idle refinement, GTK/Qt/icons/cursors.
12. Neovim and development toolchains; gaming/FEX/Steam if requested; final dotfiles and system audit.

Later stage numbering is provisional; confirm with user. Do not jump ahead or silently reopen skipped stages.
