return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        gopls = require("lsp.gopls"),
      },
    },
  },
}
