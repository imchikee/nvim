require("mini.icons").setup()
require("mini.git").setup()
require("mini.statusline").setup()
vim.opt.laststatus = 2
vim.opt.showmode = false
vim.opt.ruler = false

local tabline = require("mini.tabline")
tabline.setup({
  format = function(buf, label)
    local modified = vim.bo[buf].modified and "+ " or ""
    return tabline.default_format(buf, label) .. modified
  end,
})

local function dashboard_sections(dashboard)
  local win = dashboard.win
  local width = vim.api.nvim_win_get_width(win)
  local height = vim.api.nvim_win_get_height(win)
  dashboard.opts.width = math.min(43, width)
  local compact = width < 39 or height < 22

  -- Snacks recenters its lines on resize, but Neovim keeps the old viewport.
  vim.schedule(function()
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == dashboard.buf then
      vim.api.nvim_win_call(win, function()
        vim.fn.winrestview({ leftcol = 0, topline = 1 })
      end)
    end
  end)

  return {
    compact and { header = "UTOPIA", padding = 1 } or { section = "header" },
    { section = "keys", gap = compact and 0 or 1, padding = 1 },
    { footer = "按空格查看快捷键" },
  }
end

require("snacks").setup({
  styles = {
    dashboard = { wo = { scrolloff = 0, fillchars = "eob: ", statusline = " " } },
  },
  explorer = { enabled = true },
  picker = {
    ui_select = false,
    sources = {
      explorer = {
        title = "文件树",
        on_show = function(picker)
          MiniClue.ensure_buf_triggers(picker.list.win.buf)
        end,
        win = { list = { wo = { statusline = " a 新建  r 改名  ? 帮助" } } },
        layout = { layout = { width = 30, min_width = 22 } },
      },
    },
    win = {
      input = {
        bo = { autocomplete = false },
        keys = {
          ["<Esc>"] = { "cancel", mode = { "n", "i" } },
          ["<Tab>"] = { "toggle_preview", mode = { "n", "i" } },
        },
      },
    },
  },
  dashboard = {
    preset = {
      header = [[
██  ██ ██████  ████  █████  ██  ████
██  ██   ██   ██  ██ ██  ██ ██ ██  ██
██  ██   ██   ██  ██ █████  ██ ██████
██  ██   ██   ██  ██ ██     ██ ██  ██
 ████    ██    ████  ██     ██ ██  ██]],
      keys = {
        { key = "f", icon = " ", desc = "查找文件", action = "<Space>ff" },
        { key = "w", icon = " ", desc = "搜索项目文本", action = "<Space>fw" },
        { key = "o", icon = " ", desc = "最近文件", action = "<Space>fr" },
        { key = "e", icon = " ", desc = "文件树", action = "<Space>e" },
        { key = "n", icon = " ", desc = "新建文件", action = ":enew | startinsert" },
        { key = "q", icon = " ", desc = "退出", action = ":quit" },
      },
    },
    sections = dashboard_sections,
  },
})
