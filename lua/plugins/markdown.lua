-- Markdown preview and Obsidian notes.
return {
  {
    "obsidian-nvim/obsidian.nvim",
    version = "^3",
    lazy = true,
    ft = "markdown",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      legacy_commands = false,
      workspaces = {
        {
          name = "TheForest",
          path = vim.env.OBSIDIAN_VAULT or vim.fn.expand("~/workspace/TheForest"),
        },
      },
      -- 日记笔记
      daily_notes = {
        folder = "daily",
        date_format = "%Y-%m-%d",
      },
      completion = {
        min_chars = 2,
      },
      -- 新建笔记时使用标题作为文件名
      note_id_func = function(title)
        if title ~= nil then
          return title:gsub(" ", "-"):lower()
        else
          return tostring(os.time())
        end
      end,
      -- wiki 链接样式
      link = { style = "wiki" },
      -- 用 telescope 作选择器
      picker = {
        name = "telescope.nvim",
      },
    },
    keys = {
      { "<leader>on", "<cmd>Obsidian new<cr>", desc = "New note" },
      { "<leader>oo", "<cmd>Obsidian open<cr>", desc = "Open in Obsidian app" },
      { "<leader>os", "<cmd>Obsidian search<cr>", desc = "Search notes" },
      { "<leader>oq", "<cmd>Obsidian quick_switch<cr>", desc = "Quick switch note" },
      { "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Backlinks" },
      { "<leader>ot", "<cmd>Obsidian tags<cr>", desc = "Tags" },
      { "<leader>od", "<cmd>Obsidian today<cr>", desc = "Today's daily note" },
      { "<leader>ol", "<cmd>Obsidian link<cr>", desc = "Link selection", mode = "v" },
      { "<leader>or", "<cmd>Obsidian rename<cr>", desc = "Rename note" },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "Avante" },
    opts = {
      file_types = { "markdown", "Avante" },
      heading = { width = "block" },
      code = { width = "block", left_pad = 2, right_pad = 2 },
      checkbox = { enabled = true },
    },
    keys = {
      { "<leader>mp", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown preview (render-markdown)" },
    },
  },
}
