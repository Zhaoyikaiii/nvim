-- Keep local URL opening native. Over SSH, copy URLs to the terminal clipboard.
if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
  local open = vim.ui.open
  vim.ui.open = function(path, opts)
    if not path:match("^https?://") then
      return open(path, opts)
    end
    require("vim.ui.clipboard.osc52").copy("+")({ path }, "v")
    vim.notify("链接已复制到本地剪贴板：\n" .. path, vim.log.levels.INFO)
    return nil, nil
  end
end

-- LSP clients follow each buffer's project root; changing cwd must not stop them.

-- Skip expensive highlighting without changing the filetype or detaching Rust LSP.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("large_rust_files", { clear = true }),
  pattern = "rust",
  callback = function(ev)
    if vim.fn.getfsize(vim.api.nvim_buf_get_name(ev.buf)) > 100 * 1024 then
      vim.schedule(function()
        if vim.api.nvim_buf_is_loaded(ev.buf) and vim.bo[ev.buf].filetype == "rust" then
          vim.treesitter.stop(ev.buf)
        end
      end)
    end
  end,
})
