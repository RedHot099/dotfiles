dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")
-- Note what Omarchy's defaults bind, so bindings.lua can tell when an update
-- changes a key it uses.
require("hypr.binding-registry").record(function()
  require("default.hypr.omarchy")
end)
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
require("default.hypr.toggles")

local workspaces = require("hypr.workspaces")

o.window("^google-chrome$", { workspace = "1 silent" })
o.window("^com\\.t3tools\\.T3Code$", { workspace = "2 silent" })
o.window("^(Code|code|com\\.microsoft\\.VSCode)$", { workspace = workspaces.code .. " silent" })
o.window("^org\\.omarchy\\.nvim$", { workspace = workspaces.code })
o.window("^chrome-(www\\.)?youtube\\.com__.*$", { workspace = workspaces.youtube .. " silent" })
o.window("^chrome-www\\.facebook\\.com__messages.*$", { workspace = "4 silent" })
o.window("^chrome-web\\.whatsapp\\.com__.*$", { workspace = "4 silent" })
o.window("^(vesktop|Vesktop)$", { workspace = "4 silent" })
o.window("^steam$", { workspace = "5 silent" })
o.window("^chromium$", { workspace = "6 silent" })
-- Big Picture opens as an oversized float (e.g. 2560x1600 on a 1080p panel).
o.window({ class = "^steam$", title = "^Steam Big Picture Mode$" }, { fullscreen = true })
-- Same share of the screen as 2200x1100 on the 3440x1440 ultrawide.
o.window("^org.omarchy.btop$", { size = { "(monitor_w*0.64)", "(monitor_h*0.76)" }, center = true })

-- GPU variables come from Omarchy's default/hypr/nvidia.lua, which detects the card.
hl.env("HYPRCURSOR_THEME", "Maverick Pointy Dark")
hl.env("XCURSOR_THEME", "Maverick Pointy Dark")
