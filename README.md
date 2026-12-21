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
| `ghostty`   | `~/.config/ghostty/config` | [Ghostty](https://ghostty.org) terminal config |
| `claude`    | `~/.claude/CLAUDE.md`      | Global [Claude Code](https://claude.com/claude-code) instructions |

## Dependencies

Install these before (or after) stowing. The shell config degrades gracefully
if a tool is missing, but you'll get the full experience with all of them.

- [just](https://github.com/casey/just) — task runner (`just setup`, `just stow`, …)
- [git](https://git-scm.com) — used by Neovim's built-in plugin manager (`vim.pack`)
- [stow](https://www.gnu.org/software/stow/) — symlink manager
- [starship](https://starship.rs) — cross-shell prompt
- [zoxide](https://github.com/ajeetdsouza/zoxide) — smarter `cd`
- [eza](https://github.com/eza-community/eza) — modern `ls` (used by the `ls`/`ll`/`la`/`tree` aliases)
- [fzf](https://github.com/junegunn/fzf) — fuzzy finder
- [lf](https://github.com/gokcehan/lf) — terminal file manager (`Ctrl-O` wrapper)
- [neovim](https://neovim.io) **0.12+** — editor (aliased to `vim`)
- [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter) **0.26.1+** and a C compiler — build Neovim's Treesitter parsers (Python highlighting)
- [Ghostty](https://ghostty.org) — terminal emulator
- [PlemolJP Console NF](https://github.com/yuru7/PlemolJP) — Nerd Font used by the Ghostty config (prompt & icon glyphs)

### macOS (Homebrew)

```sh
brew install just git stow starship zoxide eza fzf lf neovim tree-sitter-cli
brew install --cask ghostty font-plemol-jp-nf
```

### Debian / Ubuntu

```sh
sudo apt install just git stow zoxide eza fzf lf build-essential
# starship isn't in apt; use the official installer:
curl -sS https://starship.rs/install.sh | sh
# apt's neovim is too old (0.9.x on 24.04); install.sh fetches the official
# release tarball into ~/.local/opt/nvim and links ~/.local/bin/nvim.
# apt's tree-sitter-cli is too old (0.20.x on 24.04); install.sh downloads the
# official release binary into ~/.local/bin/tree-sitter.
# ghostty isn't in apt on 24.04; use the community snap:
sudo snap install ghostty --classic
# PlemolJP isn't in apt; install.sh unzips the Console NF variant from its
# GitHub release into ~/.local/share/fonts.
```

## Installation

Common tasks are automated with [`just`](https://github.com/casey/just).
After cloning, `just setup` installs the right dependencies for your OS and
symlinks everything:

```sh
git clone https://github.com/Hguimaraes/.dotfiles.git ~/.dotfiles
cd ~/.dotfiles

just setup        # install deps (per-OS) + stow all packages
```

`just` itself has to exist first. Either install it (`brew install just` /
`sudo apt install just`), or run the OS installer directly
(`brew bundle` / `./install/ubuntu.sh`), which installs `just` with everything
else, then run `just stow`.

Run `just --list` to see every recipe. The useful ones:

| Recipe            | Action                                          |
| ----------------- | ----------------------------------------------- |
| `just setup`      | Install dependencies + stow all packages        |
| `just install`    | Install dependencies only (auto-detects OS)     |
| `just stow`       | Symlink all packages into `$HOME`               |
| `just restow`     | Re-symlink after adding files to a package      |
| `just unstow`     | Remove all symlinks                             |
| `just update`     | `git pull` then re-stow                          |

Dependencies are defined per-OS in `Brewfile` (macOS) and `install/ubuntu.sh`
(Ubuntu/Debian). If you don't want `just`, run those directly
(`brew bundle` / `./install/ubuntu.sh`) and `stow` the packages by hand.

If stow refuses because a real file already exists at the target (e.g. an
existing `~/.zshrc`), back it up first:

```sh
mv ~/.zshrc ~/.zshrc.bak
just stow
```

## Usage

Quick reference for the tools wired into the shell.

### Hotkeys

| Key       | Tool | Action                                             |
| --------- | ---- | -------------------------------------------------- |
| `Ctrl-R`  | fzf  | Fuzzy search command history                       |
| `Ctrl-T`  | fzf  | Pick a file/dir path and paste it onto the command |
| `Alt-C`   | fzf  | Fuzzy `cd` into a subdirectory                     |
| `**`+`Tab`| fzf  | Fuzzy completion for the current command           |
| `Ctrl-O`  | lf   | Open lf; on quit, shell `cd`s to lf's last dir     |

Inside fzf: type to filter, `↑`/`↓` to move, `Enter` to select, `Esc` to cancel.
Inside lf: `j`/`k` move, `l`/`→` enter dir, `h`/`←` go up, `Enter` open, `q` quit.

### Commands & aliases

| Command            | Tool     | Action                                    |
| ------------------ | -------- | ----------------------------------------- |
| `z <dir>`          | zoxide   | Jump to a frequently-used directory       |
| `zi`               | zoxide   | Interactive directory pick (fuzzy)        |
| `ls`               | eza      | List with icons                           |
| `ll`               | eza      | Long listing with git status             |
| `la`               | eza      | Long listing incl. hidden files          |
| `tree`             | eza      | Recursive tree view                       |
| `vim`              | neovim   | Open Neovim                               |

`EDITOR`/`VISUAL` are set to `nvim` (in `zsh/.zshenv`) when it's installed, so
git and Claude Code use it. In Claude Code, `Ctrl-G` opens the current prompt
in Neovim for long edits; save and quit to send it back.

### Neovim keymaps

Leader is `Space`.

| Key           | Mode          | Action                                                   |
| ------------- | ------------- | -------------------------------------------------------- |
| `<leader>cf`  | normal        | Copy `@path` reference (for a Claude Code prompt)        |
| `<leader>cr`  | normal/visual | Copy `@path#L10-20` reference for the line or selection  |
| `Ctrl-\ Ctrl-\` | terminal    | Leave terminal mode (e.g. Claude Code in `:terminal`)    |
| `]c` / `[c`   | normal        | Next / previous git hunk (gitsigns)                      |
| `<leader>hp`  | normal        | Preview hunk diff                                        |
| `<leader>hs`  | normal/visual | Stage (or unstage) hunk / selected lines                 |
| `<leader>hr`  | normal/visual | Reset hunk / selected lines to the index                 |
| `<leader>hS`  | normal        | Stage whole buffer                                       |
| `<leader>hR`  | normal        | Reset whole buffer                                       |
| `<leader>hb`  | normal        | Blame current line                                       |
| `ih`          | op/visual     | Hunk text object (e.g. `dih`, `vih`)                     |
| `<leader>gd`  | normal        | Toggle side-by-side diff of all changes (diffview)       |
| `<leader>gh`  | normal        | Git history of the current file                          |
| `<leader>gH`  | normal        | Git history of the repo                                  |

References are relative to Neovim's working directory, so start `nvim` and
`claude` from the same project root.

The [starship](https://starship.rs) prompt and [zoxide](https://github.com/ajeetdsouza/zoxide)
history build up automatically as you work — no action needed.

## Notes

- **Ghostty** is kept to appearance and notifications only; panes, tabs and
  sessions are left to the multiplexer running inside it. Reload the config
  with `Ctrl+Shift+,` (Linux) / `Cmd+Shift+,` (macOS). List themes with
  `ghostty +list-themes`. The `Solarized Dark - Vivid` theme in
  `ghostty/.config/ghostty/themes/` is copied from
  [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles).

- **Neovim** reloads buffers automatically when a file changes on disk (e.g.
  edited by Claude Code or git). Undo history survives the reload, so `u`
  reverts an external edit in that buffer.

- **Neovim plugins** are managed by the built-in `vim.pack` (no plugin
  manager to install). They're cloned on first launch, pinned in
  `nvim/.config/nvim/nvim-pack-lock.json`; update with
  `:lua vim.pack.update()`. Without `git`, Neovim starts without plugins.

- **Neovim colorscheme** is
  [solarized-osaka](https://github.com/craftzdog/solarized-osaka.nvim), which
  matches the Ghostty theme. It's transparent, so Ghostty's background shows
  through. If the plugin is missing, Neovim uses its default scheme.

- **Treesitter** highlighting is enabled for Python via
  [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter). The
  parser is built in the background on first launch (reopen the file once it
  reports "Language installed"); updating the plugin rebuilds parsers. To add
  a language, append it to `ts_langs` in `init.lua`. Without the tree-sitter
  CLI or a C compiler, Python keeps Neovim's regex highlighting.

- **XDG base directories** are set in `zsh/.zshenv`, so config/cache/data/state
  live under `~/.config`, `~/.cache`, `~/.local/share`, and `~/.local/state`.
- Zsh history is stored at `~/.local/state/zsh/history`; the completion cache at
  `~/.cache/zsh/zcompdump`. Both directories are created automatically on first
  shell startup.
