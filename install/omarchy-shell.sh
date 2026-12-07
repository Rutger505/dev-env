#!/bin/bash
set -e

config="$HOME/.config/omarchy/shell.json"

updated=$(jq '
  .plugins = ((.plugins // []) | if any(.id == "rutger.emojis") then . else . + [{ id: "rutger.emojis" }] end)
  | .disabledPlugins = ((.disabledPlugins // []) | if index("omarchy.emojis") then . else . + ["omarchy.emojis"] end)
  | if [.bar.layout[][]? | .id?] | index("rutger.workstation-connect") or index("rutger.wsconnect") then .
    else .bar.layout.right |= ((map(.id?) | index("omarchy.bluetooth") // length) as $i | .[:$i] + [{ id: "rutger.workstation-connect" }] + .[$i:])
    end
' "$config")
# The desktop status widget pings the desktop, so only the laptop gets it
if [ "$(uname -n)" = rutger-laptop-omarchy ]; then
  updated=$(jq '
    if [.bar.layout[][]? | .id?] | index("rutger.desktop-status") then .
    else .bar.layout.right |= ((map(.id?) | index("omarchy.bluetooth") // length) as $i | .[:$i] + [{ id: "rutger.desktop-status" }] + .[$i:])
    end
  ' <<<"$updated")
fi
printf '%s\n' "$updated" >"$config"
