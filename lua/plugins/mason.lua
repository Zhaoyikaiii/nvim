-- LazyVim manages LSP servers from opts.servers and runs the Mason installer.
return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "goimports", "golangci-lint", "eslint_d", "prettier",
        -- rustaceanvim starts this server independently of nvim-lspconfig.
        "rust-analyzer",
      },
      ui = { border = "rounded" },
    },
  },
}
