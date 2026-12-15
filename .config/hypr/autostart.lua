local autostart = {}

-- A config reload drops all rules and timers and doesn't fire hyprland.start again, and reloads happen
-- while booting (DRM hotplug), so the boot rules are set on every load until their time is up.
-- The instance signature is <commit>_<start time>_<random>.
local started = tonumber(os.getenv("HYPRLAND_INSTANCE_SIGNATURE"):match("_(%d+)_"))

local function while_booting(seconds, start, stop)
  local remaining = started + seconds - os.time()
  if remaining <= 0 then
    return
  end
  start()
  hl.timer(stop, { timeout = remaining * 1000, type = "oneshot" })
end

local function boot_rule(seconds, spec)
  local rule
  while_booting(seconds, function()
    rule = hl.window_rule(spec)
  end, function()
    rule:set_enabled(false)
  end)
end

-- Autostarted apps would otherwise pull focus to their workspaces while booting
boot_rule(15, { match = { class = ".*" }, no_initial_focus = true })
while_booting(15, function()
  hl.config({ misc = { focus_on_activate = false } })
end, function()
  hl.config({ misc = { focus_on_activate = true } })
end)

-- A window rule instead of the [workspace N] exec annotation, which only matches processes
-- Hyprland spawned itself and so misses apps started as uwsm services or handed off to a browser
function autostart.launch(workspace, class, command)
  boot_rule(60, { match = { class = class }, workspace = workspace .. " silent" })
  hl.on("hyprland.start", function()
    hl.exec_cmd(command)
  end)
end

function autostart.after_network(command)
  return "uwsm app -t service -p Wants=network-online.target -p After=network-online.target -- " .. command
end

return autostart
