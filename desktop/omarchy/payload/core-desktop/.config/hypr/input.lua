-- Only what differs from Omarchy's default/hypr/input.lua.
hl.config({
  input = {
    kb_layout = "pl",
    kb_options = "ctrl:nocaps",
    repeat_delay = 600,
    accel_profile = "flat",
    touchpad = {
      natural_scroll = true,
    },
  },
})

o.window("com.mitchellh.ghostty", { scroll_touchpad = 1.2 })
