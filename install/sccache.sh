#!/bin/bash
set -e

export CARGO_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/cargo"

# Cargo config instead of RUSTC_WRAPPER: the env var would break cargo before sccache is installed
config="$CARGO_HOME/config.toml"
mkdir -p "$CARGO_HOME"
touch "$config"
if ! grep -q "^rustc-wrapper" "$config"; then
  if grep -q "^\[build\]" "$config"; then
    sed -i "/^\[build\]/a rustc-wrapper = \"sccache\"" "$config"
  else
    printf "\n[build]\nrustc-wrapper = \"sccache\"\n" >> "$config"
  fi
fi
