return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      -- Avoid whole-package Go checks on every InsertLeave/BufEnter.
      events = { "BufWritePost", "BufReadPost" },
      linters_by_ft = {
        go = { "golangcilint" },
        python = {}, -- Ruff's LSP already publishes Python diagnostics.
        javascript = { "eslint_d" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        javascriptreact = { "eslint_d" },
      },
      linters = {
        golangcilint = {
          condition = function(ctx)
            return vim.fn.executable("golangci-lint") == 1 and vim.fs.root(ctx.filename, { "go.mod", "go.work" }) ~= nil
          end,
        },
        eslint_d = {
          condition = function(ctx)
            return vim.fn.executable("eslint_d") == 1
              and vim.fs.root(ctx.filename, {
                  "eslint.config.js",
                  "eslint.config.mjs",
                  "eslint.config.cjs",
                  "eslint.config.ts",
                  "eslint.config.mts",
                  "eslint.config.cts",
                  ".eslintrc",
                  ".eslintrc.js",
                  ".eslintrc.cjs",
                  ".eslintrc.json",
                  ".eslintrc.yml",
                  ".eslintrc.yaml",
                })
                ~= nil
          end,
        },
      },
    },
    keys = {
      {
        "<leader>cL",
        function()
          require("lint").try_lint()
        end,
        desc = "Run linters",
      },
    },
  },
}
