vim.pack.add({
  {
    src = "https://github.com/stevearc/conform.nvim",
    version = vim.version.range("9.1.0")
  }
})

-- Return the edition `rustfmt` should use for a file in `directory`.
local function rust_edition(directory)
  local fallback = "2024"

  local manifest = vim.fs.find("Cargo.toml", { upward = true, path = directory })[1]
  if not manifest then
    return fallback
  end

  local metadata = vim.system(
    { "cargo", "metadata", "--no-deps", "--format-version", "1", "--manifest-path", manifest },
    { text = true }
  ):wait()
  if metadata.code ~= 0 then
    return fallback
  end

  for _, package in ipairs(vim.json.decode(metadata.stdout).packages) do
    if package.manifest_path == manifest then
      return package.edition
    end
  end

  return fallback
end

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
    },
    rustfmt = {
      args = function(_, ctx)
        return { "--emit=stdout", "--edition=" .. rust_edition(ctx.dirname) }
      end
    }
  },
  format_on_save = {
    lsp_format = "fallback"
  }
})
