-- The built-in linter picks its final argument once, using the startup cwd.
-- Run it in the buffer's package even when Neovim opened above several modules.
local function prepare_go_lint(filename)
  if vim.fn.executable("golangci-lint") ~= 1 or vim.fn.filereadable(filename) ~= 1 then
    return false
  end
  local go = require("lint").linters.golangcilint
  -- Queue overlapping package checks instead of failing on the global lock.
  if not vim.tbl_contains(go.args, "--allow-serial-runners") then
    table.insert(go.args, 2, "--allow-serial-runners")
  end
  go.cwd = vim.fs.dirname(filename)
  go.args[#go.args] = vim.fs.root(filename, "go.mod") and "." or filename
  return true
end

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
            return prepare_go_lint(ctx.filename)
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
          if vim.bo.filetype ~= "go" or prepare_go_lint(vim.api.nvim_buf_get_name(0)) then
            require("lint").try_lint()
          end
        end,
        desc = "Run linters",
      },
    },
  },
}
