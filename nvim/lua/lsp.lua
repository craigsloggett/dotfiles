vim.diagnostic.config({
  virtual_lines = { current_line = true },
  float = { source = true }
})

vim.keymap.set("n", "gd", vim.lsp.buf.definition)

vim.lsp.enable({
  "gopls",
  "lua_ls",
  "ruff",
  "rust_analyzer",
  "sourcekit",
  "terraformls",
  "tflint",
  "ty"
})
