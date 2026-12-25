local M = {}
local saved

function M.enabled()
  return saved ~= nil
end

function M.set(enabled)
  if enabled == M.enabled() then
    return
  end

  -- Load the normal diagnostics configuration even when starting on the dashboard.
  require("lazy").load({ plugins = { "nvim-lspconfig", "auto-save.nvim", "nvim-treesitter-context" } })
  local autosave = require("auto-save")
  local context = require("treesitter-context")
  if enabled then
    local diagnostics = vim.diagnostic.config()
    saved = {
      autosave = autosave.enabled(),
      autowrite = vim.o.autowrite,
      autowriteall = vim.o.autowriteall,
      autoformat = vim.g.autoformat,
      local_format = {},
      diagnostics = { virtual_text = diagnostics.virtual_text, virtual_lines = diagnostics.virtual_lines },
      context = context.enabled(),
    }

    -- off() removes the triggers but doesn't cancel a pending InsertLeave timer.
    vim.api.nvim_exec_autocmds("User", { pattern = "ReadingModeEnter", modeline = false })
    autosave.off()
    vim.o.autowrite = false
    vim.o.autowriteall = false
    vim.g.autoformat = false
    -- LazyVim gives explicit buffer settings precedence over the global option.
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.b[buf].autoformat == true then
        table.insert(saved.local_format, buf)
        vim.b[buf].autoformat = false
      end
    end
    vim.diagnostic.config({ virtual_text = false, virtual_lines = false })
    if not saved.context then
      context.enable()
    end
  else
    vim.o.autowrite = saved.autowrite
    vim.o.autowriteall = saved.autowriteall
    vim.g.autoformat = saved.autoformat
    for _, buf in ipairs(saved.local_format) do
      if vim.api.nvim_buf_is_valid(buf) then
        vim.b[buf].autoformat = true
      end
    end
    vim.diagnostic.config(saved.diagnostics)
    if context.enabled() ~= saved.context then
      context.toggle()
    end
    if autosave.enabled() ~= saved.autosave then
      autosave.toggle()
    end
    saved = nil
  end
  vim.cmd.redrawstatus()
end

return M
