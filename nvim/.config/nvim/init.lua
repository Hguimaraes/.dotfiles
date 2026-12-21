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

-- Copy a Claude Code file reference (@path#L10-20) for pasting into a prompt.
-- The path is relative to Neovim's cwd, so run nvim and claude from the
-- same project root. Falls back to the unnamed register without a clipboard.
local function copy_ref(with_lines)
  local path = vim.fn.expand("%:.")
  if path == "" then
    return vim.notify("Buffer has no file", vim.log.levels.WARN)
  end
  local ref = "@" .. path
  if with_lines then
    local first, last = vim.fn.line("v"), vim.fn.line(".")
    if first > last then first, last = last, first end
    ref = ref .. "#L" .. first .. (first ~= last and "-" .. last or "")
  end
  vim.fn.setreg('"', ref)
  if vim.fn.has("clipboard") == 1 then vim.fn.setreg("+", ref) end
  if vim.fn.mode():match("[vV\22]") then
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
  end
  vim.notify("Copied " .. ref)
end
vim.keymap.set("n", "<leader>cf", function() copy_ref(false) end, { desc = "Copy @file reference" })
vim.keymap.set({ "n", "x" }, "<leader>cr", function() copy_ref(true) end, { desc = "Copy @file#L reference" })

-- Prose settings for markdown (CLAUDE.md, READMEs, notes) and commit
-- messages: soft-wrap at word boundaries and spell-check.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("prose", { clear = true }),
  pattern = { "markdown", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.spell = true
  end,
})

-- Leave terminal mode with <C-\><C-\> (the built-in <C-\><C-n> is awkward).
-- Not <Esc><Esc>: TUIs like Claude Code use Esc to interrupt and Esc Esc to
-- rewind, and a mapping on Esc would delay or swallow those keys.
vim.keymap.set("t", [[<C-\><C-\>]], [[<C-\><C-n>]], { desc = "Exit terminal mode" })
