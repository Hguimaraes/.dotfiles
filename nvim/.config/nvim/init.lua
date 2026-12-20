-- Minimal Neovim config (requires 0.12+). Built-in defaults plus a few tweaks.

vim.g.mapleader = " "

local opt = vim.opt
opt.number = true            -- line numbers
opt.relativenumber = true    -- relative numbers for quick jumps
opt.mouse = "a"              -- mouse support
opt.clipboard = "unnamedplus" -- use the system clipboard
opt.expandtab = true         -- spaces instead of tabs
opt.shiftwidth = 2
opt.tabstop = 2
opt.ignorecase = true        -- case-insensitive search...
opt.smartcase = true         -- ...unless the pattern has capitals
opt.undofile = true          -- persistent undo
opt.signcolumn = "yes"       -- avoid text shifting when signs appear
opt.scrolloff = 8
