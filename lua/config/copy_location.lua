local function copy(location)
  -- setreg("+") can return success even when no clipboard provider exists.
  if vim.fn.has("clipboard") == 1 then
    local ok, result = pcall(vim.fn.setreg, "+", location, "v")
    if ok and result == 0 then
      return "已复制"
    end
  end

  -- With 'unnamedplus', Neovim skips automatic OSC 52 even on capable terminals.
  if (vim.g.termfeatures or {}).osc52 then
    local send = require("vim.ui.clipboard.osc52").copy("+")
    if pcall(send, { location }) then
      return "已发送到终端剪贴板"
    end
  end
end

return function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    vim.notify("当前缓冲区没有文件路径", vim.log.levels.WARN)
    return
  end

  local location = path .. ":" .. vim.api.nvim_win_get_cursor(0)[1]
  -- Keep both p and "0p available without touching the system clipboard twice.
  vim.fn.setreg("0", location, "vu")
  local status = copy(location)
  vim.notify(
    (status or "系统剪贴板不可用，已存入寄存器，可用 p 粘贴") .. "\n" .. location,
    status and vim.log.levels.INFO or vim.log.levels.WARN,
    { title = "Copy path" }
  )
end
