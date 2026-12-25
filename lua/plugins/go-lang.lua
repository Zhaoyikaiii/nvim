return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- Replace the Go extra's settings so removed gopls options stay removed.
      opts.servers.gopls = require("lsp.gopls")
    end,
  },
}
