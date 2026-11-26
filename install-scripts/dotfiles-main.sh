#!/bin/bash
# ==================================================
#  KoolDots (2026)
#  Project URL: https://github.com/LinuxBeginnings
#  License: GNU GPLv3
#  SPDX-License-Identifier: GPL-3.0-or-later
# ==================================================
# 💫 https://github.com/LinuxBeginnings 💫 #
# Hyprland-Dots to download from main

## WARNING: DO NOT EDIT BEYOND THIS LINE IF YOU DON'T KNOW WHAT YOU ARE DOING! ##
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Change the working directory to the parent directory of the script
PARENT_DIR="$SCRIPT_DIR/.."
cd "$PARENT_DIR" || {
  echo "${ERROR} Failed to change directory to $PARENT_DIR"
  exit 1
}

# Source the global functions script
if ! source "$(dirname "$(readlink -f "$0")")/Global_functions.sh"; then
  echo "Failed to source Global_functions.sh"
  exit 1
fi

# Block the Wallpaper-Bank download (not Stargate / Star Trek content)
export WALLPAPER_BANK_REPO="file:///nonexistent"

# Set the name of the log file to include the current date and time
LOG="$PARENT_DIR/Install-Logs/install-$(date +%d-%H%M%S)_dotfiles.log"

section "KooL Hyprland dotfiles"

# Bundled dots (see vendor/SOURCES.txt)
cd vendor/Hyprland-Dots || {
  error "vendor/Hyprland-Dots not found."
  exit 1
}

if ! chmod +x copy.sh; then
  warn "Could not mark copy.sh executable; running it with bash anyway."
fi

step "Applying bundled dotfiles"
if ! bash copy.sh; then
  error "copy.sh failed; dotfiles were not fully installed."
  exit 1
fi

ok "KooL Hyprland dotfiles installed."
printf "\n%.0s" {1..2}
