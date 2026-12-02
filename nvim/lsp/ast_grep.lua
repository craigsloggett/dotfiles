local global = vim.fs.joinpath(vim.env.XDG_CONFIG_HOME, "ast-grep", "sgconfig.yml")

return {
  cmd = function(dispatchers, config)
    local cmd = { "ast-grep", "lsp" }
    if not vim.uv.fs_stat(vim.fs.joinpath(config.root_dir, "sgconfig.yml")) then
      vim.list_extend(cmd, { "--config", global })
    end
    return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.root_dir })
  end,
  filetypes = { "go", "json", "lua", "python", "rust", "sh", "swift", "terraform", "yaml" },
  root_markers = { "sgconfig.yml", ".git" },
  workspace_required = true
}
