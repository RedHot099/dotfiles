-- Our bindings go on top of Omarchy's. hyprland.lua loads Omarchy's defaults
-- through record(), which notes the description of every key they bind.
-- bindings.lua then takes each key with add() for a key Omarchy leaves free
-- or replace() naming the default it replaces. Ours always wins; when an
-- Omarchy update makes a key differ from what bindings.lua expects, the key
-- is listed in the conflicts file, a notification says so, and the
-- bootstrap's Desktop audit warns about it.

local M = {}

local CONFLICTS = (os.getenv("HOME") or "") .. "/.local/state/arch-hypr-bootstrap/hyprland-binding-conflicts"

local defaults = {}
local conflicts = {}

-- "SUPER + SHIFT + x" and "SHIFT + SUPER + X" name the same key.
local function normalize(keys)
  local parts = {}
  for part in tostring(keys):gmatch("[^+]+") do
    parts[#parts + 1] = part:match("^%s*(.-)%s*$"):upper()
  end
  local key = table.remove(parts)
  table.sort(parts)
  parts[#parts + 1] = key
  return table.concat(parts, " + ")
end

function M.record(load)
  local bind, unbind = hl.bind, hl.unbind
  hl.bind = function(keys, dispatcher, options)
    defaults[normalize(keys)] = type(options) == "table" and options.description or "(no description)"
    return bind(keys, dispatcher, options)
  end
  hl.unbind = function(keys, ...)
    defaults[normalize(keys)] = nil
    return unbind(keys, ...)
  end
  local ok, err = pcall(load)
  hl.bind, hl.unbind = bind, unbind
  if not ok then
    error(err, 0)
  end
end

local function take(keys, expected, description, dispatcher, options)
  local actual = defaults[normalize(keys)]
  if actual ~= expected then
    if expected == nil then
      conflicts[#conflicts + 1] = string.format("%s: Omarchy now binds it to %q; ours (%s) wins", keys, actual, description)
    elseif actual == nil then
      conflicts[#conflicts + 1] = string.format("%s: Omarchy no longer binds %q here; make ours (%s) an add", keys, expected, description)
    else
      conflicts[#conflicts + 1] = string.format("%s: Omarchy changed it from %q to %q; ours (%s) wins", keys, expected, actual, description)
    end
  end
  hl.unbind(keys)
  o.bind(keys, description, dispatcher, options)
end

-- A key Omarchy leaves free.
function M.add(keys, description, dispatcher, options)
  take(keys, nil, description, dispatcher, options)
end

-- A key whose Omarchy default, named by its description, we replace.
function M.replace(keys, replaces, description, dispatcher, options)
  take(keys, replaces, description, dispatcher, options)
end

local function read(path)
  local file = io.open(path, "r")
  if not file then
    return nil
  end
  local text = file:read("*a")
  file:close()
  return text
end

-- Save the conflicts, and announce them when they change. Hyprland reloads
-- often, so an unchanged list stays quiet.
function M.report()
  local text = #conflicts > 0 and table.concat(conflicts, "\n") .. "\n" or ""
  if read(CONFLICTS) == text then
    return
  end
  local file = io.open(CONFLICTS, "w")
  if not file then
    return
  end
  file:write(text)
  file:close()
  if #conflicts > 0 then
    hl.exec_cmd(string.format(
      "notify-send -u normal 'Hyprland bindings' '%d of our bindings differ from what Omarchy binds now. See %s'",
      #conflicts,
      CONFLICTS
    ))
  end
end

return M
