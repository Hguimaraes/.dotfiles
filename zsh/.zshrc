# Simple zsh configurations for easy terminal experience
# Author: Heitor R. Guimaraes
# Largely inspired by: https://www.github.com/radleylewis/zsh

# =========================================================
# History
# =========================================================

HISTFILE="$XDG_STATE_HOME/zsh/history"
HISTSIZE=100000
SAVEHIST=100000

# Ensure the history directory exists, otherwise history is never saved
[[ -d "${HISTFILE:h}" ]] || mkdir -p "${HISTFILE:h}"

setopt APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS

# =========================================================
# Shell behaviour
# =========================================================

setopt AUTOCD
setopt NOBEEP
setopt NUMERIC_GLOB_SORT  # sort file10 after file9, not after file1

# =========================================================
# Prompt
# =========================================================
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# =========================================================
# Completion system
# =========================================================
# compinit must run before any `compdef` call below
[[ -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"

# =========================================================
# fzf — fuzzy finder (keybindings + completion)
# =========================================================
# Ctrl-R fuzzy history, Ctrl-T paste file paths, Alt-C fuzzy cd,
# and `**<TAB>` completion. Sourced after compinit so fzf's
# completion can hook into the completion system.
if command -v fzf >/dev/null 2>&1; then
  if fzf --zsh >/dev/null 2>&1; then
    # fzf >= 0.48 ships the integration inline
    eval "$(fzf --zsh)"
  else
    # Older fzf: source the shipped scripts from wherever the OS/package
    # manager put them (Debian, Homebrew arm64/x86_64, manual install).
    for _fzf_dir in \
      /usr/share/doc/fzf/examples \
      /opt/homebrew/opt/fzf/shell \
      /usr/local/opt/fzf/shell \
      "$HOME/.fzf/shell"; do
      if [[ -f "$_fzf_dir/key-bindings.zsh" ]]; then
        source "$_fzf_dir/key-bindings.zsh"
        [[ -f "$_fzf_dir/completion.zsh" ]] && source "$_fzf_dir/completion.zsh"
        break
      fi
    done
    unset _fzf_dir
  fi
fi

# =========================================================
# Smart directory navigation & lf
# =========================================================

# lf file icons (only if lf's icon file is present)
if [[ -f ~/.config/lf/icons ]]; then
  export LF_ICONS=$(tr '\n' ':' < ~/.config/lf/icons)
fi

# lf: `lfcd` opens lf and, on quit, cd's the shell into lf's last
# directory. Bound to Ctrl-O so you can jump around visually.
if command -v lf >/dev/null 2>&1; then
  lfcd() {
    local tmp cwd
    tmp="$(mktemp)"
    lf -last-dir-path="$tmp" "$@"
    if [[ -f "$tmp" ]]; then
      cwd="$(cat "$tmp")"
      rm -f "$tmp"
      [[ -d "$cwd" && "$cwd" != "$PWD" ]] && cd "$cwd"
    fi
  }
  bindkey -s '^o' 'lfcd\n'
fi

# Initialize zoxide
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi


# =========================================================
# Aliases for plugins
# =========================================================
# Better ls
alias ls='eza --icons'

# Detailed listing
alias ll='eza -lh --icons --git'

# Detailed listing including hidden files
alias la='eza -lah --icons --git'

# Tree view
alias tree='eza --tree --icons'

# Reuse ls completions for eza (avoids defining a separate completion function)
compdef eza=ls


# Neovim
alias vim='nvim'
