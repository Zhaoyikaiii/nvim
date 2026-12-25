return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        jsonls = {},
        basedpyright = require("lsp.basedpyright"),
        ruff = require("lsp.ruff"),
        vtsls = require("lsp.vtsls"),
        lua_ls = require("lsp.lua_ls"),
        -- rustaceanvim owns this client; avoid starting a second rust-analyzer.
        rust_analyzer = { enabled = false },
      },
    },
  },
  {
    "okuuva/auto-save.nvim",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      trigger_events = {
        immediate_save = { "BufLeave" },
        defer_save = { "InsertLeave" },
        cancel_deferred_save = { "InsertEnter", { "User", pattern = "ReadingModeEnter" } },
      },
      debounce_delay = 2000,
      condition = function(buf)
        return vim.bo[buf].buftype == ""
          and vim.bo[buf].filetype ~= "gitcommit"
          and vim.bo[buf].filetype ~= "gitrebase"
          and vim.api.nvim_buf_get_name(buf) ~= ""
      end,
    },
  },
}
