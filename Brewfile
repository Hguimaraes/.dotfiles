# Brewfile — macOS dependencies for these dotfiles.
# Installed via:  just install-mac  (or: brew bundle)
#
# KEEP IN SYNC with install/ubuntu.sh — see CLAUDE.md.

brew "just"      # task runner (justfile recipes)
brew "git"       # needed by nvim's built-in plugin manager (vim.pack)
brew "stow"      # symlink manager for the dotfiles packages
brew "starship"  # cross-shell prompt
brew "zoxide"    # smarter cd
brew "eza"       # modern ls (ls/ll/la/tree aliases)
brew "fzf"       # fuzzy finder (Ctrl-R / Ctrl-T / Alt-C)
brew "lf"        # terminal file manager (Ctrl-O)
brew "neovim"    # editor (aliased to vim); needs >= 0.12, brew ships latest stable
brew "tree-sitter-cli" # builds nvim-treesitter parsers; needs >= 0.26.1

# Terminal emulator
cask "ghostty"

# Nerd Font — required for prompt & icon glyphs (used by ghostty config)
cask "font-plemol-jp-nf"
