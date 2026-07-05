# dotfiles

Personal dotfiles for a consistent terminal environment across macOS and Linux,
managed with [GNU Stow](https://www.gnu.org/software/stow/).

Each top-level directory is a **stow package** whose contents mirror the layout
of `$HOME`. Stowing a package symlinks its files into your home directory.

## Packages

| Package     | Symlinks to                | Description                     |
| ----------- | -------------------------- | ------------------------------- |
| `zsh`       | `~/.zshrc`, `~/.zshenv`    | Zsh shell configuration         |
| `starship`  | `~/.config/starship.toml`  | [Starship](https://starship.rs) prompt |
| `nvim`      | `~/.config/nvim/`          | Neovim configuration            |
| `wezterm`   | `~/.wezterm.lua`           | [WezTerm](https://wezterm.org) terminal config |

## Dependencies

Install these before (or after) stowing. The shell config degrades gracefully
if a tool is missing, but you'll get the full experience with all of them.

- [stow](https://www.gnu.org/software/stow/) — symlink manager
- [starship](https://starship.rs) — cross-shell prompt
- [zoxide](https://github.com/ajeetdsouza/zoxide) — smarter `cd`
- [eza](https://github.com/eza-community/eza) — modern `ls` (used by the `ls`/`ll`/`la`/`tree` aliases)
- [fzf](https://github.com/junegunn/fzf) — fuzzy finder
- [neovim](https://neovim.io) — editor (aliased to `vim`)
- A [Nerd Font](https://www.nerdfonts.com) — required for prompt & icon glyphs

### macOS (Homebrew)

```sh
brew install stow starship zoxide eza fzf neovim
```

### Debian / Ubuntu

```sh
sudo apt install stow zoxide fzf neovim
# eza and starship may need their own repos or the install scripts:
curl -sS https://starship.rs/install.sh | sh
```

## Installation

```sh
git clone https://github.com/Hguimaraes/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles

# Stow individual packages...
stow zsh
stow starship
stow nvim
stow wezterm

# ...or all of them at once
stow */
```

If stow refuses because a real file already exists at the target (e.g. an
existing `~/.zshrc`), back it up first:

```sh
mv ~/.zshrc ~/.zshrc.bak
stow zsh
```

To remove a package's symlinks: `stow -D zsh`.
To restow after adding files: `stow -R zsh`.

## Notes

- **XDG base directories** are set in `zsh/.zshenv`, so config/cache/data/state
  live under `~/.config`, `~/.cache`, `~/.local/share`, and `~/.local/state`.
- Zsh history is stored at `~/.local/state/zsh/history`; the completion cache at
  `~/.cache/zsh/zcompdump`. Both directories are created automatically on first
  shell startup.
