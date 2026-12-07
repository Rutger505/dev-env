-- Stands in for Omarchy's per-monitor workspaces (default/hypr/monitor-workspaces.lua): Super + 3 is
-- workspace 3 wherever it lives. Same API, since Omarchy's binds and bar call o.workspaces
local paths = require("default.hypr.paths")

local M = {}

-- The bar reads each monitor's block of ten from this file; without it every monitor shows 1-10
os.remove(paths.state_home .. "/omarchy/monitors/workspaces")

-- Omarchy's keybindings menu replays a bind through its expression
local function action(fn, expression)
  o.bind_expressions[fn] = expression
  return fn
end

-- Omarchy's monitor-settings keys saved settings by the physical monitor rather than the connector
function M.identities()
  local identities = {}
  for _, monitor in ipairs(hl.get_monitors()) do
    local description = monitor.description or ""
    identities[monitor.name] = description ~= "" and description or monitor.name
  end
  return identities
end

function M.focus(workspace)
  return action(function()
    hl.dispatch(hl.dsp.focus({ workspace = tostring(workspace) }))
  end, "o.workspaces.focus(" .. workspace .. ")")
end

function M.move_window(workspace, follow)
  return action(function()
    hl.dispatch(hl.dsp.window.move({ workspace = tostring(workspace), follow = follow ~= false }))
  end, "o.workspaces.move_window(" .. workspace .. (follow == false and ", false" or "") .. ")")
end

-- Hyprland reports a move toward no monitor as an error on screen
local function on_monitor(direction, dispatcher, expression)
  return action(function()
    local target = hl.get_monitor(direction)
    if target then
      hl.dispatch(dispatcher({ monitor = target.name }))
    end
  end, expression .. "(" .. string.format("%q", direction) .. ")")
end

function M.move_to_monitor(direction)
  return on_monitor(direction, hl.dsp.workspace.move, "o.workspaces.move_to_monitor")
end

function M.move_window_to_monitor(direction)
  return on_monitor(direction, hl.dsp.window.move, "o.workspaces.move_window_to_monitor")
end

o.workspaces = M

return M
