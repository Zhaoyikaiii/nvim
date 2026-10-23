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
