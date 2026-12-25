-- Report Neovim's resident memory separately from its Lua heap. Language
-- servers run in other processes and are managed by the LSP client.
local M = {}
M.config = { max_memory_mb = 512, check_interval = 15000, cleanup_threshold = 0.7 }

local function rss_mb()
  return (vim.uv.resident_set_memory() or 0) / (1024 * 1024)
end

local function status()
  print(("Neovim RSS %.0f MiB, Lua heap %.1f MiB"):format(rss_mb(), collectgarbage("count") / 1024))
end

function M.cleanup()
  collectgarbage("collect")
  status()
end

local timer
local function stop_monitoring()
  if timer then
    timer:stop()
    timer:close()
    timer = nil
  end
end

function M.setup(opts)
  M.config = vim.tbl_extend("force", M.config, opts or {})
  stop_monitoring()
  local threshold = M.config.max_memory_mb * M.config.cleanup_threshold
  -- Collect once on crossing the threshold. A sustained high RSS can come
  -- from native allocations, which repeated Lua collections cannot reclaim.
  local above = false
  timer = assert(vim.uv.new_timer())
  timer:start(M.config.check_interval, M.config.check_interval, vim.schedule_wrap(function()
    local high = rss_mb() >= threshold
    if high and not above then
      collectgarbage("collect")
    end
    above = high
  end))

  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = vim.api.nvim_create_augroup("MemoryManager", { clear = true }),
    callback = stop_monitoring,
  })
  vim.api.nvim_create_user_command("MemoryCleanup", M.cleanup, {})
  vim.api.nvim_create_user_command("MemoryStatus", status, {})
  vim.keymap.set("n", "<leader>mc", M.cleanup, { desc = "Memory Cleanup" })
  vim.keymap.set("n", "<leader>ms", status, { desc = "Memory Status" })
end

return M
