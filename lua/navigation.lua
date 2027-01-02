local snacks = require("snacks")
local function leader(keys, action, description)
  vim.keymap.set("n", "<leader>" .. keys, action, { desc = description })
end

leader("n", "<cmd>enew<cr>", "新建缓冲区")
leader("w", "<cmd>write<cr>", "保存文件")
leader("c", "<cmd>bdelete<cr>", "关闭缓冲区")
leader("q", "<cmd>quit<cr>", "退出窗口")
leader("Q", "<cmd>qall<cr>", "退出全部窗口")
leader("e", function() snacks.explorer() end, "切换文件树")
leader("bn", "<cmd>bnext<cr>", "下一个缓冲区")
leader("bp", "<cmd>bprevious<cr>", "上一个缓冲区")
leader("bb", "<cmd>buffer #<cr>", "返回上个文件")

local function preview_hint(layout)
  for _, pane in ipairs(layout.layout) do
    if pane.win == "preview" then
      pane.title = "Ctrl+b 上滚  Ctrl+f 下滚    {preview}"
    end
  end
end

local function picker(keys, label, source, options)
  local function open()
    snacks.picker.pick(source, vim.tbl_extend("force", options or {}, {
      title = label .. "  ↑↓ 选择  Tab 预览  Enter 确认  Esc 退出",
      layout = { config = preview_hint },
    }))
  end
  for _, key in ipairs(keys) do
    leader(key, open, label)
  end
end

picker({ "?" }, "搜索快捷键", "keymaps", { modes = { "n" } })
picker({ "ff", "<Space>" }, "查找文件", "files")
picker({ "fb" }, "切换缓冲区", "buffers")
picker({ "fr" }, "最近文件", "recent")
picker({ "fw", "/" }, "搜索项目文本", "grep", { regex = false })

picker({ "ld" }, "跳转到定义", "lsp_definitions")
picker({ "lr" }, "查找引用", "lsp_references", { auto_confirm = false })
picker({ "ls" }, "当前文件符号", "lsp_symbols")
picker({ "lx" }, "当前文件诊断", "diagnostics_buffer")
leader("lh", vim.lsp.buf.hover, "查看文档")
leader("ln", vim.lsp.buf.rename, "重命名符号")
leader("la", vim.lsp.buf.code_action, "代码操作")
leader("lf", function() vim.lsp.buf.format() end, "格式化文件")
leader("lt", function()
  if not vim.b.format_on_save and #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/formatting" }) == 0 then
    vim.notify("当前文件没有可用的格式化服务", vim.log.levels.WARN)
    return
  end
  vim.b.format_on_save = not vim.b.format_on_save
  vim.notify(vim.b.format_on_save and "当前文件已开启保存时格式化" or "当前文件已关闭保存时格式化")
end, "切换保存时格式化")

-- Keep Tab for preview in Git pickers too, instead of staging a file.
local git_view = { win = { input = { keys = {
  ["<Tab>"] = { "toggle_preview", mode = { "n", "i" } },
  ["<c-r>"] = false,
} } } }
picker({ "gs" }, "工作区状态", "git_status", git_view)
picker({ "gd" }, "查看改动", "git_diff", git_view)

require("mini.clue").setup({
  triggers = { { mode = "n", keys = "<Leader>" } },
  clues = {
    { mode = "n", keys = "<Leader>b", desc = "› 缓冲区" },
    { mode = "n", keys = "<Leader>f", desc = "› 查找与搜索" },
    { mode = "n", keys = "<Leader>g", desc = "› Git" },
    { mode = "n", keys = "<Leader>l", desc = "› 代码与诊断" },
  },
  window = {
    delay = 150,
    config = function(buf)
      local width = math.min(34, vim.o.columns - 2)
      local height = math.min(vim.api.nvim_buf_line_count(buf), vim.o.lines - 4)
      return {
        anchor = "NW", border = "rounded", width = width, height = height,
        footer = " Esc 取消  退格 返回 ", footer_pos = "center",
        row = math.floor((vim.o.lines - height - 2) / 2),
        col = math.floor((vim.o.columns - width - 2) / 2),
      }
    end,
  },
})

-- mini.clue skips unlisted buffers. The dashboard also suppresses FileType.
vim.api.nvim_create_autocmd("User", {
  pattern = "SnacksDashboardOpened",
  callback = function()
    -- With "nvim .", the explorer already has focus when the dashboard opens.
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].filetype == "snacks_dashboard" then
        MiniClue.ensure_buf_triggers(buf)
      end
    end
  end,
})
