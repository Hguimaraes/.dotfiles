# justfile — task runner for these dotfiles.
# Run `just` or `just --list` to see available recipes.

# List available recipes (default).
default:
    @just --list

# Install deps for the current OS, then stow everything.
setup: install stow

# Detect the OS and install its dependencies.
install:
    #!/usr/bin/env bash
    set -euo pipefail
    case "$(uname -s)" in
      Darwin) just install-mac ;;
      Linux)  just install-ubuntu ;;
      *) echo "Unsupported OS: $(uname -s)"; exit 1 ;;
    esac

# macOS dependencies (Homebrew, reads Brewfile).
install-mac:
    brew bundle --file=Brewfile

# Ubuntu/Debian dependencies (apt + starship, neovim, ghostty).
install-ubuntu:
    ./install/ubuntu.sh

# Symlink all packages into $HOME. ~/.claude must be a real dir, or stow
# would link the whole dir into the repo (and Claude's state with it).
stow:
    mkdir -p ~/.claude
    stow zsh starship nvim ghostty claude

# Re-symlink after adding files to a package.
restow:
    mkdir -p ~/.claude
    stow -R zsh starship nvim ghostty claude

# Remove all symlinks.
unstow:
    stow -D zsh starship nvim ghostty claude

# Pull latest and re-stow.
update:
    git pull --ff-only && just restow
