-- Run in a fresh process with nvim --headless "+lua dofile('tests/reading.lua')"
vim.schedule(function()
  local file = vim.fn.tempname() .. ".txt"
  local ok, err = xpcall(function()
    if not vim.g.did_very_lazy then
      vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
    end
    vim.fn.writefile({ "original" }, file)
    vim.cmd.edit(vim.fn.fnameescape(file))
    local buf = vim.api.nvim_get_current_buf()
    local reading = require("config.reading")
    local autosave = require("auto-save")
    local context = require("treesitter-context")
    for _, key in ipairs({ "H", "h", "1", "9", "ut", "uR" }) do
      assert(vim.fn.maparg("<leader>" .. key, "n") ~= "", "Missing mapping: " .. key)
    end
    local diagnostics = vim.diagnostic.config()
    assert(autosave.enabled() and context.enabled() and not reading.enabled())
    context.disable()
    vim.b.autoformat = true
    vim.o.autowriteall = true
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "unsaved" })
    vim.api.nvim_exec_autocmds("InsertLeave", { buffer = buf })
    vim.fn.maparg("<leader>uR", "n", false, true).callback()
    assert(reading.enabled() and context.enabled() and not autosave.enabled())
    assert(not vim.o.autowrite and not vim.o.autowriteall and not LazyVim.format.enabled(buf))
    assert(not vim.diagnostic.config().virtual_text and not vim.diagnostic.config().virtual_lines)
    vim.cmd.enew()
    assert(not LazyVim.format.enabled(), "new buffers should inherit reading mode")
    vim.wait(2200)
    assert(vim.fn.readfile(file)[1] == "original", "a deferred save or buffer switch wrote to disk")
    vim.cmd.buffer(buf)
    vim.cmd("silent write")
    assert(vim.fn.readfile(file)[1] == "unsaved", "manual write failed")
    vim.cmd("ReadingMode")
    assert(not reading.enabled() and not context.enabled() and autosave.enabled())
    assert(vim.o.autowrite and vim.o.autowriteall and vim.g.autoformat and vim.b.autoformat)
    assert(vim.deep_equal(vim.diagnostic.config(), diagnostics))
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "restored" })
    vim.cmd.enew()
    assert(vim.fn.readfile(file)[1] == "restored", "auto-save did not resume")

    autosave.off()
    vim.g.autoformat = false
    vim.diagnostic.config({ virtual_text = false })
    reading.set(true)
    reading.set(false)
    assert(not autosave.enabled() and not vim.g.autoformat and not vim.diagnostic.config().virtual_text)
    assert(vim.v.errmsg == "", vim.v.errmsg)
  end, debug.traceback)
  vim.fn.delete(file)
  if not ok then
    io.stderr:write(err .. "\n")
    vim.cmd("cquit 1")
  end
  io.stdout:write("PASS: reading mode, pending saves, manual writes and restoration\n")
  vim.cmd("qa!")
end)
