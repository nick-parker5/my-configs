-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })
--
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
