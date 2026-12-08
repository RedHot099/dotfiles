-- Our bindings on top of Omarchy's. add() takes a key Omarchy leaves free;
-- replace() names the Omarchy default it replaces. Ours wins either way, and
-- binding-registry.lua reports a key whose Omarchy default no longer matches.
-- Leave every other key to Omarchy.
local bindings = require("hypr.binding-registry")
local add, replace = bindings.add, bindings.replace

local home = os.getenv("HOME")
local workspaces = require("hypr.workspaces")

local function open_session_app(workspace, command)
  return function()
    hl.dispatch(hl.dsp.focus({ workspace = workspace }))
    hl.exec_cmd(command)
  end
end

local chrome = open_session_app("1", home .. "/.local/bin/start-session-chrome")
local youtube = open_session_app(workspaces.youtube, home .. "/.local/bin/start-session-youtube")
local whatsapp = open_session_app("4", "omarchy-launch-or-focus-webapp WhatsApp \"https://web.whatsapp.com/\"")
local messenger = open_session_app("4", home .. "/.local/bin/start-session-messenger")
local snooze = "omarchy-shell notifications snoozeGoogleCalendar"

-- Applications.
add("SUPER + B", "Browser", chrome)
replace("SUPER + SHIFT + RETURN", "Browser", "Browser", chrome)
replace("SUPER + SHIFT + B", "Browser", "Chromium", open_session_app("6", home .. "/.local/bin/start-session-chromium"))
add("SUPER + ALT + B", "Browser (private)", "omarchy-launch-browser --private")
add("SUPER + N", "T3 Code", open_session_app("2", home .. "/.local/bin/start-session-t3"))
replace("SUPER + SHIFT + N", "Editor", "VS Code", open_session_app(workspaces.code, home .. "/.local/bin/start-session-code"))
add("SUPER + ALT + N", "Neovim", "omarchy-launch-tui nvim")
replace("SUPER + SHIFT + O", "Obsidian", "Obsidian", "omarchy-launch-or-focus ^obsidian$ \"uwsm-app -- obsidian -disable-gpu --enable-wayland-ime\"")
replace("SUPER + A", "Select all", "Claude", "omarchy-launch-or-focus com.anthropic.Claude \"uwsm-app -- claude-desktop\"")
replace("SUPER + SHIFT + A", "ChatGPT", "ChatGPT", "omarchy-launch-or-focus ^chatgpt$ \"uwsm-app -- chatgpt\"")
add("SUPER + ALT + A", "Agent", "omarchy agent --pick")
replace("SUPER + SHIFT + G", "Signal", "Messenger", messenger)
add("SUPER + CTRL + G", "Messenger", messenger)
replace("SUPER + SHIFT + ALT + G", "WhatsApp", "WhatsApp", whatsapp)
replace("SUPER + SHIFT + CTRL + G", "Google Messages", "WhatsApp", whatsapp)

-- Web apps.
replace("SUPER + SHIFT + C", "Calendar", "Calendar", "omarchy-launch-webapp \"https://calendar.google.com\"")
add("SUPER + E", "Email", "omarchy-launch-webapp \"https://mail.google.com\"")
add("SUPER + Y", "YouTube", youtube)
replace("SUPER + SHIFT + Y", "YouTube", "YouTube", youtube)
add("SUPER + ALT + T", "Twitch Following Live", "omarchy-launch-webapp \"https://pl.twitch.tv/directory/following/live\"")

-- Desktop.
replace("SUPER + SHIFT + S", "Google Maps", "Screenshot", "omarchy capture screenshot")
replace("SUPER + M", "Minimize window to the dock", "Mute microphone", "omarchy-audio-input-mute")
replace("SUPER + SHIFT + CTRL + A", "Agent", "Switch audio output", "omarchy-audio-output-switch")
replace("SUPER + O", "Pop window out (float & pin)", "Pop window out", "omarchy-hyprland-window-pop 2200 1100")
add("SUPER + PERIOD", "Snooze Google Calendar notification", snooze)
add("SUPER + mouse:274", "Snooze Google Calendar notification", snooze)

-- Omarchy's agents panel lives in a bar widget this bar replaces with kuba.agents.
-- The ThinkPad keyboard drops X while left Super and left Ctrl are held, so
-- SUPER + SHIFT + X opens the panel too.
replace("SUPER + CTRL + X", "Agents", "Agents", { panel = "kuba.agents" })
replace("SUPER + SHIFT + X", "X", "Agents", { panel = "kuba.agents" })

-- SUPER + CTRL + 1..9 open the Nth bar panel. Omarchy counts panels in the
-- right section, but the vertical layout of the bar-orientation plugin keeps
-- them in the left (top) section, so count in whichever section holds them.
local panel_section = [[$(jq -r 'if ((.bar.position // "top") | IN("left","right")) then "left" else "right" end' "$HOME/.config/omarchy/shell.json")]]
for panel = 1, 9 do
  replace(
    "SUPER + CTRL + code:" .. tostring(panel + 9),
    "Bar panel " .. panel,
    "Bar panel " .. panel,
    "omarchy-shell -q shell togglePanelAt " .. panel_section .. " " .. tostring(panel)
  )
end

-- On a vertical bar the bottom section is `right`. Dragging the workspace
-- numbers into the center empties it, and an empty section has no drop
-- target, so they cannot be dragged back.
add(
  "SUPER + ALT + W",
  "Workspace numbers to the bottom",
  [[pos=$(jq -r '.bar.position // "top"' "$HOME/.config/omarchy/shell.json"); case "$pos" in left|right) omarchy bar move omarchy.workspaces --section right ;; esac]]
)

bindings.report()
