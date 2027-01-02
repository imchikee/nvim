vim.opt.autocomplete = true
vim.opt.autocompletedelay = 120
vim.opt.completeopt = { "menu", "menuone", "noselect", "fuzzy", "popup" }

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { current_line = false },
  virtual_lines = { current_line = true },
  float = { source = "if_many" },
})

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/completion", event.buf) then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
    end
  end,
})

if vim.fn.executable("clangd") == 1 then
  vim.lsp.config("clangd", {
    cmd = { "clangd" },
    filetypes = { "c", "cpp" },
    root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
  })
  vim.lsp.enable("clangd")
end

if vim.fn.executable("lua-language-server") == 1 then
  vim.lsp.config("lua_ls", {
    cmd = { "lua-language-server" },
    filetypes = { "lua" },
    root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
    before_init = function(_, config)
      -- Only this configuration needs Neovim's LuaJIT API definitions.
      local root = config.root_dir
      if not root or vim.uv.fs_realpath(root) ~= vim.uv.fs_realpath(vim.fn.stdpath("config")) then return end
      if vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc") then return end
      config.settings = {
        Lua = {
          runtime = { version = "LuaJIT" },
          workspace = { library = { vim.env.VIMRUNTIME .. "/lua" }, checkThirdParty = false },
        },
      }
    end,
  })
  vim.lsp.enable("lua_ls")
end

vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(event)
    if vim.b[event.buf].format_on_save then
      vim.lsp.buf.format({ bufnr = event.buf })
    end
  end,
})
