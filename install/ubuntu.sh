#!/usr/bin/env bash
# Ubuntu/Debian dependencies for these dotfiles.
# Installed via:  just install-ubuntu
#
# KEEP IN SYNC with ../Brewfile — see CLAUDE.md.
set -euo pipefail

# In apt (Ubuntu 24.04+). starship, neovim, tree-sitter, ghostty and the font
# are handled separately below. unzip + fontconfig are needed for the font
# install; build-essential provides the C compiler nvim-treesitter builds
# parsers with.
APT_PKGS=(just git stow zoxide eza fzf lf unzip fontconfig build-essential)

# Minimum Neovim version; apt's package is too old, so we use the official
# release tarball when the installed nvim is missing or older than this.
NVIM_MIN_VERSION="0.12.0"

# Minimum tree-sitter CLI version for nvim-treesitter (main branch). apt's
# tree-sitter-cli is too old (0.20.x on 24.04), so we use the release binary.
TREE_SITTER_MIN_VERSION="0.26.1"

# PlemolJP Nerd Font release to install (matches Brewfile's font-plemol-jp-nf).
PLEMOLJP_VERSION="3.1.0"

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

# tree-sitter CLI: official release binary -> ~/.local/bin/tree-sitter.
# nvim-treesitter uses it to build parsers (e.g. Python).
ts_version() { tree-sitter --version 2>/dev/null | awk '{print $2}'; }
current_ts="$(ts_version || true)"
if [[ -z "$current_ts" ]] || \
   [[ "$(printf '%s\n' "$TREE_SITTER_MIN_VERSION" "$current_ts" | sort -V | head -n1)" != "$TREE_SITTER_MIN_VERSION" ]]; then
  case "$(uname -m)" in
    x86_64)        ts_arch=x64 ;;
    aarch64|arm64) ts_arch=arm64 ;;
    *) echo "!! Unsupported arch for tree-sitter binary: $(uname -m)"; exit 1 ;;
  esac
  echo ":: Installing latest tree-sitter CLI (found: ${current_ts:-none}, need >= $TREE_SITTER_MIN_VERSION)..."
  mkdir -p "$HOME/.local/bin"
  curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-${ts_arch}.gz" \
    | gunzip > "$HOME/.local/bin/tree-sitter.tmp"
  chmod +x "$HOME/.local/bin/tree-sitter.tmp"
  mv "$HOME/.local/bin/tree-sitter.tmp" "$HOME/.local/bin/tree-sitter"
  echo ":: $("$HOME/.local/bin/tree-sitter" --version) installed to ~/.local/bin/tree-sitter"
fi

# ghostty: not in apt on 24.04; use the community-maintained classic snap
# (listed in Ghostty's install docs).
if ! command -v ghostty >/dev/null 2>&1; then
  if command -v snap >/dev/null 2>&1; then
    echo ":: Installing ghostty (snap, not in apt)..."
    sudo snap install ghostty --classic
  else
    echo "!! snap not available; install ghostty manually: https://ghostty.org/docs/install/binary"
  fi
fi

# PlemolJP Console NF: not in apt; install the Console NF variant from the
# GitHub release into ~/.local/share/fonts.
# (fc-list's own pattern match: piping into `grep -q` SIGPIPEs under pipefail.)
if [[ -z "$(fc-list "PlemolJP Console NF")" ]]; then
  echo ":: Installing PlemolJP Console NF v${PLEMOLJP_VERSION} (not in apt)..."
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/plemoljp.zip" \
    "https://github.com/yuru7/PlemolJP/releases/download/v${PLEMOLJP_VERSION}/PlemolJP_NF_v${PLEMOLJP_VERSION}.zip"
  font_dir="$HOME/.local/share/fonts/PlemolJP"
  mkdir -p "$font_dir"
  unzip -joq "$tmp/plemoljp.zip" "*/PlemolJPConsole_NF/*.ttf" -d "$font_dir"
  rm -rf "$tmp"
  fc-cache -f "$font_dir"
fi
