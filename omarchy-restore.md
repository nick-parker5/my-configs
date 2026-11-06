# Omarchy Settings Restore Guide

> **Snapshot taken:** 2026-11-06 · **Omarchy version:** 4.5.0-3 · **User:** `nick` · **Login shell:** zsh
>
> This file describes every setting I've changed from a stock Omarchy install. I can hand it to an
> AI agent (or follow it myself) to rebuild my desktop on a fresh install. Each section can be
> edited, removed, or skipped on its own.

---

## How to use this file (instructions for the agent)

1. **Start from a fresh Omarchy install** of a similar version. If it's much newer, check that the
   commands and file formats below still exist (`omarchy commands`, and read the matching default in
   `/usr/share/omarchy/config/`) before you copy anything over.
2. **Never edit anything in `/usr/share/omarchy/`.** Every change belongs in `~/.config/`, `~/.local/`,
   or the home directory.
3. **Back up before overwriting:** `cp <file> <file>.bak.$(date +%s)`.
4. **Work through the sections in order.** Packages come first because later sections depend on them.
   - **Replace whole file** means write the code block as the file's entire contents.
   - **Append** means add the block to the end of the existing default file.
   - **Commands** means run them as shown.
5. **Validate Hyprland** after any `~/.config/hypr/*.lua` change: run `hyprctl reload`, then
   `hyprctl configerrors`, which must print nothing.
6. **Leave placeholders alone:** never invent a value written as `<LIKE_THIS>`. Ask me for it instead.
7. Sections marked **(optional)** may be skipped if the hardware or app isn't present.

---

## 1. Hardware context

Some settings assume this hardware. Adjust if it has changed.

| Item | Value |
|---|---|
| CPU | AMD (`amd-ucode`) |
| Monitor DP-1 (left) | MSI G271CQP, 2560x1440 @ 165 Hz |
| Monitor DP-2 (right) | ASUS XG27UCS, 3840x2160 @ 160 Hz |
| Mouse/keyboard | Logitech (managed by Solaar) |
| Controllers | Xbox (xpadneo / xone drivers) |

---

## 2. Packages

Install these with `omarchy pkg add <pkgs...>` (official repos) or `omarchy pkg aur add <pkgs...>`
(AUR). Remove any lines you no longer want. Several packages, such as `linux`, `amd-ucode`,
`efibootmgr`, `omarchy` and `zsh`, come with a normal install already. They're listed so nothing
gets missed.

**Official repos:**
```
1password 1password-cli alacritty cava clang code direnv dmidecode dnsmasq dotnet-runtime-9.0
dysk firefox flatpak freerdp fwupd gammastep ghostty gimp github-cli glow gptfdisk joyutils
kdenlive lazydocker libappindicator libqalculate libvirt libvncserver linux-headers llvm lutris
minecraft-launcher neovim noto-fonts-extra ntfs-3g nwg-displays obs-studio ollama owe-lockfeed
piper protonmail-bridge protontricks python-pipx qt5-wayland remmina sbctl scdoc seahorse solaar
spotify steam swtpm tcpdump thunderbird ttf-cascadia-mono-nerd typora virt-manager wget
winetricks wofi xmlstarlet xournalpp xpad xpadneo-dkms yadm yq zen-browser-bin zsh
```

**AUR (not in official repos):**
```
amethyst-mod-manager brave-origin-nightly-bin curseforge hyprmon python-bsdiff4 python-libloot
sunsetr sway-audio-idle-inhibit-git systemd-cron-next-git usbimager virtio-win
wayland-pipewire-idle-inhibit xone-dkms xone-dongle-firmware
```

> Some packages above (`1password`, `spotify`, `zen-browser-bin`, `owe-lockfeed`, `minecraft-launcher`,
> `typora`) may be in the Omarchy repo or the AUR depending on version. If `pkg add` can't find one,
> try `pkg aur add`.

**Flatpak:**
```bash
flatpak install -y flathub com.discordapp.Discord dev.vencord.Vesktop
```

**Enabled user services** that aren't Omarchy defaults. Enable these after installing the packages:
```bash
systemctl --user enable --now sunsetr.service owed.service
# sunsetr-resume-reset.service and sunsetr-reset.timer are installed by sunsetr; enable them if present:
systemctl --user enable --now sunsetr-resume-reset.service sunsetr-reset.timer 2>/dev/null || true
```

---

## 3. Monitors

**File:** `~/.config/hypr/monitors.lua` · **Action:** Replace whole file

DP-1 is on the left and DP-2 on the right. Each scale was chosen so text looks the same size on both
panels. If the left monitor's width changes, `position = "2048x0"` must change too: it equals the left
monitor's logical width (2560 / 1.25 = 2048). GDK scale is 1 so XWayland apps stay sharp.

```lua
-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- List current monitors and supported resolutions with: hyprctl monitors all

local omarchy_gdk_scale = 1
local omarchy_monitor_scale = 1

hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = omarchy_monitor_scale })

-- Configure a specific monitor.
hl.monitor({ output = "DP-1", mode = "2560x1440@165", position = "0x0", scale = 1.25 })
hl.monitor({ output = "DP-2", mode = "3840x2160@160", position = "2048x0", scale = 1.88 })

-- Portrait/rotated secondary monitor (transform: 1 = 90°, 3 = 270°).
-- hl.monitor({ output = "DP-2", mode = "preferred", position = "auto", scale = 1, transform = 1 })
```

---

## 4. Workspaces: shared across monitors (not per-monitor)

**File:** `~/.config/hypr/hyprland.lua` · **Action:** Append to the end of the default file (leave
everything above it as shipped)

By default, Omarchy gives each monitor its own workspaces 1–10 (DP-2 secretly uses 11–20). **I turned
that off.** Workspaces 1–10 are shared across both monitors, and Super+N jumps to workspace N on
whichever monitor shows it. Workspace 1 opens on DP-1 and workspace 2 on DP-2 at login.

Omarchy has no setting for this. The block works by overriding the internal `o.workspaces` module from
`/usr/share/omarchy/default/hypr/monitor-workspaces.lua`. **After restoring on a newer Omarchy, check
that this module and its functions (`reconcile`, `workspace_id`, `focus`, `move_window`,
`move_to_monitor`) still exist.** If they've changed, rewrite the override to match.

After appending, also run `rm -f ~/.local/state/omarchy/monitor-workspaces` so the bar stops
grouping workspaces by monitor, then `omarchy restart shell`.

```lua
-- Pin the first workspaces to a monitor at login.
hl.workspace_rule({ workspace = "1", monitor = "DP-1", default = true })
hl.workspace_rule({ workspace = "2", monitor = "DP-2", default = true })

-- ── Shared (global) workspaces ────────────────────────────────────────────
-- Omarchy gives each monitor its own workspaces 1-10 (default/hypr/monitor-
-- workspaces.lua) and has no switch for it. This turns it off: workspaces
-- 1-10 are shared across monitors, and Super+N jumps to workspace N wherever
-- it is. Delete this block to go back to per-monitor workspaces.
local ws = o.workspaces
ws.reconcile = function() end                         -- stop renumbering into per-monitor blocks
ws.workspace_id = function(_, slot) return slot end
ws.focus = function(slot) return hl.dsp.focus({ workspace = tostring(slot) }) end
ws.move_window = function(slot, follow)
  return hl.dsp.window.move({ workspace = tostring(slot), follow = follow ~= false })
end
ws.move_to_monitor = function(dir) return hl.dsp.workspace.move({ monitor = dir }) end

for n = 1, 10 do
  local key = "code:" .. tostring(n + 9)
  o.rebind("SUPER + " .. key, "Switch to workspace " .. n, ws.focus(n))
  o.rebind("SUPER + SHIFT + " .. key, "Move window to workspace " .. n, ws.move_window(n))
  o.rebind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. n, ws.move_window(n, false))
end
for dir, name in pairs({ l = "LEFT", r = "RIGHT", u = "UP", d = "DOWN" }) do
  o.rebind("SUPER + SHIFT + ALT + " .. name, "Move workspace to " .. name:lower() .. " monitor", ws.move_to_monitor(dir))
end
```

---

## 5. Keybindings

**File:** `~/.config/hypr/bindings.lua` · **Action:** Append to the end of the default file

| Key | My action | Default it replaces |
|---|---|---|
| Super+Shift+P | Region screenshot copied straight to the clipboard | Google Photos web app |
| Super+Shift+N | Toggle the night light schedule (sunsetr, see §9) | Editor (Neovim) |

```lua
-- Reclaim SUPER+SHIFT+P from the default "Google Photos" binding for a
-- region screenshot copied straight to the clipboard.
o.rebind("SUPER + SHIFT + P", "Screenshot to clipboard", "omarchy-capture-screenshot region copy")

-- Toggle sunsetr's nightlight schedule on/off (pins to 6500K when off).
-- Reclaimed from the default "Editor" (LazyVim/nvim) binding.
o.rebind("SUPER + SHIFT + N", "Toggle nightlight", "omarchy-toggle-sunsetr")
```

The Super+1–0 workspace bindings are also changed; that's handled in §4.

---

## 6. Look and feel

**File:** `~/.config/hypr/looknfeel.lua` · **Action:** Append to the end of the default file

- Rounded window corners (8 px)
- Unfocused windows dimmed by 15%
- Inner gap between windows is 5 px (set through the Omaland plugin, see §8; Omaland rewrites only
  the text between its fence comments, so keep them)

```lua
hl.config({
  decoration = {
    -- Use round window corners.
    rounding = 8,

    -- Dim unfocused windows (0.0 = no dim, 1.0 = fully dimmed).
    dim_inactive = true,
    dim_strength = 0.15,
  },
})

-- >>> omaland managed block >>>
-- Written by Omaland. Safe to hand-edit: Omaland re-reads this block
-- every time it opens, and only ever rewrites what's between the fences.
hl.config({
  general = {
    gaps_in = 5,
  },
})
-- <<< omaland managed block <<<
```

---

## 7. Autostart

**File:** `~/.config/hypr/autostart.lua` · **Action:** Append

Solaar (Logitech device manager) starts hidden in the tray. **(optional)** Skip this if there's no
Logitech hardware.

```lua
o.launch_on_start("solaar -w hide")
```

`~/.config/hypr/input.lua` has no real changes; only commented-out examples differ. Leave it at the
default.

---

## 8. Omarchy shell: bar, idle, and plugins

### 8a. Third-party shell plugins

Install these before restoring `shell.json`, which refers to them by id.
**Commands:** `omarchy plugin add <url> --yes`

| Plugin id | What it does | Git repo |
|---|---|---|
| `tornikegomareli.spaces` | Workspace indicator in the bar (replaces `omarchy.workspaces`) | https://github.com/tornikegomareli/omarchy-spaces.git |
| `quickshell.spotify` | Spotify player and mini-player in the bar | https://github.com/stappmus/Omarchy-Spotify.git |
| `im0001gt.hw-tooltip` | Hardware stats tooltip in the bar | https://github.com/IM0001GT/omarchy-hw-tooltip.git |
| `b.okomart` | Background plugin | https://github.com/brianblakely/omarchy-plugins.git |
| `io.github.sirjul1337.lock-explorer` | Replacement lock screen ("split" design) | https://github.com/SirJul1337/omarchy-lock-explorer.git |
| `bobbynicholas.omaland` | GUI for Hyprland look settings (manages the §6 fenced block) | https://github.com/bobby-nicholas/omaland.git |
| `better.displays` | Display settings panel (installed, not currently enabled) | git@github.com:nightdevil00/better.displays.git |

The plugins go into `~/.config/omarchy/plugins/<id>/`.

### 8b. Shell configuration

**File:** `~/.config/omarchy/shell.json` · **Action:** Replace whole file

Changes from the default:
- **Idle:** lock after **15 min** (900 s) and screensaver after **30 min** (1800 s). The defaults are
  5 min and 2.5 min.
- **Clock format:** `ddd d MMM HH:mm`, for example "Fri 6 Nov 14:05".
- **Left side:** menu, the **Spaces** workspace widget, and the **active window title**.
- **Right side:** adds the Spotify widget and the hardware tooltip.
- **World clock** (`omarchy.elsewhen`) lists New York, London, Dubai, Tokyo and Los Angeles.
- The built-in **`omarchy.lock`** plugin is **disabled** in favor of lock-explorer.
- The bar is at the top and opaque. The default dock section was removed.

The Spotify widget's `sessionState` and `searchHistory` fields were left out. They're runtime UI
state that the plugin recreates.

```json
{
  "version": 1,
  "bar": {
    "position": "top",
    "transparent": false,
    "layout": {
      "left": [
        { "id": "omarchy.menu" },
        {
          "id": "tornikegomareli.spaces",
          "activeStyle": "solid",
          "labelStyle": "number",
          "density": "roomy",
          "animationSpeed": "fast"
        },
        { "id": "omarchy.active-window" }
      ],
      "centerBegin": [
        { "id": "omarchy.indicators" }
      ],
      "center": [
        {
          "id": "omarchy.clock",
          "format": "ddd d MMM HH:mm",
          "formatAlt": "d MMMM 'W'ww yyyy",
          "verticalFormat": "HH\n—\nmm"
        }
      ],
      "centerEnd": [
        {
          "id": "omarchy.elsewhen",
          "cities": [
            { "name": "New York", "zone": "America/New_York" },
            { "name": "London", "zone": "Europe/London" },
            { "name": "Dubai", "zone": "Asia/Dubai" },
            { "name": "Tokyo", "zone": "Asia/Tokyo" },
            { "name": "Los Angeles", "zone": "America/Los_Angeles" }
          ]
        },
        { "id": "omarchy.weather" },
        { "id": "omarchy.system-update" }
      ],
      "right": [
        { "id": "omarchy.tray" },
        { "id": "omarchy.keyboard-layout" },
        {
          "id": "quickshell.spotify",
          "deviceName": "Omarchy Spotify",
          "idleShutdownMinutes": 15,
          "showMiniPlayer": "On",
          "shortcutPlayer": "Omarchy Music app",
          "showTrackTitle": "Off",
          "showArtistName": "Off",
          "scrollBarText": "Off",
          "scrollSpeed": "1",
          "audioQuality": "320 kbps"
        },
        { "id": "omarchy.agents" },
        { "id": "omarchy.bluetooth" },
        { "id": "omarchy.network" },
        { "id": "im0001gt.hw-tooltip" },
        { "id": "omarchy.audio" },
        { "id": "omarchy.monitor" },
        { "id": "omarchy.power" }
      ]
    }
  },
  "idle": {
    "lock": 900,
    "screensaver": 1800
  },
  "plugins": [
    { "id": "b.okomart" },
    { "id": "io.github.sirjul1337.lock-explorer", "design": "split" },
    { "id": "bobbynicholas.omaland" }
  ],
  "disabledPlugins": ["omarchy.lock"],
  "cloneSourceRestores": ["io.github.sirjul1337.lock-explorer"]
}
```

### 8c. Small shell settings files

**File:** `~/.config/omarchy/shell.toml` · **Action:** Replace whole file. Shell UI base font size:
```toml
[font]
base-size = 12
```

**File:** `~/.config/omarchy/lock-explorer.json` · **Action:** Replace whole file
```json
{
  "design": "split"
}
```

**File:** `~/.config/omarchy/displays.json` · **Action:** Replace whole file. Remembers the foot
font size:
```json
{
  "monitors": {},
  "terminals": {
    "foot": 11
  }
}
```

**File:** `~/.config/omarchy/defaults/agent` · **Action:** Replace whole file. Sets Claude as the
default AI agent in Omarchy:
```
claude
```

---

## 9. Night light (sunsetr instead of hyprsunset)

Night light is handled by **sunsetr** (AUR), which uses the real sunset and sunrise times for my
location and fades gradually. Requires the `sunsetr` package and `sunsetr.service` from §2.

**File:** `~/.config/sunsetr/sunsetr.toml` · **Action:** Replace whole file. Edit `night_temp`
(warmth) or the coordinates if needed (`sunsetr geo` re-detects the location).

```toml
backend = "auto"         # Backend to use: "auto", "hyprland", "hyprsunset" or "wayland"
transition_mode = "geo"  # Select: "geo", "finish_by", "start_at", "center", "static"
smoothing = true         # Enable smooth transitions during startup and exit
startup_duration = 0.5   # Duration of smooth startup in seconds (0.1-60 | 0 = instant)
shutdown_duration = 0.5  # Duration of smooth shutdown in seconds (0.1-60 | 0 = instant)
adaptive_interval = 1    # Adaptive interval base for smooth transitions (1-1000)ms
night_temp = 3300        # Color temperature during night (1000-20000) Kelvin
day_temp = 6500          # Color temperature during day (1000-20000) Kelvin
night_gamma = 90         # Gamma percentage for night (10-200%)
day_gamma = 100          # Gamma percentage for day (10-200%)
update_interval = "auto" # Update frequency during transitions: "auto" or integer (10-300) sec
static_temp = 6500       # Color temperature for static mode (1000-20000) Kelvin
static_gamma = 100       # Gamma percentage for static mode (10-200%)
sunset = "19:00:00"      # Time for manual sunset calculations (HH:MM:SS)
sunrise = "06:00:00"     # Time for manual sunrise calculations (HH:MM:SS)
transition_duration = 45 # Transition duration in minutes (5-120)
latitude = 40.714269     # Geographic latitude (auto-detected on first run)
longitude = -74.005974   # Geographic longitude (use 'sunsetr geo' to change)
```

**File:** `~/.local/bin/omarchy-toggle-sunsetr` · **Action:** Replace whole file, then
`chmod +x ~/.local/bin/omarchy-toggle-sunsetr`. Super+Shift+N (§5) runs it.

```bash
#!/bin/bash
# Toggle sunsetr's automatic nightlight schedule on/off.
# "off" pins the display to the static "day" preset (6500K/100%, no warmth).
# "on" returns to the default schedule (geo-based sunset/sunrise with gradual fade).

set -euo pipefail

if [[ ${1:-} == "--status" ]]; then
  sunsetr preset active
  exit 0
fi

active=$(sunsetr preset active 2>/dev/null)

if [[ $active == "day" ]]; then
  sunsetr preset default
  notify-send -a "Nightlight" "Nightlight schedule resumed" "Back to automatic sunset/sunrise warmth."
else
  sunsetr preset day
  notify-send -a "Nightlight" "Nightlight turned off" "Screen held at 6500K until you toggle it back on."
fi
```

---

## 10. Themes, font, and background

### 10a. Installed community themes

**Command:** `omarchy theme install <url>` for each one. Delete rows for themes I no longer want.

| Theme | Git repo |
|---|---|
| **1800** (active) | https://github.com/simoz/omarchy-1800-theme |
| aetheria | https://github.com/JJDizz1L/aetheria |
| aura | https://github.com/bjarneo/omarchy-aura-theme |
| aureth | https://github.com/atif-1402/omarchy-aureth-theme.git |
| biscuit-de-mar-dark | https://github.com/OldJobobo/omarchy-biscuit-de-mar-dark-theme |
| ghost-pastel | https://github.com/row-huh/omarchy-ghost-pastel-theme |
| gruvu | https://github.com/ankur311sudo/gruvu.git |
| monokai | https://github.com/bjarneo/omarchy-monokai-theme |
| moodpeak | https://github.com/HANCORE-linux/omarchy-moodpeak-theme |
| nagai-poolside | https://github.com/mwaltzer/omarchy-nagai-poolside-theme |
| ryu | https://github.com/HANCORE-linux/omarchy-ryu-theme.git |
| sunset | https://github.com/rondilley/omarchy-sunset-theme |
| sunset-drive | https://github.com/tahayvr/omarchy-sunset-drive-theme |
| vesper | https://github.com/thmoee/omarchy-vesper-theme |
| vhs80 | https://github.com/tahayvr/omarchy-vhs80-theme |
| waffle-cat | https://github.com/OldJobobo/omarchy-waffle-cat-theme |

(`~/.config/omarchy/themes/aether` is an empty folder left over from the Aether theme app; skip it.)

### 10b. Apply theme, font, and background

```bash
omarchy theme set 1800
omarchy font set "JetBrainsMono Nerd Font"
omarchy theme bg set ~/.config/omarchy/themes/1800/backgrounds/10-steam-station.webp
```

### 10c. Lock screen videos (optional)

`~/.config/omarchy/lock-videos/` holds `gruvbox-river.mp4`, `omarchy-eye.mp4` and `omarchy-storm.mp4`,
used by the lock-explorer plugin. They can't be rebuilt from text. **Copy them from a backup** if I
want them back.

---

## 11. Hooks

**File:** `~/.config/omarchy/hooks/theme-set.d/10-owe-sync` · **Action:** Replace whole file, then
`chmod +x`. When the theme changes, it tells the OWE wallpaper engine daemon (`owed.service`) to
refresh. Requires `socat` and `owe-lockfeed`.

```bash
#!/bin/bash
# owe theme-set hook. Install with: omarchy hook install theme-set hooks/theme-set.d/10-owe-sync
# $1 holds the theme slug. The hook only pings the daemon. It does no heavy work.
set -u

THEME_NAME="${1:-}"
SOCK="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/owe/owed.sock"

if [[ -S $SOCK ]]; then
  printf '{"cmd":"refresh"}\n' | socat - "UNIX-CONNECT:$SOCK" >/dev/null 2>&1 || true
fi
```

The other files in `~/.config/omarchy/hooks/` are Omarchy's own `.sample` files and its
`setup-agent.hook`. Nothing needs restoring there.

---

## 12. Terminals

Foot and Ghostty: the only change is a **font size of 11** (the default is 9). Edit the default file
in place:

- **`~/.config/foot/foot.ini`:** in `[main]`, set `font=JetBrainsMono Nerd Font:size=11`
- **`~/.config/ghostty/config`:** set `font-size = 11`

Kitty: an older full config that differs slightly from the current default. **File:**
`~/.config/kitty/kitty.conf` · **Action:** Replace whole file (optional; the new default is also fine)

```conf
include ~/.local/state/omarchy/current/theme/kitty.conf

# Font
font_family JetBrainsMono Nerd Font
bold_italic_font auto
font_size 9.0

# Window
window_padding_width 14
hide_window_decorations yes
confirm_os_window_close 0

# Keybindings
map ctrl+insert copy_to_clipboard
map shift+insert paste_from_clipboard
# Send Shift+Enter as CSI-u so TUIs can distinguish it from Enter.
map shift+enter send_text all \e[13;2u
# Kitty legacy encoding sends Alt+Shift+Enter the same as Alt+Enter; send CSI-u so tmux can match M-S-Enter.
map alt+shift+enter send_text all \e[13;4u

# Aesthetics
cursor_shape block
cursor_blink_interval 0
shell_integration no-cursor
enable_audio_bell no

# Minimal Tab bar styling
tab_bar_edge                bottom
tab_bar_style               powerline
tab_powerline_style         slanted
tab_title_template          {title}{' :{}:'.format(num_windows) if num_windows > 1 else ''}
```

tmux, fcitx5 and herdr configs only differ from the defaults by older comment text. **Leave them at
the default.**

---

## 13. Shell (zsh + Oh My Zsh + Powerlevel10k)

The login shell is **zsh**, not Omarchy's default bash.

```bash
chsh -s /usr/bin/zsh
# Oh My Zsh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
# Powerlevel10k theme + plugins
git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
```

Also needed: `eza`, `zoxide` and `direnv` (eza and zoxide come with Omarchy).

**File:** `~/.zshrc` · **Action:** Replace whole file. The prompt look lives in `~/.p10k.zsh`.
**Restore that from a backup**, or run `p10k configure` to make a new one.

```zsh
# Powerlevel10k instant prompt (keep near the top).
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Aliases
alias ls='eza -l --header --icons'
alias ltr='eza -l --header --icons --sort newest'
alias vim='nvim'
alias v='nvim'
alias keepawake='systemd-inhibit --what=idle:sleep --why="Prevent idle while terminal is open" sleep infinity'
alias reload-waybar='pkill waybar; setsid waybar >/dev/null 2>&1 &'   # legacy; Omarchy now uses its own shell bar
alias pipes='~/Documents/scripts/pipes.sh/pipes.sh'
alias ycm_update='yadm commit -m "Update: $(date "+%Y-%m-%d %H:%M:%S")"'

# Tools
eval "$(zoxide init zsh)"
eval "$(direnv hook zsh)"

# Spotify API (spotipy) credentials
export SPOTIPY_CLIENT_ID=4e294db0be7443579ed57e1e87826c79
export SPOTIPY_CLIENT_SECRET=<SPOTIPY_CLIENT_SECRET>   # secret left out on purpose; get it from the password manager
export SPOTIPY_REDIRECT_URI=http://127.0.0.1:8000/callback

export PATH="$PATH:/home/nick/.local/bin"
```

> `pipes` needs `~/Documents/scripts/pipes.sh/` (clone https://github.com/pipeseroni/pipes.sh there).
> Dotfiles are also tracked with **yadm**. If the yadm repo is available, `yadm clone <repo>` may
> restore much of this section and others in one step.

---

## 14. Git

**File:** `~/.config/git/config` · **Action:** Append to the default file

```ini
[user]
	email = nicholas.parker5@pm.me
	name = nick
```

(Everything else in that file, such as the aliases, rebase-on-pull and histogram diffs, is Omarchy's
default.)

---

## 15. OpenCode with local Ollama (optional)

Lets OpenCode use a local Ollama model. Requires `ollama` running, plus the model:
`ollama pull gpt-oss:20b`, then a variant with a 16k context named `gpt-oss:20b-16k` (create it with a
Modelfile containing `FROM gpt-oss:20b` and `PARAMETER num_ctx 16384`, then run
`ollama create gpt-oss:20b-16k -f Modelfile`).

**File:** `~/.config/opencode/opencode.json` · **Action:** Replace the `"update": "disable"` line
from the default with the `provider` block, keeping the rest of the default file:

```json
  "provider": {
    "ollama": {
      "npm": "@ai-sdk/openai-compatible",
      "options": {
        "baseURL": "http://127.0.0.1:11434/v1",
        "apiKey": "ollama"
      },
      "models": {
        "gpt-oss:20b-16k": {
          "tools": true
        }
      }
    }
  }
```

---

## 16. Not included (back these up separately)

| What | Why it's not here |
|---|---|
| `~/.p10k.zsh` | Long generated file; restore from backup or rerun `p10k configure` |
| Spotify client secret, other secrets | Never stored in this file on purpose |
| Browser profiles (Chromium, Brave, Zen, Firefox) | Machine state, not settings; use browser sync |
| Lock screen videos (§10c) | Binary files |
| Steam/Lutris/CurseForge game libraries | Too large; re-download |
| libvirt VMs | Back up `/var/lib/libvirt/images` and `virsh dumpxml` separately |
| 1Password, Proton Mail Bridge, Thunderbird | Sign in again after install |

---

## 17. Final verification checklist

Run these after restoring and check each one:

- [ ] `hyprctl configerrors` prints nothing
- [ ] `hyprctl monitors` shows DP-1 at 2560x1440@165 scale 1.25 and DP-2 at 3840x2160@160 scale 1.88
- [ ] Super+3 on either monitor goes to the same workspace 3 (shared workspaces, §4)
- [ ] Super+Shift+P takes a region screenshot to the clipboard; Super+Shift+N toggles the night light
- [ ] The bar shows the Spaces widget, active window, Spotify, hardware tooltip and the world clock
- [ ] `omarchy theme current` prints `1800`
- [ ] The screen locks after 15 minutes idle, using the lock-explorer split design
- [ ] `systemctl --user is-active sunsetr owed` prints `active` twice
- [ ] A new terminal opens zsh with the Powerlevel10k prompt
