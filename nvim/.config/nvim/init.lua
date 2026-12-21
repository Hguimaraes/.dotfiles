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

-- Reload buffers changed on disk (e.g. by Claude Code or git) instead of
-- editing a stale copy. 'autoread' only acts when a check runs, so trigger
-- one on focus/buffer switches and after idle. Undo history survives the
-- reload, so `u` reverts an external edit.
opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  group = vim.api.nvim_create_augroup("auto_checktime", { clear = true }),
  callback = function()
    if vim.fn.getcmdwintype() == "" then vim.cmd("silent! checktime") end
  end,
})
