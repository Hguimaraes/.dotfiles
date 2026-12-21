# ~/.zshenv

# Centralizing config/cache/data locations
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"

# GPG
export GPG_TTY=$(tty)

# Path
export PATH="$HOME/.local/bin:$PATH"

# Editor — used by git, Claude Code's Ctrl-G prompt editor, etc.
if command -v nvim >/dev/null 2>&1; then
  export EDITOR=nvim
  export VISUAL=nvim
fi
