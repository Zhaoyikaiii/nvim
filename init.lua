-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

-- Monitor Neovim memory without changing the editing session.
require("config.memory-manager").setup({
  max_memory_mb = 512, -- Reference size for the Lua garbage collection threshold
  check_interval = 15000, -- Check every 15 seconds
  cleanup_threshold = 0.7, -- Clean at 70% usage
})
