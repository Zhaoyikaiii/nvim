-- nvim --clean -l tests/ssh.lua
local open = vim.ui.open
vim.env.SSH_CONNECTION, vim.env.SSH_TTY = nil, nil
dofile("lua/config/options.lua")
dofile("lua/config/autocmds.lua")
assert(vim.ui.open == open and vim.g.clipboard == nil, "local desktop behavior changed")

local copied
local osc52 = require("vim.ui.clipboard.osc52")
osc52.copy = function()
  return function(lines)
    copied = table.concat(lines, "\n")
  end
end
vim.env.SSH_CONNECTION = "test"
dofile("lua/config/options.lua")
vim.fn.setreg('"', { "local", "register" }, "V")
local paste = vim.g.clipboard.paste["+"]()
assert(vim.deep_equal(paste, { { "local", "register" }, "V" }))

local copy_location = dofile("lua/config/copy_location.lua")
local level
local notify = vim.notify
vim.notify = function(_, severity)
  level = severity
end
local file = vim.fn.tempname() .. " 代码.go"
vim.api.nvim_buf_set_name(0, file)
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "first", "second" })
vim.api.nvim_win_set_cursor(0, { 2, 0 })
local location = file .. ":2"
copy_location()
assert(copied == location and vim.fn.getreg("0") == location)

-- A terminal can support OSC 52 without SSH variables or a clipboard provider.
local has = vim.fn.has
vim.fn.has = function(feature, ...)
  if feature == "clipboard" then
    return 0
  end
  return has(feature, ...)
end
vim.env.SSH_CONNECTION = nil
vim.o.clipboard = "unnamedplus"
vim.g.termfeatures = { osc52 = true }
copied = nil
copy_location()
assert(copied == location and level == vim.log.levels.INFO)
vim.g.termfeatures = { osc52 = false }
copied = nil
copy_location()
assert(copied == nil and level == vim.log.levels.WARN)
assert(vim.fn.getreg('"') == location and vim.fn.getregtype("0") == "v")
vim.fn.has = has
vim.notify = notify
vim.o.clipboard = ""
vim.env.SSH_CONNECTION = "test"
print("PASS: file location over SSH, terminal fallback and register-only copy")

local delegated
vim.ui.open = function(path, opts)
  delegated = { path, opts }
  return "native-result"
end
dofile("lua/config/autocmds.lua")
vim.ui.open("https://example.com")
assert(copied == "https://example.com")
local opts = { cmd = { "custom-opener" } }
assert(vim.ui.open("local-file.txt", opts) == "native-result")
assert(delegated[1] == "local-file.txt" and delegated[2] == opts)
print("PASS: local desktop behavior, SSH URL copy and non-blocking register paste")
