-- Shared constants imported explicitly by modules that need them.
-- Lua `local` variables do not cross file boundaries, and Hyprland wraps
-- require() in isolated scopes, so returning a table is cleaner than globals.

return {
    mod         = "SUPER",       -- Sets "Windows" / Command key as main modifier
    terminal    = "kitty",
    fileManager = "kitty -e yazi",
    menu        = "hyprlauncher",
}
