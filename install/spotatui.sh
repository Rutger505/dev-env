#!/bin/bash
set -e

# spotatui-bin links libssl.so.3 but only depends on openssl (4)
yay -S --needed --noconfirm spotatui-bin openssl-3

# Remove the cargo-built fork from before upstream v0.49.0, it shadows spotatui-bin in PATH
# environment.d only applies after the reboot
export CARGO_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/cargo"
export RUSTUP_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/rustup"
if [ -x "$CARGO_HOME/bin/spotatui" ]; then
  cargo uninstall spotatui
fi
rm -rf "${XDG_CACHE_HOME:-$HOME/.cache}/spotatui-build"

# spotatui rewrites config.yml with an atomic rename, which would replace a stowed symlink
config="${XDG_CONFIG_HOME:-$HOME/.config}/spotatui/config.yml"
mkdir -p "$(dirname "$config")"
touch "$config"
device_name="$(uname -n)" yq -i '
  .behavior.disable_auto_update = true |
  .behavior.enable_global_song_count = false |
  .behavior.pin_community_playlist = false |
  .behavior.enable_announcements = false |
  .behavior.startup_route = "stats" |
  .behavior.playbar_cover_art_size_percent = 200 |
  .behavior.now_playing_panel_on_startup = true |
  .behavior.enable_streaming = true |
  .behavior.streaming_device_name = "Spotatui (" + strenv(device_name) + ")"
' "$config"
