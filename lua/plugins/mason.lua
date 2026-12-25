-- LazyVim installs opts.servers automatically. Only list additional tools here.
return {
  {
    "mason-org/mason.nvim",
    opts = {
      max_concurrent_installers = 1,
      ensure_installed = {
        "rust-analyzer", -- rustaceanvim manages its own client
        "eslint_d",
        "prettier",
      },
      ui = { border = "rounded" },
    },
  },
}
