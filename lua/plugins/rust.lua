return {
  {
    "mrcjkb/rustaceanvim",
    -- 8.x supports Neovim 0.11 and 0.12; 9.x requires 0.12 everywhere.
    version = "^8",
    lazy = false, -- rustaceanvim is already a filetype plugin.
    init = function()
      vim.g.rustaceanvim = {
        server = {
          default_settings = {
            ["rust-analyzer"] = {
              cargo = { features = {} }, -- Analyze the project's default features.
              check = { command = "clippy" },
              procMacro = { enable = true },
              files = {
                excludeDirs = { ".git", "target", "node_modules", "dist" },
              },
            },
          },
        },
      }
    end,
    keys = {
      { "<leader>rr", "<cmd>RustAnalyzer restart<cr>", desc = "Restart Rust Analyzer", ft = "rust" },
      { "<leader>rs", "<cmd>RustAnalyzer start<cr>", desc = "Start Rust Analyzer", ft = "rust" },
      { "<leader>rx", "<cmd>RustAnalyzer stop<cr>", desc = "Stop Rust Analyzer", ft = "rust" },
      { "<leader>rc", "<cmd>RustLsp reloadWorkspace<cr>", desc = "Reload Rust workspace", ft = "rust" },
      {
        "<leader>rm",
        function()
          vim.diagnostic.reset(nil, 0)
        end,
        desc = "Clear diagnostics",
        ft = "rust",
      },
    },
  },
  {
    "nvim-neotest/neotest",
    opts = { adapters = { ["rustaceanvim.neotest"] = {} } },
  },
  {
    "folke/which-key.nvim",
    opts = { spec = { { "<leader>r", group = "Rust", icon = "󱘗 " } } },
  },
}
