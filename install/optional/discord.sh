#!/bin/bash
set -e

# Replaced by discord-phoenix
if pacman -Q discord &>/dev/null; then
  sudo pacman -Rns --noconfirm discord
fi
