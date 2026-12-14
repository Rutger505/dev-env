-- fcitx5 repeats a held key itself and forwards every repeat as release + press, so in the workstation VM a held
-- Super+Return opens a terminal per repeat. It has no per-window opt-out, so it's stopped while a VM window has focus.
local fcitx_stopped = false

hl.on("window.active", function(window)
  local vm_focused = window ~= nil and (window.title or ""):match("^QEMU %(workstation%-") ~= nil
  if vm_focused == fcitx_stopped then
    return
  end
  fcitx_stopped = vm_focused
  hl.exec_cmd("systemctl --user " .. (vm_focused and "stop" or "start") .. " omarchy-fcitx5.service")
end)
