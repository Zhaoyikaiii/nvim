-- Extend LazyVim's parser management, highlighting, folds and textobject setup.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "go", "gomod", "gosum", "gowork", "rust", "css", "gitcommit" },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    keys = (function()
      local keys = {}
      local objects = {
        af = "@function.outer",
        ["if"] = "@function.inner",
        ac = "@class.outer",
        ic = "@class.inner",
        aa = "@parameter.outer",
        ia = "@parameter.inner",
      }
      for key, query in pairs(objects) do
        keys[#keys + 1] = {
          key,
          function()
            require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
          end,
          mode = { "x", "o" },
          desc = "Select " .. query,
        }
      end
      return keys
    end)(),
  },
}
