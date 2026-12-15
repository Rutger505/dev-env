#!/bin/bash
set -e

[[ -d "$HOME/.local/share/omarchy" ]] || exit 0

yay -S --needed --noconfirm alsa-lib pkgconf

# environment.d only applies after the reboot, and fastui-update installs into the same CARGO_HOME later
export CARGO_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/cargo"
export RUSTUP_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/rustup"

if ! rustup default >/dev/null 2>&1; then
  rustup default stable
fi
# Later updates go through fastui-update.service
if [ ! -x "$CARGO_HOME/bin/fastui" ]; then
  cargo install --locked --git https://github.com/Rutger505/fastui
fi
"$CARGO_HOME/bin/fastui" setup --now
