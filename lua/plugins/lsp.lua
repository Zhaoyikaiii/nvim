-- LSP-related shared configuration
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        basedpyright = require("lsp.basedpyright"),
        ruff = require("lsp.ruff"),
        vtsls = require("lsp.vtsls"),
        lua_ls = require("lsp.lua_ls"),
        jsonls = {},
        -- rustaceanvim starts rust-analyzer itself.
        rust_analyzer = { enabled = false },
      },
    },
  },

  -- Configure mason.nvim for LSP management
  {
    "mason-org/mason.nvim",
    opts = {
      max_concurrent_installers = 1, -- Limit concurrent installations
    },
  },

  -- Configure telescope for code actions (on-demand instead of always active)
  {
    "nvim-telescope/telescope.nvim",
    opts = {
      pickers = {
        lsp_references = {
          theme = "dropdown",
          previewer = false, -- Disable previewer to save memory
        },
        lsp_definitions = {
          theme = "dropdown",
          previewer = false,
        },
        lsp_implementations = {
          theme = "dropdown",
          previewer = false,
        },
      },
    },
  },

  -- Retain the plugin's default save events and debounce delayed writes.
  {
    "okuuva/auto-save.nvim",
    opts = {
      debounce_delay = 2000, -- Increase debounce to reduce LSP calls
    },
  },
}