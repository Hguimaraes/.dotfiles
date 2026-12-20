#!/usr/bin/env bash
# Ubuntu/Debian dependencies for these dotfiles.
# Installed via:  just install-ubuntu
#
# KEEP IN SYNC with ../Brewfile — see CLAUDE.md.
set -euo pipefail

# In apt (Ubuntu 24.04+). starship and neovim are handled separately below.
APT_PKGS=(stow zoxide eza fzf lf)

# Minimum Neovim version; apt's package is too old, so we use the official
# release tarball when the installed nvim is missing or older than this.
NVIM_MIN_VERSION="0.12.0"

echo ":: Updating apt..."
sudo apt update

echo ":: Installing via apt: ${APT_PKGS[*]}"
sudo apt install -y "${APT_PKGS[@]}"

# starship is not packaged in apt; use the official installer.
if ! command -v starship >/dev/null 2>&1; then
  echo ":: Installing starship (not in apt)..."
  curl -sS https://starship.rs/install.sh | sh
fi

# neovim: official release tarball -> ~/.local/opt/nvim, linked into ~/.local/bin.
nvim_version() { nvim --version 2>/dev/null | head -n1 | sed -E 's/^NVIM v([0-9.]+).*/\1/'; }
current_nvim="$(nvim_version || true)"
if [[ -z "$current_nvim" ]] || \
   [[ "$(printf '%s\n' "$NVIM_MIN_VERSION" "$current_nvim" | sort -V | head -n1)" != "$NVIM_MIN_VERSION" ]]; then
  case "$(uname -m)" in
    x86_64)        nvim_arch=x86_64 ;;
    aarch64|arm64) nvim_arch=arm64 ;;
    *) echo "!! Unsupported arch for neovim tarball: $(uname -m)"; exit 1 ;;
  esac
  echo ":: Installing latest stable neovim (found: ${current_nvim:-none}, need >= $NVIM_MIN_VERSION)..."
  tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${nvim_arch}.tar.gz" \
    | tar -xz -C "$tmp"
  rm -rf "$HOME/.local/opt/nvim"
  mkdir -p "$HOME/.local/opt" "$HOME/.local/bin"
  mv "$tmp/nvim-linux-${nvim_arch}" "$HOME/.local/opt/nvim"
  rm -rf "$tmp"
  ln -sf "$HOME/.local/opt/nvim/bin/nvim" "$HOME/.local/bin/nvim"
  echo ":: neovim $("$HOME/.local/bin/nvim" --version | head -n1) installed to ~/.local/bin/nvim"
fi

echo "!! Nerd Font not installed automatically — grab one from https://www.nerdfonts.com"
