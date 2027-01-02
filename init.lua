vim.g.mapleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = "yes"
vim.opt.wrap = false
vim.opt.cursorline = true
vim.opt.virtualedit = "block"
vim.opt.scrolloff = 4
vim.opt.sidescrolloff = 8

vim.opt.splitbelow = true
vim.opt.splitright = true
vim.opt.winborder = "rounded"

vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 0
vim.opt.shiftround = true

vim.opt.ignorecase = true
vim.opt.smartcase = true

if vim.fn.has("clipboard") == 1 then
  vim.opt.clipboard = "unnamedplus"
end

vim.opt.undofile = true
vim.opt.confirm = true
vim.opt.updatetime = 250

vim.cmd.colorscheme("utopia")

-- Built-in ftplugins already start Tree-sitter for Lua and Markdown.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    if vim.bo[event.buf].buftype ~= "" or vim.treesitter.highlighter.active[event.buf] then return end
    if vim.treesitter.get_parser(event.buf) then vim.treesitter.start(event.buf) end
  end,
})

require("coding")

vim.pack.add({
  "https://github.com/nvim-mini/mini.nvim",
  "https://github.com/folke/snacks.nvim",
})
require("interface")
require("navigation")

local map = vim.keymap.set

map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to window below" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to window above" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
