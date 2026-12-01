vim.pack.add({
  {
    src = "https://github.com/stevearc/conform.nvim",
    version = vim.version.range("9.1.0")
  }
})

require("conform").setup({
  formatters_by_ft = {
    go = { "golangci-lint" },
    json = { "jq" },
    markdown = { "rumdl" },
    python = { "ruff_fix", "ruff_organize_imports", "ruff_format" },
    rust = { "rustfmt" },
    sh = { "shfmt" },
    swift = { "swiftformat" },
    yaml = { "yamlfmt" }
  },
  formatters = {
    ["golangci-lint"] = {
      cwd = require("conform.util").root_file({ ".golangci.yml", "go.mod" })
    },
    jq = {
      prepend_args = { "-S" }
    },
    rumdl = {
      command = "rumdl",
      args = { "fmt", "--stdin-filename", "$FILENAME", "-" },
      stdin = true
    }
  },
  format_on_save = {
    lsp_format = "fallback"
  }
})
