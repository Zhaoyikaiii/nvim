-- Editing feel: comment, surround, autopairs, ui enhancements
return {
  -- Comments, pairs and indent guides use LazyVim's defaults.

  -- Surround: cs, ds, ys operations
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    opts = {},
  },

  -- Status line
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        disabled_filetypes = { statusline = { "dashboard", "oil" } },
      },
      sections = {
        lualine_a = {
          "mode",
          {
            function()
              return "READ"
            end,
            cond = require("config.reading").enabled,
          },
        },
        lualine_b = { "branch", "diff", "diagnostics" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "encoding", "fileformat", "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
    },
  },

  -- Auto-detect indent style
  {
    "tpope/vim-sleuth",
    event = "BufReadPre",
  },

  -- TODO/HACK/BUG highlight
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      {
        "]T",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Next TODO",
      },
      {
        "[T",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "Prev TODO",
      },
      { "<leader>ft", "<cmd>TodoTelescope<cr>", desc = "Find TODOs" },
    },
  },
}
