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

-- Plugins ------------------------------------------------------------------
-- Managed by the built-in vim.pack (0.12+), which clones with git. Versions
-- are pinned in nvim-pack-lock.json; update with :lua vim.pack.update().
if vim.fn.executable("git") == 1 then
  vim.pack.add({
    "https://github.com/lewis6991/gitsigns.nvim",
    "https://github.com/sindrets/diffview.nvim",
    "https://github.com/craftzdog/solarized-osaka.nvim",
  }, { confirm = false })
end

-- Colorscheme: solarized-osaka, matching Ghostty's "Solarized Dark - Vivid"
-- (same author). Transparent so Ghostty's background shows through. Falls
-- back to the built-in default scheme if the plugin isn't installed.
local has_osaka, osaka = pcall(require, "solarized-osaka")
if has_osaka then
  osaka.setup({ transparent = true })
  vim.cmd.colorscheme("solarized-osaka")
end

-- gitsigns: mark changed lines and stage/reset hunk by hunk — handy for
-- reviewing what Claude changed before committing.
local has_gitsigns, gitsigns = pcall(require, "gitsigns")
if has_gitsigns then
  gitsigns.setup({
    on_attach = function(bufnr)
      local function map(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end
      local function range() return { vim.fn.line("."), vim.fn.line("v") } end

      -- ]c / [c jump between hunks (native diff motions in diff mode).
      map("n", "]c", function()
        if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gitsigns.nav_hunk("next") end
      end, "Next hunk")
      map("n", "[c", function()
        if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gitsigns.nav_hunk("prev") end
      end, "Previous hunk")

      map("n", "<leader>hs", gitsigns.stage_hunk, "Stage/unstage hunk")
      map("n", "<leader>hr", gitsigns.reset_hunk, "Reset hunk")
      map("x", "<leader>hs", function() gitsigns.stage_hunk(range()) end, "Stage selected lines")
      map("x", "<leader>hr", function() gitsigns.reset_hunk(range()) end, "Reset selected lines")
      map("n", "<leader>hS", gitsigns.stage_buffer, "Stage buffer")
      map("n", "<leader>hR", gitsigns.reset_buffer, "Reset buffer")
      map("n", "<leader>hp", gitsigns.preview_hunk, "Preview hunk")
      map("n", "<leader>hb", function() gitsigns.blame_line({ full = true }) end, "Blame line")
      map({ "o", "x" }, "ih", gitsigns.select_hunk, "Hunk text object")
    end,
  })
end

-- diffview: side-by-side review of every changed file at once (e.g. after
-- Claude touched several files), plus per-file git history.
local has_diffview, diffview = pcall(require, "diffview")
if has_diffview then
  diffview.setup({ use_icons = false }) -- icons would need nvim-web-devicons
  vim.keymap.set("n", "<leader>gd", function()
    if require("diffview.lib").get_current_view() then
      vim.cmd("DiffviewClose")
    else
      vim.cmd("DiffviewOpen")
    end
  end, { desc = "Toggle diff view of working tree" })
  vim.keymap.set("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "Git history of current file" })
  vim.keymap.set("n", "<leader>gH", "<cmd>DiffviewFileHistory<cr>", { desc = "Git history of repo" })
end
