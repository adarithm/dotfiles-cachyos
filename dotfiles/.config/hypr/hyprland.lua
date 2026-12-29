-- Hyprland modular configuration entry point
-- Each require() runs in an isolated scope provided by Hyprland 0.57.x,
-- so a syntax/runtime error in one module won't abort the others.
-- Shared constants live in modules/vars.lua and are imported where needed.

require("modules.env")
require("modules.monitors")
require("modules.autostart")
require("modules.appearance")
require("modules.animations")
require("modules.layouts")
require("modules.input")
require("modules.keybinds")
require("modules.rules")
