-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local reading = require("config.reading")
local toggle = Snacks.toggle({ name = "Reading Mode", get = reading.enabled, set = reading.set })
toggle:map("<leader>uR")
vim.api.nvim_create_user_command("ReadingMode", function()
  toggle:toggle()
end, { desc = "Toggle source reading mode" })

-- LSP Rename
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "Rename symbol" })

vim.keymap.set("n", "<leader>cP", require("config.copy_location"), { desc = "Copy file path with line" })
