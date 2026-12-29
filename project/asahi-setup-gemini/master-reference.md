# Asahi ALARM — master system reference and configuration audit

**Snapshot:** `adam-home-no-cache-cargo.7z` (December 28, 2026 setup).  
**Platform:** Apple M1 Pro MacBook Pro, Arch Linux ARM / Asahi ALARM, Hyprland, Kitty, Zsh.  
**Purpose:** Reference for the actual custom functions, aliases, keybindings, desktop behavior and configuration present in the uploaded home directory; starting point for a more thorough pass through steps 1–7.

## 0. Scope and evidence

- The archive contains 1,943 entries, including 1,614 regular files. Only relevant configuration files and the saved system baseline were inspected; browser profiles, credentials, GPG material, command history, AI application data and unrelated personal files were not read for this report.
- Counts: **6 callable custom Zsh functions**, **4 custom ZLE hook/widget functions**, **54 alias definitions / 53 unique alias names**, **35 explicit Kitty mappings**, **51 Hyprland bindings after expanding the workspace loop**, and **5 custom Yazi mappings**. Bash has two additional aliases. Plugin-generated functions and default application bindings are not counted as custom definitions.
- Configuration present is not proof that the binary is installed or that a setting is active. The archive contains no current Pacman database, `/etc`, boot partition, live systemd state or kernel logs. The package/service files are the **initial baseline**, not a current inventory. No files on your computer were changed; no archived scripts were executed.
- TOML, YAML and Waybar JSON syntax parsed successfully for the inspected files; Git parsed its configuration and the Delta style values. Zsh, Kitty, Hyprland and the installed ARM application versions were not available for runtime validation. App-specific schemas are not fully verified.
- Omitted packages or suggested configuration files are not treated as mistakes. Current choices override earlier instructions.

## 1. Audit and recommended corrections

### A. Restore persistent history if wanted (high)

**Evidence:** `~/.config/zsh/options.zsh:1–28` contains directory, globbing and interactive options, but no `HISTFILE`, `HISTSIZE`, `SAVEHIST` or history options. The archive has a Zsh state directory but no history file in it. A system-wide config could still supply history; check before changing it. Without a history file and nonzero save size, Fzf history and history-based autosuggestions cannot reliably persist across restarts.

```zsh
print -r -- "HISTFILE=$HISTFILE HISTSIZE=$HISTSIZE SAVEHIST=$SAVEHIST"
setopt | grep -i hist
mkdir -p "$XDG_STATE_HOME/zsh"
```

If unset and you want shared persistent history, prepend to `options.zsh`:

```zsh
HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=120000
SAVEHIST=100000
setopt EXTENDED_HISTORY SHARE_HISTORY HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS HIST_REDUCE_BLANKS HIST_VERIFY
```

`HIST_IGNORE_SPACE` is not a guarantee of secrecy. The in-memory limit is deliberately larger than the saved limit.

### B. Fix plugin initialization order (high)

**Evidence:** `plugins.zsh:7,16,51,63–74`: autosuggestions and syntax highlighting are sourced before Fzf, Zoxide and the custom Zoxide widget. The main `.zshrc` sources this module last, which is good, but the internal ordering should also be corrected. Move the existing Fzf block and Zoxide block (including its widget and bindings) to the top, then autosuggestions, then syntax highlighting and its style assignments. Keep the existing plugin paths, and test widgets after restart. This avoids compatibility problems with widgets defined after highlighting initialization, especially on older versions.

### C. Duplicate alias (medium)

**Evidence:** `aliases.zsh:6,57`: `lg` first points to Eza, then to Lazygit. The latter wins. If you want both, change line 6 to:

```zsh
alias lgit='eza -lah --git --icons=auto --group-directories-first'
```

Do not add `lgit` if you intentionally no longer want the Eza Git listing; simply remove the first `lg` definition instead.

### D. ZDOTDIR bootstrap and environment reload (medium)

**Evidence:** `~/.zshenv:6` exports `ZDOTDIR`, but `~/.config/zsh/.zshenv` is absent. A child Zsh with inherited `ZDOTDIR` searches that directory for `.zshenv`, not the home file. Exported variables generally survive, but editing the home `.zshenv` and running `exec zsh` may not apply changes. For immediate testing:

```zsh
exec env -u ZDOTDIR zsh
```

For a durable solution, create `~/.config/zsh/.zshenv` containing `source "$HOME/.zshenv"` (the home file does not source the XDG file, so no recursion). Alternatively keep a small home bootstrap and put shared settings in the XDG file. Keep Fzf/Zoxide options in the interactive configuration if you prefer; their current placement is not itself a functional failure.

### E. Ripgrep interactive editor (medium)

**Evidence:** `functions.zsh:23–37`: `frg` parses `filename:line:text`, but `rg` can omit filenames when searching one file. Add `--with-filename` to the existing `rg` invocation. Also pass `--` to Bat before the filename if desired. Filenames containing colons/newlines remain unsupported by this simple format. Do not assume `frg` accepts arbitrary Ripgrep flags: `--` intentionally marks the beginning of the pattern/path arguments.

```zsh
selected=$(rg --no-heading --with-filename --line-number --color=always -- "$@" |
    fzf --ansi --no-multi --delimiter ':' \
        --preview 'bat --color=always --highlight-line {2} -- {1}' \
        --preview-window 'right:60%:+{2}-/2') || return
```

### F. Manual page selection (low)

**Evidence:** `functions.zsh:39–47`: `fman` extracts only the name, not the section, so choosing `printf (3)` can open another section. Example replacement for normal `man -k` output:

```zsh
fman() {
    local selected page section
    selected=$(man -k . | fzf --no-multi) || return
    page=$(print -r -- "$selected" | awk '{print $1}')
    section=$(print -r -- "$selected" | sed -n 's/^[^(]*(\([^)]*\)).*/\1/p')
    [[ -n "$page" && -n "$section" ]] && man "$section" "$page"
}
```

### G. Notch and desktop policy (medium)

**Evidence:** `hyprland.lua:6–11` requests 3024×1964 at 120 Hz and **scale 2**. This is different from the earlier 1.33 setting but is not a mistake if intentional. `waybar/config.jsonc:4–7` requests a 30 logical pixel bar and puts `hyprland/window` in the center. At scale 2, the 74 physical pixel notch strip is about 37 logical pixels; the center title may be obscured and the requested bar may be shorter than the strip. Actual bar height can be increased by module/CSS sizing. Revisit the layout later: remove the center title or move it to a side; reserve the full strip; verify with `hyprctl monitors` and actual visual placement. At scale 1.33 the strip would be about 56 logical pixels.

`hyprland.lua:274–280` sets `locked=true` on mute, microphone mute and launcher; the launcher does not need to run on the lock screen. Remove `locked=true` from `XF86Search` unless deliberately desired. Microphone mute while locked may be a useful privacy control; keep or change by preference. Remove `repeating=true` from toggle-only audio/mic mute if holding the key causes repeated toggling. Explicitly target the panel backlight for unmodified brightness keys if `brightnessctl` ever selects the wrong device.

### H. Other improvements, not required fixes

- `plugins.zsh:4`: suggestions stop beyond 20 characters. Set 100 or remove the limit if long commands matter; history-only strategy is an optional performance trade-off. `KEYTIMEOUT=20` (200 ms) is a reasonable choice for `jk` escape.
- `options.zsh:13`: `GLOB_DOTS` includes dotfiles in shell globs, including destructive operations. Consider `unsetopt GLOB_DOTS` if that surprises you.
- `~/.zshenv:37`: global `--multi` affects generic Fzf calls; use `--no-multi` for single-result workflows (already done in most functions). `fe` and `fcd` use newline-delimited paths, so unusual filenames containing newlines are not handled. `y` should check `mktemp` succeeded before calling Yazi, and could use an `always` cleanup block. These are robustness improvements.
- `~/.config/ripgrep/config`: explicit glob exclusions persist even with `rga`; `rg --no-config -uu` bypasses them. `--heading`/`--line-number` also change noninteractive output; override for scripts.
- `~/.config/zsh/completion.zsh`: original secure `compinit` is retained. Do not switch to `compinit -C` just for speed without understanding its audit trade-off. The completion cache directory was intentionally excluded from the archive; ensure it exists on the actual system.
- `~/.config/zsh/aliases.zsh`: replacements for `ls`, `cat`, `less`, `top`, `df`, `du`, `tree` are interactive conveniences, not identical CLI interfaces. Use `command` to bypass aliases when standard flags/output matter. The original `ps`/`cc` are not shadowed in the snapshot.
- `~/.config/lazygit/config.yml` uses `git.diffRenderers` rather than our older `git.pagers` proposal. Preserve this version-specific choice if working; check your installed version if errors occur. The Delta boolean flag and Dust TOML keys also need runtime verification, not blind changes.
- The baseline enabled both NetworkManager and systemd-networkd, as well as SSH. That is historical, not evidence of a current conflict. Check active services and interface ownership before disabling anything. Do not remove systemd or Asahi components merely because they appear in the baseline.

## 2. Zsh: all custom functions

Source: `~/.config/zsh/functions.zsh` (six functions). The examples describe the actual definitions, not proposed additions.

| Function | Usage | Implemented behavior | Dependencies / limitations |
|---|---|---|---|
| `fe` | `fe ~/.config` | Fd lists hidden files except `.git`; Fzf selects one or more with Bat previews; opens in Neovim | fd, fzf, bat, nvim; newline-separated paths |
| `fcd` | `fcd ~` | Fd lists directories; Fzf selects one with Eza tree preview; changes parent shell directory | fd, fzf, eza; respects Fd ignore rules |
| `frg` | `frg brightnessctl ~/.config/hypr` | Ripgrep matches → Fzf with highlighted Bat preview → Neovim at matching line | rg, fzf, bat, nvim; single-file filename bug and colon-path limitation above |
| `fman` | `fman` | Searches `man -k .`, selects a manual, opens it | man-db, fzf, awk; loses section number |
| `fpkg` | `fpkg` | Lists installed package names and previews `pacman -Qi` | pacman, fzf; does not install/remove |
| `y` | `y ~/Pictures` | Launches Yazi with temporary cwd file; on exit changes shell cwd and removes temp file | yazi, mktemp; uses builtin cd and unaliased cat |

### Internal ZLE functions (four)

| Function | Source | Trigger / behavior |
|---|---|---|
| `zle-keymap-select` | `keybindings.zsh:33` | On keymap changes, prints terminal escape for block cursor in normal mode or beam in insert mode |
| `zle-line-init` | `keybindings.zsh:44` | On new command line, selects `viins` and beam cursor |
| `_yazi_widget` | `keybindings.zsh:75` | Ctrl+O in both Vi maps; invalidates line display, runs `y`, resets prompt |
| `_zoxide_widget` | `plugins.zsh:66` | Ctrl+G in both Vi maps; runs `zi`, resets prompt |

### Plugin-provided and autoloaded functions

These are not handwritten function bodies in the archive: `up-line-or-beginning-search`, `down-line-or-beginning-search`, `edit-command-line`, `fzf-file-widget`, `fzf-history-widget`, `fzf-cd-widget`, `autosuggest-accept`, `z`, `zi`, `compinit`, completion functions and Oh My Posh/plugin internals. `z` and `zi` use the Zoxide database, not Fd's complete directory scan.

## 3. Zsh: complete alias reference

Source: `~/.config/zsh/aliases.zsh`. All 54 definitions below, in file order; `lg` is the only duplicate. Commands in backticks are the actual alias expansions. Standard commands are still available via `command NAME`.

### File listing

| Alias | Expansion |
|---|---|
| `ls` | `eza --icons=auto --group-directories-first` |
| `l` | `eza -lh --icons=auto --group-directories-first` |
| `ll` | `eza -lah --icons=auto --group-directories-first` |
| `la` | `eza -a --icons=auto --group-directories-first` |
| `lg` | `eza -lah --git --icons=auto --group-directories-first` (overridden later) |

### Tree views

| Alias | Expansion |
|---|---|
| `lt` | `eza --tree --level=2 --icons=auto` |
| `ltt` | `eza --tree --level=3 --icons=auto` |
| `tree` | `eza --tree --icons=auto` |

### File viewing

| Alias | Expansion |
|---|---|
| `cat` | `bat --paging=never` |
| `preview` | `bat` |
| `plain` | `bat --style=plain --paging=never` |
| `less` | `less -R` |

### File searching

| Alias | Expansion |
|---|---|
| `f` | `fd` |
| `ff` | `fd --type file` |
| `fdir` | `fd --type directory` |
| `fh` | `fd --hidden` |
| `fa` | `fd --hidden --no-ignore` |
| `fl` | `fd --list-details` |

### Content searching

| Alias | Expansion |
|---|---|
| `rgi` | `rg --ignore-case` |
| `rgf` | `rg --files-with-matches` |
| `rgc` | `rg --count` |
| `rga` | `rg --no-ignore --hidden` |
| `rgl` | `rg --files` |
| `rgw` | `rg --word-regexp` |
| `rgs` | `rg --fixed-strings` |

### System monitoring

| Alias | Expansion |
|---|---|
| `top` | `btop` |
| `monitor` | `btop` |

### Git

| Alias | Expansion |
|---|---|
| `g` | `git` |
| `gs` | `git status --short --branch` |
| `ga` | `git add` |
| `gaa` | `git add --all` |
| `gc` | `git commit` |
| `gcm` | `git commit -m` |
| `gd` | `git diff` |
| `gds` | `git diff --staged` |
| `gp` | `git push` |
| `gpl` | `git pull` |
| `gf` | `git fetch` |
| `gb` | `git branch` |
| `gsw` | `git switch` |
| `gl` | `git log --oneline --graph --decorate --all` |

### Lazygit

| Alias | Expansion |
|---|---|
| `lg` | `lazygit` |

### Filesystem usage

| Alias | Expansion |
|---|---|
| `df` | `duf` |
| `disks` | `duf --only local` |
| `mounts` | `duf --all` |

### Directory usage

| Alias | Expansion |
|---|---|
| `du` | `dust` |
| `du1` | `dust -d 1` |
| `du2` | `dust -d 2` |
| `du3` | `dust -d 3` |
| `duh` | `dust -d 2 ~` |

### Interactive disk analysis

| Alias | Expansion |
|---|---|
| `diskusage` | `ncdu -r -x` |
| `diskhome` | `ncdu -r -x ~` |
| `diskroot` | `sudo ncdu -rr -x /` |

### JSON utility

| Alias | Expansion |
|---|---|
| `json` | `jq .` |

### Bash fallback (not Zsh)

`~/.bash_profile` sources `~/.bashrc`; interactive Bash has `ls='ls --color=auto'`, `grep='grep --color=auto'` and a standard user/host/cwd prompt. It does not source the Zsh configuration.

## 4. Zsh: keyboard reference

Source: `keybindings.zsh`, `completion.zsh`, `plugins.zsh`. The following are explicit custom bindings or their immediate native Vi behavior. Kitty's Ctrl+Shift bindings are separate.

| Mode | Key | Action |
|---|---|---|
| Insert | Esc or `jk` | Normal mode; `jk` timeout 200 ms |
| Normal | `i`, `a`, `I`, `A` | Native Vi insert commands |
| Insert | Backspace / Ctrl+H | Delete previous character |
| Insert | Up / Down | History prefix search |
| Normal | `k` / `j` | History prefix search |
| Both | Ctrl+L | Clear screen |
| Insert | Ctrl+Left / Ctrl+Right | Move by word |
| Insert | Home / End | Beginning / end of line |
| Insert | Delete | Delete character |
| Normal | `v` | Edit current command in Neovim |
| Insert | Ctrl+X Ctrl+E | Edit current command in Neovim |
| Both | Ctrl+O | Launch Yazi and sync cwd |
| Insert | Ctrl+F | Accept autosuggestion |
| Insert | Right arrow | Forward character / accept suggestion at end |
| Both | Ctrl+T | Fzf file picker; insert paths |
| Both | Ctrl+R | Fzf history picker (overrides earlier native insert-mode search) |
| Both | Alt+C | Fzf directory picker and cd |
| Both | Ctrl+G | Zoxide interactive jump |
| Completion menu | `h`, `j`, `k`, `l` | Left, down, up, right |
| Completion menu | Tab / Shift+Tab | Next / previous match |
| Completion menu | Ctrl+G | Cancel selection (not Zoxide in this map) |
| Completion menu | Enter | Accept selection (native) |
| Fzf file/history picker | Ctrl+/ | Toggle preview (configured per widget) |
| Fzf multi-select | Tab | Select multiple items where enabled |

### Shell behavior and integration

- `~/.zshenv`: XDG config/data/cache/state; `ZDOTDIR`; Neovim as editor, Helium Browser as browser, Less as pager; unique PATH with `~/.local/bin` and `~/.cargo/bin` prepended. Ripgrep config, Fzf search and appearance, Zoxide database/options, Jq colors.
- `.zshrc`: initializes `LS_COLORS` with `dircolors`, then sources options, completion, keybindings, aliases, functions, prompt, plugins in that order.
- `options.zsh`: implicit `cd`, directory stack (30), duplicate suppression, silent pushd, named-variable cd, extended glob, dotfile globs, numeric sorting, no-match errors, comments, command spelling correction, in-word completion, no beep/flow control, long job lists and immediate job notifications. Bat-powered manual pager (`col -bx | bat -l man -p`); `MANROFFOPT=-c`. No explicit history settings in snapshot.
- `completion.zsh`: compinit dump under `~/.cache/zsh`, complist menu, complete/match/approximate, case-insensitive and partial/substring matching, two-error approximation, grouped descriptions and LS_COLORS, completion caching, alias expansion and parameter suffix behavior, excludes current/parent cd matches. No 24-hour `compinit -C` optimization.
- `plugins.zsh`: history+completion async autosuggestions (20-character limit, muted Gruvbox); main/brackets/pattern syntax highlighters and custom colors for commands, options, paths, strings, operators, comments and bracket depth. Fzf and Zoxide integrations as above.
- Fzf: 60% height, reverse layout, rounded border, inline info, cycling, multi-select, Gruvbox palette. Ctrl+T uses hidden Fd files + Bat preview (300 lines); Alt+C uses Fd directories + Eza tree; Ctrl+R uses history preview. `**` completion is provided by supported Fzf versions.
- Zoxide: database under `~/.local/share/zoxide`, excludes home itself, cache and `/tmp`, resolves symlinks, max age 10000, Eza preview in interactive picker. Native `cd` is retained.
- Oh My Posh: `prompt.zsh` conditionally initializes `gruvbox.toml` with a plain fallback. Two-line prompt: path, Git branch/working/staged status, Rust/Python/Node segments when applicable, execution time above 500 ms, green/red status arrow. No username/host in main theme. Language binaries need to exist for their version segments to work.

## 5. Kitty: all explicit keybindings

Source: `~/.config/kitty/keybindings.conf`. Every mapping uses **Ctrl+Shift** (`kitty_mod`). The 35 rows below are the actual file, not the larger proposed shortcut set. Default Kitty shortcuts not overridden here still depend on the installed Kitty version.

| Key (in addition to Ctrl+Shift) | Action |
|---|---|
| `enter` | `launch --cwd=current --location=hsplit` |
| `backslash` | `launch --cwd=current --location=vsplit` |
| `w` | `close_window` |
| `h` | `neighboring_window left` |
| `j` | `neighboring_window down` |
| `k` | `neighboring_window up` |
| `l` | `neighboring_window right` |
| `left` | `move_window left` |
| `down` | `move_window down` |
| `up` | `move_window up` |
| `right` | `move_window right` |
| `alt+h` | `resize_window narrower 2` |
| `alt+l` | `resize_window wider 2` |
| `alt+j` | `resize_window shorter 2` |
| `alt+k` | `resize_window taller 2` |
| `alt+r` | `resize_window reset` |
| `t` | `launch --type=tab --cwd=current` |
| `q` | `close_tab` |
| `tab` | `next_tab` |
| `alt+tab` | `previous_tab` |
| `1` | `goto_tab 1` |
| `2` | `goto_tab 2` |
| `3` | `goto_tab 3` |
| `4` | `goto_tab 4` |
| `5` | `goto_tab 5` |
| `6` | `goto_tab 6` |
| `7` | `goto_tab 7` |
| `8` | `goto_tab 8` |
| `9` | `goto_tab 9` |
| `r` | `set_tab_title` |
| `space` | `next_layout` |
| `z` | `toggle_layout stack` |
| `c` | `copy_to_clipboard` |
| `v` | `paste_from_clipboard` |
| `f` | `show_scrollback` |

### Kitty appearance and behavior

- Main config imports `theme.conf`, `appearance.conf`, `behavior.conf`, `keybindings.conf` in that order.
- JetBrainsMono Nerd Font Mono, automatic bold/italic, 12 pt, ligatures enabled, nonblinking beam cursor, no trail, 12 pt padding, no margin, 1 pt border, decorations hidden, 90% opacity.
- Native Wayland, monitor synchronization, repaint delay 8 ms, input delay 1 ms. These are user choices, not measured performance optimizations.
- 10,000 scrollback lines and 32 MB pager history; mouse hides after 3 seconds; no copy-on-select; curly URLs; touch scroll multiplier 1; bells off; shell integration `no-cursor`; remote control disabled; confirm close threshold 1.
- Layouts: splits, tall, stack. Bottom slanted powerline tabs, minimum two tabs to show, index/title, bold active tab. Gruvbox Dark palette, orange active tab/selection.
- The file does not explicitly remap PageUp/PageDown, Home/End, font-size or reload/debug shortcuts; Kitty defaults may still provide them. Use `kitty --debug-config` on the MacBook.

## 6. Hyprland: all custom/stock-in-file bindings

Updated for **Step 4.1 (2026-12-29)**: configuration split into `~/.config/hypr/hyprland.lua` (entry point) and `~/.config/hypr/modules/*.lua`. Keybindings live in `modules/keybinds.lua`, importing shared constants from `modules/vars.lua`. `SUPER` is the main modifier (Command key on Apple keyboard). Workspace loop expands to 20 bindings (51 total). No F3 overview or F6 DND binding exists yet.

| Key | Action |
|---|---|
| Super+Q | Launch Kitty |
| Super+C | Close focused window |
| Super+M | Exit session via hyprshutdown if present, otherwise Hyprland exit dispatcher |
| Super+E | Launch Yazi in Kitty (`kitty -e yazi`; updated from removed Dolphin in Step 4.1) |
| Super+V | Toggle floating window |
| Super+R | Launch Hyprlauncher |
| Super+P | Toggle pseudotiling |
| Super+J | Toggle dwindle split direction |
| Super+Left/Right/Up/Down | Focus window in direction (4 bindings) |
| Super+1–9, 0 | Focus workspaces 1–10 (10 bindings) |
| Super+Shift+1–9, 0 | Move active window to workspaces 1–10 (10 bindings) |
| Super+S | Toggle special workspace `magic` |
| Super+Shift+S | Move active window to special workspace `magic` |
| Super+Scroll down/up | Next/previous existing workspace |
| Super+Left mouse drag | Drag window |
| Super+Right mouse drag | Resize window |
| XF86AudioRaiseVolume | Increase default sink volume 5%, capped at 100%; repeat, locked |
| XF86AudioLowerVolume | Decrease default sink volume 5%; repeat, locked |
| XF86AudioMute | Toggle default sink mute; repeat, locked |
| XF86AudioMicMute | Toggle default source mute; repeat (not locked) |
| XF86MonBrightnessUp | Display brightness +5%, exponential curve, minimum 2; repeat, locked |
| XF86MonBrightnessDown | Display brightness −5%, exponential curve, minimum 2; repeat, locked |
| Super+XF86MonBrightnessDown | `kbd_backlight` −10%; repeat, locked |
| Super+XF86MonBrightnessUp | `kbd_backlight` +10%; repeat, locked |
| XF86Search | Hyprlauncher (physical Spotlight key if mapped; not locked) |
| XF86AudioNext | Playerctl next; locked |
| XF86AudioPause | Playerctl play-pause; locked |
| XF86AudioPlay | Playerctl play-pause; locked |
| XF86AudioPrev | Playerctl previous; locked |
| Three-finger horizontal swipe | Switch workspace (gesture, not counted as keybind) |

### Hyprland session and appearance

- Monitor `eDP-1` (`modules/monitors.lua`): `3024×1964@120`, origin `0×0`, `scale = 2` (`1512×982` logical; notch `37` logical px). Full panel mode confirmed live via `appledrm.show_notch=1`. Wildcard fallback (`output = ""`, `preferred`, `auto`, `auto`) is placed **first** so specific rules override it. `vrrCapable=no`, `hdr=no`, `xwayland.force_zero_scaling=false`, `debug.disable_scale_checks=false`. Waybar notch height (`37–38 px`) deferred to Step 10.
- Start event (`modules/autostart.lua`) launches Waybar, two `wl-paste` watchers storing text and images via Cliphist, and a one-time welcome guarded by a state marker. Removed `nwg-dock-hyprland -d` in Step 4.1 (package no longer installed). Clipboard history may retain sensitive copied data; no picker binding is defined here. Under UWSM, `hypridle`, `hyprpolkitagent`, `mako`, and `xdg-desktop-portal-*` run as systemd user services.
- Cursor size 16 for Xcursor and Hyprcursor. Permission enforcement examples commented out.
- Dwindle layout, gaps 4/12, 1 px border, cyan/green active gradient, gray inactive border, no border-resize or tearing. Rounding 8, active/inactive opacity 1.0/0.9, shadows and blur enabled. Kitty opacity and compositor opacity can combine; appearance choice.
- Curves: easeOutQuint, easeInOutCubic, linear, almostLinear, quick and easy spring. Animation leaves: global, border, windows, windowsIn/Out, fadeIn/Out/fade, layers/layersIn/Out, fadeLayersIn/Out, workspaces/workspacesIn/Out, zoomFactor. Pop-in window and fade workspace styles. Dwindle preserves split; master new status master; scrolling fullscreen on one column. Smart-gap examples are commented out.
- Default wallpaper setting 0, Hyprland logo disabled, new top layers allowed over fullscreen. No custom wallpaper config in archive.
- US keyboard layout, focus follows mouse, neutral sensitivity. Trackpad natural scrolling, tap-to-click, tap-and-drag, clickfinger behavior, disable while typing, scroll factor 1. Three-finger horizontal workspace gesture.
- Active window rules: suppress maximize requests, no focus for certain empty-class/title floating XWayland drag windows, float/move `hyprland-run` near bottom-left. Example layer rules commented out.

### Waybar and dock

`~/.config/waybar/config.jsonc`: top layer, top edge, height 30; left workspaces; center active window; right tray, audio, network, battery, clock. Tray spacing 10. Audio displays percentage or muted; click toggles default sink mute. Wi-Fi displays SSID/signal, Ethernet IP, offline state and interface/IP tooltip. Battery warning 30%, critical 15%, charging format. Clock weekday/day/month/24-hour time, calendar tooltip. No custom Waybar CSS in snapshot.

`~/.config/nwg-dock-hyprland/style.css`: purple-gray rounded background, 10 px box padding, active underline, button padding/margins, hover highlight. Dock autohides via Hyprland start command. Not Gruvbox yet; preference rather than defect.

## 7. Yazi: custom mappings and behavior

Source: `~/.config/yazi/keymap.toml` (five custom mappings).

| Keys in sequence | Action |
|---|---|
| `g c` | cd `~/.config` |
| `g H` | cd `~/.config/hypr` |
| `g k` | cd `~/.config/kitty` |
| `g z` | cd `~/.config/zsh` |
| `g e` | cd `/etc` |

Yazi default navigation (not custom): h/j/k/l, gg/G, Space select, v visual, y copy, x cut, p paste, d trash, D permanent delete, r rename, a create, . hidden, / find, s/S search, z/Z jump, t tab, [/] tab navigation, q quit. Check `~` help for version-specific defaults before destructive operations.

`yazi.toml`: 1:3:4 pane ratio, natural case-insensitive sorting, directories first, size line mode, hidden and symlink entries shown, scrolloff 5, click/scroll mouse. No preview wrapping, tab size 4, max 1600×1200, triangle filter, quality 85. Text/JSON/TOML use blocking Neovim opener; external open uses xdg-open. `theme.toml`: Gruvbox Dark for both dark/light. `package.toml` records `bennyyip/gruvbox-dark`; the flavor directory and theme files are present. No custom Yazi plugins listed.

## 8. CLI utilities: implemented configuration

| Utility | File / configuration | Actual behavior |
|---|---|---|
| Eza | `~/.config/eza/theme.yml` | Gruvbox file types, permissions, sizes and Git status; listing/tree aliases |
| Bat | `~/.config/bat/config` | Gruvbox dark, numbers/changes/header/grid, italics, automatic paging/wrapping, 4-space tabs, Less -RF |
| Fd | `~/.config/fd/ignore` | Excludes `.git`, `node_modules`, `target`, `__pycache__`, `.venv`, `.cache`; hidden search via aliases/widgets |
| Ripgrep | `~/.config/ripgrep/config` | Smart case, hidden, headings/line numbers, 200-column previews, unsorted parallel search, Gruvbox colors, same explicit directory exclusions |
| Fzf | `~/.zshenv`, `plugins.zsh`, `functions.zsh` | File/history/directory selection, previews, custom functions, Vi bindings |
| Zoxide | `~/.zshenv`, `plugins.zsh` | Ranked directory history, interactive selection and Ctrl+G |
| Btop | `~/.config/btop/btop.conf` | Gruvbox Dark, transparent theme background, Vim keys, mouse, rounded corners, Braille graphs, 1s update, CPU/mem/net/proc panels, temperatures/frequency/uptime, swap/disk/IO, wlan0 preference, battery/watts where supported, CPU lazy sort, per-total-CPU percentage |
| Yazi | `~/.config/yazi/` | File manager, previews, opener rules, Gruvbox flavor and shell cwd sync |
| Git | `~/.gitconfig`, `~/.config/git/ignore` | Identity configured (not reproduced), Neovim editor, main branch, simple push + automatic upstream, fast-forward-only pull, prune fetch, histogram diff, moved-color, zdiff3, rerere, branch/tag sorting, prompt autocorrect, global ignore |
| Delta | `~/.gitconfig` | Git pager and interactive diff filter, dark Gruvbox syntax, side-by-side, line numbers, hyperlinks, navigation, custom plus/minus/file/hunk styles |
| Lazygit | `~/.config/lazygit/config.yml` | Nerd Font v3 icons, rounded GUI, 30% side panel, Gruvbox theme, Delta renderer without paging/side-by-side, Neovim editing, quit preferences |
| Duf | Zsh aliases | Filesystem usage, local-only and all mounts |
| Dust | `~/.config/dust/config.toml` | Non-reversed display, colors and bars intended; depth aliases |
| Ncdu | `~/.config/ncdu/config` | Dark color, single-filesystem scans; read-only aliases, double read-only root scan |
| Jq | `~/.zshenv`, alias `json` | ANSI colors inherited from Kitty, pretty-print JSON |
| Tealdeer | `~/.config/tealdeer/config.toml` | Noncompact output, no pager, weekly automatic updates, ANSI-styled descriptions/commands/examples |
| Less / man | `options.zsh`, `aliases.zsh` | Less -R, Bat manual highlighting, Fzf manual selector |

### Other observed application configuration

- `~/.config/dolphinrc`: hidden menu bar, fixed Places icon size 22; Dolphin remains the Super+E file manager.
- `~/.config/pavucontrol.ini`: saved 500×400 window, audio filter and meter preferences.
- `~/.config/mimeapps.list`: Antigravity URL scheme handler registered. Browser environment is Helium; actual desktop HTTP/HTTPS handler not established by this file.
- Helium and Antigravity application profile directories exist. Their private contents were excluded from review. No custom Neovim configuration in the archive; Neovim state exists. No user executable files under `~/.local/bin` in archive (binaries may be system-installed).

## 9. Configuration file inventory

The following files are present and were inspected. Paths are relative to home. Generated caches, personal application data and private state are not included.

- `~/.bash_profile`
- `~/.bashrc`
- `~/.config/bat/config`
- `~/.config/btop/btop.conf`
- `~/.config/dolphinrc`
- `~/.config/dust/config.toml`
- `~/.config/eza/theme.yml`
- `~/.config/fd/ignore`
- `~/.config/git/ignore`
- `~/.config/hypr/hypridle.conf`
- `~/.config/hypr/hyprland.lua`
- `~/.config/hypr/modules/animations.lua`
- `~/.config/hypr/modules/appearance.lua`
- `~/.config/hypr/modules/autostart.lua`
- `~/.config/hypr/modules/env.lua`
- `~/.config/hypr/modules/input.lua`
- `~/.config/hypr/modules/keybinds.lua`
- `~/.config/hypr/modules/layouts.lua`
- `~/.config/hypr/modules/monitors.lua`
- `~/.config/hypr/modules/rules.lua`
- `~/.config/hypr/modules/vars.lua`
- `~/.config/kitty/appearance.conf`
- `~/.config/kitty/behavior.conf`
- `~/.config/kitty/keybindings.conf`
- `~/.config/kitty/kitty.conf`
- `~/.config/kitty/theme.conf`
- `~/.config/lazygit/config.yml`
- `~/.config/mimeapps.list`
- `~/.config/ncdu/config`
- `~/.config/nwg-dock-hyprland/style.css`
- `~/.config/oh-my-posh/gruvbox.toml`
- `~/.config/pavucontrol.ini`
- `~/.config/ripgrep/config`
- `~/.config/tealdeer/config.toml`
- `~/.config/waybar/config.jsonc`
- `~/.config/yazi/keymap.toml`
- `~/.config/yazi/package.toml`
- `~/.config/yazi/theme.toml`
- `~/.config/yazi/yazi.toml`
- `~/.config/zsh/.zshrc`
- `~/.config/zsh/aliases.zsh`
- `~/.config/zsh/completion.zsh`
- `~/.config/zsh/functions.zsh`
- `~/.config/zsh/keybindings.zsh`
- `~/.config/zsh/options.zsh`
- `~/.config/zsh/plugins.zsh`
- `~/.config/zsh/prompt.zsh`
- `~/.gitconfig`
- `~/.zshenv`

Additional present theme dependency: `~/.config/yazi/flavors/gruvbox-dark.yazi/` (flavor files, license, README, theme assets). Saved baseline: `~/Documents/system-baseline/{explicit-packages.txt,all-packages.txt,enabled-services.txt}`.

### Proposed but not present in snapshot (not automatically errors)

- `~/.config/hypr/hyprlauncher.conf`, `hypridle.conf`, `hyprlock.conf`, `hyprpaper.conf`; `~/.config/mako/config`; Waybar CSS. Defaults may be used.
- `~/.config/zsh/environment.zsh`; interactive environment remains in `.zshenv`. No step-8.9 advanced functions/aliases beyond those actually listed; no need to implement unwanted ones.
- `~/.config/tokei/tokei.toml`, `~/.config/xh/config.json`, `~/.config/fastfetch/config.jsonc`; package presence is unknown, not assumed missing. No `justfile` found in the archive.
- No custom Pacman/systemd/Rust shortcut aliases from step 8.9, nor `mkcd`, `extract`, `backup`, `conf`, `confsearch`, `psearch`, `windows`, `workspaces`, `monitors`, `health` functions. These are proposed only, not current functionality.
- No `~/.config/zsh/.zshenv` bootstrap; no explicit history settings. These two are actual review items above.

## 10. System baseline (historical only)

The saved inventory has 702 package names, 86 explicit package names and 65 enabled unit files. It predates cleanup and terminal setup: it includes Calamares, netctl and dhcpcd. Do not treat it as the current package list. The baseline includes Asahi core and desktop metapackages, Linux Asahi, m1n1, U-Boot, Mesa, firmware, GRUB, networking, PipeWire, Hyprland and supporting desktop tools. Preserve platform support until dependency and hardware checks are complete.

### Baseline explicit package names (all 86)

```text

alsa-tools
alsa-utils
archlinuxarm-keyring
asahi-alarm-keyring
asahi-calamares-configs
asahi-desktop-meta
asahi-fwextract
asahi-meta
asahi-scripts
base
bluez-tools
bluez-utils
brightnessctl
btrfs-progs
calamares
cliphist
dhcpcd
dolphin
evtest
ex-vi-compat
firefox
git
glmark2
grim
grub
htop
hyprcursor
hyprgraphics
hypridle
hyprland
hyprland-guiutils
hyprland-protocols
hyprland-qt-support
hyprlang
hyprlauncher
hyprlock
hyprpaper
hyprpicker
hyprpolkitagent
hyprsunset
hyprutils
iotop
kitty
libnotify
linux-asahi
linux-firmware
m1n1
mako
man-db
mesa
mesa-demos
mesa-utils
neovim
net-tools
netctl
networkmanager
noto-fonts
noto-fonts-cjk
noto-fonts-emoji
nwg-displays
nwg-dock-hyprland
openssh
otf-font-awesome
pacman-contrib
pavucontrol
pipewire
pipewire-jack
pipewire-pulse
playerctl
powertop
rsync
sddm
slurp
strace
sudo
uboot-asahi
unzip
uwsm
waybar
wget
which
wireplumber
wl-clipboard
xdg-desktop-portal-hyprland
xorg-xwayland
zsh

```

### Baseline enabled units (all 65)

These are enabled unit files, not necessarily running processes. Do not disable based on this list alone.

```text

UNIT FILE                               STATE   PRESET
bluetooth.service                       enabled disabled
first-boot.service                      enabled disabled
getty@.service                          enabled enabled
NetworkManager-dispatcher.service       enabled disabled
NetworkManager-wait-online.service      enabled disabled
NetworkManager.service                  enabled disabled
sddm.service                            enabled disabled
sshd.service                            enabled disabled
systemd-boot-clear-sysfail.service      enabled enabled
systemd-boot-update.service             enabled enabled
systemd-confext.service                 enabled enabled
systemd-coredumpd.service               enabled enabled
systemd-efivars-clear.service           enabled enabled
systemd-homed-activate.service          enabled enabled
systemd-homed.service                   enabled enabled
systemd-keyring-setup.service           enabled enabled
systemd-network-generator.service       enabled enabled
systemd-networkd-wait-online.service    enabled enabled
systemd-networkd.service                enabled enabled
systemd-pstore.service                  enabled enabled
systemd-resolved.service                enabled enabled
systemd-sysext.service                  enabled enabled
systemd-timesyncd.service               enabled enabled
systemd-tpm2-clear.service              enabled enabled
systemd-factory-reset.socket            enabled enabled
systemd-journalctl-metrics.socket       enabled enabled
systemd-journald-audit.socket           enabled enabled
systemd-journald-metrics.socket         enabled enabled
systemd-logind-metrics.socket           enabled enabled
systemd-mountfsd.socket                 enabled enabled
systemd-networkd-resolve-hook.socket    enabled disabled
systemd-networkd-varlink-metrics.socket enabled disabled
systemd-networkd-varlink.socket         enabled disabled
systemd-networkd.socket                 enabled disabled
systemd-nsresourced.socket              enabled enabled
systemd-pcrextend.socket                enabled enabled
systemd-ptybrokerd.socket               enabled enabled
systemd-report-basic.socket             enabled enabled
systemd-report-cgroup.socket            enabled enabled
systemd-report-diskhealth.socket        enabled enabled
systemd-report-diskspace.socket         enabled enabled
systemd-report-files.socket             enabled enabled
systemd-report-hwmon.socket             enabled enabled
systemd-report-netstat.socket           enabled enabled
systemd-report-power-source.socket      enabled enabled
systemd-report-sign-plain.socket        enabled enabled
systemd-report-sign-tpm2.socket         enabled enabled
systemd-report-sign-tsm.socket          enabled enabled
systemd-report.socket                   enabled enabled
systemd-resolved-monitor.socket         enabled disabled
systemd-resolved-varlink.socket         enabled disabled
systemd-storage-block.socket            enabled enabled
systemd-storage-fs.socket               enabled enabled
systemd-sysext.socket                   enabled enabled
systemd-sysupdate-notify-bootctl.socket enabled enabled
systemd-sysupdate-notify-pcrlock.socket enabled enabled
systemd-sysupdate-notify-sysext.socket  enabled enabled
systemd-sysupdate.socket                enabled enabled
systemd-userdbd.socket                  enabled enabled
machines.target                         enabled enabled
remote-cryptsetup.target                enabled enabled
remote-fs.target                        enabled enabled
remote-integritysetup.target            enabled enabled
remote-veritysetup.target               enabled enabled
man-db.timer                            enabled disabled

65 unit files listed.

```

## 11. Live verification checklist and next steps (1–7)

Run these read-only checks on the MacBook. They will establish the current system state, rather than guessing from the old baseline. Keep outputs local until reviewed for private SSIDs, usernames, serial numbers or other sensitive details.

### Step 1 — baseline and boot

```sh
uname -r
cat /proc/cmdline
findmnt -no SOURCE,FSTYPE,OPTIONS /
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS
systemctl --failed
systemctl --user --failed
pacman -Qqe
pacman -Qm
pacman -Qdt
```

Confirm notch parameter, root filesystem, boot chain and actual packages. Do not edit GRUB or partitions until current state is established. Check login shell with `getent passwd "$USER"`.

### Step 2 — hardware validation

```sh
hyprctl systeminfo
hyprctl monitors
hyprctl devices
brightnessctl --list
wpctl status
nmcli device status
bluetoothctl show
sensors
```

Test actual audio playback/mic, camera, Wi-Fi, Bluetooth, trackpad, battery and suspend/resume. Preserve Asahi audio safety stack. Hardware capabilities are not proven by config alone.

### Step 3 — package and service audit

```sh
systemctl list-unit-files --state=enabled
systemctl --user list-unit-files --state=enabled
systemctl is-active NetworkManager systemd-networkd systemd-resolved sshd
systemctl list-timers --all
pacman -Q | grep -Ei 'asahi|m1n1|uboot|mesa|speaker|alsa-ucm|tiny-dfr'
```

Refresh inventory after cleanup; check interface ownership before changing services; verify SSH exposure and cache timer preference. Preserve Asahi metapackages and keyrings. Omitted packages remain omitted unless a required dependency is missing.

### Step 4 — Hyprland display and input

```sh
hyprctl configerrors
hyprctl monitors
hyprctl devices
```

Confirm actual scale (archive says 2), full notch panel, external-monitor fallback, trackpad gestures, cursor size, layout and window rules. Decide on Gruvbox appearance, opacity/blur and battery cost. Configure Waybar notch reservation later with measured geometry.

### Step 5 — keyboard/media keys

```sh
hyprctl binds
brightnessctl --list
wpctl status
```

Verify physical brightness, keyboard light, volume, mic mute, media controls; decide F3 overview and F6 DND later; review lock-screen binding policy and toggle repeats. Use `wev` if installed to identify actual keysyms.

### Step 6 — terminal integration

Kitty/Zsh are already extensively configured in step 8. Fix the audit items rather than rebuild. Run:

```zsh
for file in ~/.zshenv "$ZDOTDIR/.zshrc" "$ZDOTDIR"/*.zsh; do
    zsh -n "$file" || print -u2 "Syntax error: $file"
done
kitty --debug-config
fc-match 'JetBrainsMono Nerd Font Mono'
whence -w fe fcd frg fman fpkg y z zi
alias lg
print -r -- "HISTFILE=$HISTFILE HISTSIZE=$HISTSIZE SAVEHIST=$SAVEHIST"
```

After editing `.zshenv`, use `exec env -u ZDOTDIR zsh` until bootstrap is corrected. Check history persistence across two terminals, Vi cursor changes, Fzf/Yazi widgets and completion. If Hyperfine is installed, benchmark before optimizing. Do not add packages solely to match the previous roadmap.

### Step 7 — launcher

```sh
hyprlauncher --help
hyprctl binds | grep -i -A 5 -B 5 hyprlauncher
```

Review installed Hyprlauncher version, config format and actual daemon/session behavior; configure appearance and search modes only after checking the version. Keep Spotlight and Super+R; remove lock-screen launch unless desired. Check default browser and file manager integration.

### After 1–7

Continue Mako notifications, notch-aware Waybar, Hyprland theming, wallpaper, lock/idle, GTK/Qt, laptop power, audio, development tools, gaming and dotfiles. Preserve the actual configuration and intentional omissions.

## 12. Privacy and backup note

This home archive contains browser and AI-app profiles, GPG directory entries, and history/state files even though the top-level cache and Cargo were excluded. Do not publish or commit the whole archive. Use an allowlist of the configuration files in section 9 for a dotfiles repository; review `.gitconfig` for identity and exclude credentials, cookies, private keys, history and application state. This report intentionally omits those contents.
