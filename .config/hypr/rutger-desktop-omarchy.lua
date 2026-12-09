local autostart = require("hypr.autostart")

for workspace, monitor in ipairs({ "DP-1", "DP-2", "HDMI-A-1" }) do
  hl.workspace_rule({ workspace = tostring(workspace), monitor = monitor, default = true })
end

hl.on("hyprland.start", function()
  -- Engine for workstation-connect. In its app unit: the RemoteDesktop portal (trackpad) needs its app ID
  hl.exec_cmd("systemctl --user start app-org.kde.kdeconnect.daemon@workstation-connect.service")

  autostart.launch(2, "^zen$", autostart.after_network("zen-browser"))

  autostart.launch(3, "^com\\.discord\\.libdiscord$", autostart.after_network("discord-phoenix"))
end)

o.exec_on_start("omarchy toggle idle stay-awake")

hl.unbind("XF86PowerOff")
o.bind("XF86PowerOff", "Shutdown", "omarchy-system-shutdown", { locked = true })
