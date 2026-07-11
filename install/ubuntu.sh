#!/usr/bin/env bash
# Ubuntu/Debian dependencies for these dotfiles.
# Installed via:  just install-ubuntu
#
# KEEP IN SYNC with ../Brewfile — see CLAUDE.md.
set -euo pipefail

# In apt (Ubuntu 24.04+). starship is handled separately below.
APT_PKGS=(stow zoxide eza fzf lf neovim)

echo ":: Updating apt..."
sudo apt update

echo ":: Installing via apt: ${APT_PKGS[*]}"
sudo apt install -y "${APT_PKGS[@]}"

# starship is not packaged in apt; use the official installer.
if ! command -v starship >/dev/null 2>&1; then
  echo ":: Installing starship (not in apt)..."
  curl -sS https://starship.rs/install.sh | sh
fi

echo "!! Nerd Font not installed automatically — grab one from https://www.nerdfonts.com"
