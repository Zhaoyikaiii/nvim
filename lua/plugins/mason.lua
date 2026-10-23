-- LazyVim installs opts.servers automatically. Only list additional tools here.
return {
  {
    "mason-org/mason.nvim",
    opts = {
      max_concurrent_installers = 2,
      ensure_installed = {
        "eslint_d",
        "prettier",
      },
      ui = { border = "rounded" },
    },
  },
}
