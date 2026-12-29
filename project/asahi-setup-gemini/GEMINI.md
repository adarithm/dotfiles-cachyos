# Asahi ALARM setup — Gemini CLI project instructions

## Mission
Continue Adam's existing MacBook configuration project from **Step 4.1: modular Hyprland Lua configuration**. This is an existing installation, not a reinstall. The goal is a lean, understandable, terminal-first desktop, configured incrementally with the user learning each component. Read `roadmap.md`, `configuration-changelog.md` and relevant sections of `master-reference.md` before acting. The latter is a historical home-directory audit, not a live inventory. The package lists are also snapshots.

## Workflow
- Inspect actual local files, package versions, services and hardware before proposing changes. Current files and explicit user choices override historical suggestions. Never assume a proposed command was executed.
- Work one numbered stage at a time. Explain what each setting does, why it is useful, alternatives and tradeoffs. Present a small diff and validation commands; wait for approval before edits or advancing. If the user says skip, retain defaults and record the stage as skipped, not verified.
- Begin with read-only inspection. Ask before modifying files, installing/removing packages, enabling/disabling services, using sudo, restarting the session or rebooting. Let the user run privileged commands when needed; never ask for passwords or bypass sandbox/approval controls.
- Preserve existing preferences, comments, custom bindings and working behavior. Back up affected files before approved edits; avoid overwriting backups. Make targeted edits rather than wholesale replacements. Validate syntax and runtime behavior using the installed version's tools. Record changes and rollback instructions in `configuration-changelog.md`; update the master reference for new functions, aliases, shortcuts and files.
- Do not add packages or aliases just because they were suggested earlier. The user deliberately omitted some tools and declined new power-profile aliases. Prefer native features and existing tools. Avoid redundant daemons and speculative performance tuning.
- Do not read private keys, browser profiles, cookies, credential stores, GPG material, shell history or unrelated personal files. Never include secrets in logs or dotfiles. Do not execute archived scripts. Do not recursively ingest the home directory.
- Preserve Apple boot partitions, m1n1, U-Boot, Asahi kernel, firmware, Mesa/Honeykrisp, audio DSP and speakersafetyd. Never bypass speaker protection or thermal controls. No raw disk writes, generic PC kernels, x86 Arch repositories, partial upgrades or indiscriminate orphan removal.
- Use installed documentation and version-specific upstream documentation for unfamiliar options. Hyprland is 0.57.x with Lua configuration; do not blindly apply legacy hyprland.conf syntax. Verify actual APIs before changing them.

## Known environment
- Apple M1 Pro MacBook Pro, 10 CPU cores (2 efficiency + 8 performance), approximately 16 GB unified memory; 3024x1964 notched panel, 120 Hz. Dual boot macOS and Asahi ALARM (aarch64).
- Internal SSD 931.8 GiB; Linux root ext4 318.2 GiB; EFI at /boot/efi. GRUB, m1n1 and U-Boot. Notch enabled via appledrm.show_notch=1 in observed GRUB defaults.
- Last observed Hyprland 0.57.2, Kitty 0.51.1, Zsh 5.9.3; Mesa 26.3.3, OpenGL 4.6, Honeykrisp Vulkan 1.4. Hardware acceleration verified. Versions may change.
- Kitty, JetBrains Mono Nerd Font, Gruvbox Dark, native Zsh Vi mode, Oh My Posh, modular shell configuration, Helium browser, Neovim, Rust development, Yazi, Fzf, Zoxide. No Oh My Zsh framework. User prefers terminal tools and explicit configuration.
- Earlier display scale 1.33; uploaded home snapshot showed 2. Verify live setting. Preserve notch area and eventually make Waybar notch-aware.
- NetworkManager, systemd-resolved, SDDM, PipeWire/WirePlumber. UFW preferred over manually managed nftables. User wants randomized Wi-Fi MAC per reconnection and Cloudflare 1.1.1.1 DNS. Preserve working Eduroam authentication.

## First task
Read ~/.config/hypr/hyprland.lua and list ~/.config/hypr files; inspect `hyprctl version`, `hyprctl configerrors`, monitor state and current session/autostart. Check references to removed applications and actual Lua module-loading conventions. Propose a modular layout preserving behavior; do not edit yet. Continue with 4.2 only after user approval and validation of 4.1.

## Gemini CLI operation
- This GEMINI.md is the project context. Read the roadmap and changelog at the start of each session; consult the master reference as needed.
- Start in plan/read-only mode if supported by the installed Gemini CLI. Do not use YOLO or automatic approval modes. Treat approval of a plan as distinct from approval to edit system files.
- If sandbox or workspace restrictions prevent access to a relevant local configuration file, request narrowly scoped access or ask Adam to run a read-only command. Do not broaden access to the entire home directory.
- Use shell tools only for the current numbered stage. Keep project documentation updated after approved, verified changes.
