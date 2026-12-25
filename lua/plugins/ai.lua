local function toggle()
  require("sidekick.cli").toggle({ name = "codex" })
end

local function draft(kind)
  return function()
    require("config.codex").draft(kind)
  end
end

return {
  {
    "folke/sidekick.nvim",
    cmd = { "Sidekick", "Codex", "CodexToggle" },
    keys = {
      { "<leader>aa", toggle, mode = { "n", "t" }, desc = "Toggle Codex" },
      { "<leader>af", draft("file"), desc = "Codex: file path" },
      { "<leader>at", draft("position"), desc = "Codex: cursor position" },
      { "<leader>av", draft("selection"), mode = "x", desc = "Codex: selection" },
      { "<leader>ae", draft("explain"), mode = { "n", "x" }, desc = "Codex: 中文走读" },
      { "<leader>ac", draft("calls"), mode = { "n", "x" }, desc = "Codex: 分析调用链" },
      { "<leader>ar", draft("review"), mode = { "n", "x" }, desc = "Codex: 代码审查" },
      { "<leader>ax", draft("diagnostics"), mode = { "n", "x" }, desc = "Codex: 分析诊断" },
      { "<leader>ap", draft("pick"), mode = { "n", "x" }, desc = "Codex: 选择提问模板" },
    },
    opts = {
      nes = { enabled = false },
      copilot = { status = { enabled = false } },
      cli = {
        win = {
          layout = "right",
          split = { width = 0.4 },
          keys = {
            stopinsert = { "<C-q>", "hide", mode = "t" },
          },
        },
      },
    },
    config = function(_, opts)
      require("sidekick").setup(opts)
      for _, command in ipairs({ "Codex", "CodexToggle" }) do
        vim.api.nvim_create_user_command(command, toggle, { desc = "Toggle Codex" })
      end
    end,
  },
}
