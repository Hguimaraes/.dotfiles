-- WezTerm configuration
-- Author: Heitor R. Guimaraes
-- Docs: https://wezterm.org/config/files.html

local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- =========================================================
-- Font
-- =========================================================
-- FiraCode Nerd Font provides the glyphs used by the starship
-- prompt and eza's --icons output.
config.font = wezterm.font("FiraCode Nerd Font")
config.font_size = 12.0

-- =========================================================
-- Appearance
-- =========================================================
config.color_scheme = "Catppuccin Mocha"
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.window_decorations = "TITLE | RESIZE"
config.window_padding = {
  left = 6,
  right = 6,
  top = 6,
  bottom = 6,
}

return config
