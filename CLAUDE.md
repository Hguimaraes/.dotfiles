# CLAUDE.md

Guidance for working in this dotfiles repo.

## Overview

Stow-managed dotfiles. Each top-level dir (`zsh`, `starship`, `nvim`,
`wezterm`) is a stow package mirroring `$HOME`. Task automation lives in the
`justfile`; dependency installation is split per-OS.

## Adding or removing a tool/dependency

Dependencies are defined **separately for each OS**, so a change must be made
in **both** places or the two platforms will drift:

- **macOS** → `Brewfile`
- **Ubuntu/Debian** → `install/ubuntu.sh` (`APT_PKGS`, plus any special
  installer for tools not in apt, e.g. starship)

When adding a new tool, also:

1. Wire it into the relevant config (usually `zsh/.zshrc`).
2. Update the dependency list and usage/hotkey tables in `README.md`.

## Conventions

- Shell config must degrade gracefully when a tool is missing (guard with
  `command -v <tool>` / file-existence checks).
- Keep config cross-platform (macOS + Ubuntu).
