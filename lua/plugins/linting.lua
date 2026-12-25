-- nvim-lint: async linting
return {
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost", "BufNewFile" },
    config = function()
      local lint = require("lint")

      -- Keep nvim-lint's version-specific flags. Resolve the target per buffer,
      -- since the editor may have been opened above several Go modules.
      local go = lint.linters.golangcilint
      go.args[#go.args] = function()
        return vim.fs.root(0, "go.mod") and "." or vim.api.nvim_buf_get_name(0)
      end

      local function lint_current()
        if vim.bo.buftype ~= "" then
          return
        end
        if vim.bo.filetype == "go" then
          local file = vim.api.nvim_buf_get_name(0)
          if vim.fn.filereadable(file) == 1 then
            lint.try_lint(nil, { cwd = vim.fs.dirname(file) })
          end
        else
          lint.try_lint()
        end
      end

      lint.linters_by_ft = {
        go         = { "golangcilint" },
        -- The Ruff language server already publishes Python diagnostics.
        javascript = { "eslint_d" },
        typescript = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        javascriptreact = { "eslint_d" },
      }

      -- Auto-lint on save and read
      local lint_augroup = vim.api.nvim_create_augroup("nvim_lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = lint_augroup,
        callback = lint_current,
      })

      vim.keymap.set("n", "<leader>cl", lint_current, { desc = "Trigger lint" })
    end,
  },
}
