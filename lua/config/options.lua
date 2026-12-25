vim.opt.relativenumber = true
vim.g.autoformat = true
vim.filetype.add({ extension = { gotmpl = "gotmpl" } })

-- Remote copies use OSC52; pastes use the local register instead of querying a
-- terminal clipboard that may be unsupported or time out over SSH/tmux.
if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
  local function paste()
    return { vim.fn.getreg('"', 1, true), vim.fn.getregtype('"') }
  end
  vim.g.clipboard = {
    name = "OSC52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end
