------------------
---- MONITORS ----
------------------

-- Fallback rule for hot-plugged external displays.
-- Placed FIRST because Hyprland applies matching hl.monitor() rules in order (last match wins).
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- See https://wiki.hypr.land/configuring/core/monitors/
-- Internal MacBook Pro panel (appledrm.show_notch=1 exposes full 3024x1964).
-- At scale 2, logical size is 1512x982 and the 74px notch is 37 logical px.
-- Reserve notch height in Waybar (Step 10, 37-38px) rather than here to avoid stacking.
-- DRM reports vrrCapable=no and hdr=no, so VRR/HDR flags are intentionally omitted.
hl.monitor({
    output   = "eDP-1",
    mode     = "3024x1964@120",
    position = "0x0",
    scale    = 2,
})
