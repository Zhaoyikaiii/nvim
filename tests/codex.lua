-- Check real keymaps and prompt rendering without starting a Codex process.
vim.schedule(function()
  local path = vim.fn.tempname() .. " 源码.txt"
  local ok, err = xpcall(function()
    if not vim.g.did_very_lazy then
      vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
    end
    vim.fn.writefile({ "before", "func run() {", '  log("你好 {file}")', "}", "after" }, path)
    vim.cmd.edit(vim.fn.fnameescape(path))
    require("lazy").load({ plugins = { "sidekick.nvim" } })
    local config = require("sidekick.config")
    assert(config.cli.win.layout == "right" and config.cli.win.split.width == 0.4)
    assert(config.nes.enabled == false and not vim.lsp.is_enabled("copilot"))

    local draft, toggled
    local cli = require("sidekick.cli")
    cli.toggle = function(opts)
      toggled = opts.name
    end
    cli.send = function(opts)
      assert(opts.name == "codex" and opts.submit == false)
      draft = require("sidekick.text").to_string(opts.text)
    end
    local function press(keys)
      draft = nil
      -- The stub, unlike the real CLI, leaves the selection active.
      vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
      vim.api.nvim_feedkeys(vim.keycode(keys), "mx", false)
    end

    press("<Space>aa")
    assert(toggled == "codex")
    press("<Space>af")
    assert(draft == "@" .. path)
    press("2G0<Space>at")
    assert(draft == "@" .. path .. ":2:1")
    press("2GVjj<Space>av")
    assert(draft == "@" .. path .. ':2-4\nfunc run() {\n  log("你好 {file}")\n}')
    press("2GVjj<Space>ae")
    assert(draft:find("只做分析") and draft:find("你好 {file}", 1, true))
    press("<Space>ar")
    assert(draft:find("审查"))
    press("<Space>ac")
    assert(draft:find("调用链"))

    local ns = vim.api.nvim_create_namespace("codex_test")
    vim.diagnostic.set(ns, 0, {
      { lnum = 0, col = 0, message = "outside" },
      { lnum = 2, col = 2, message = "inside" },
    })
    press("2GVjj<Space>ax")
    assert(draft:find("inside") and not draft:find("outside"))
    local select = vim.ui.select
    vim.ui.select = function(items, _, cb)
      vim.cmd("normal! G")
      cb(items[1])
    end
    press("2GVjj<Space>ap")
    vim.ui.select = select
    assert(draft:find("走读") and draft:find(":2-4", 1, true))
    assert(vim.v.errmsg == "", vim.v.errmsg)
  end, debug.traceback)
  vim.fn.delete(path)
  if not ok then
    io.stderr:write(err .. "\n")
    vim.cmd("cquit 1")
  end
  io.stdout:write("PASS: Codex mappings, exact selection, diagnostics and draft-only prompts\n")
  vim.cmd("qa!")
end)
