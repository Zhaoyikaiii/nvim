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
