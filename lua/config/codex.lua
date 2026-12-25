local M = {}

local titles = {
  explain = "走读源码  ·  职责、关键逻辑与设计取舍",
  calls = "调用链    ·  追踪上下游和异步边界",
  review = "代码审查  ·  查找问题与缺失的测试",
  diagnostics = "诊断分析  ·  解释报错并给出验证方法",
}

local prompts = {
  explain = "请用中文带我走读这段源码。先说明它在项目中的职责，再逐段解释关键逻辑、上下游调用和设计取舍。最后推荐下一处值得阅读的文件和行号。",
  calls = "请用中文追踪这里的调用链。从入口到当前函数，再到关键下游调用，标出文件、行号和异步边界。区分源码能确认的路径和推测。",
  review = "请用中文审查这里的代码。按严重程度列出可复现的问题、影响、文件行号和缺少的测试。没有明确问题时请直说。",
  diagnostics = "请用中文分析下面的诊断信息，解释根因、建议的最小修复和验证方法。",
}

local function capture()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" or vim.bo.buftype ~= "" then
    return
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local ctx = { buf = vim.api.nvim_get_current_buf(), file = "@" .. path }
  ctx.position = ("%s:%d:%d"):format(ctx.file, row, col + 1)
  local mode = vim.fn.mode()
  if mode == "v" or mode == "V" or mode == "\22" then
    local a, b = vim.fn.getpos("v"), vim.fn.getpos(".")
    local lines = vim.fn.getregion(a, b, { type = mode, exclusive = vim.o.selection == "exclusive" })
    ctx.first, ctx.last = math.min(a[2], b[2]), math.max(a[2], b[2])
    ctx.position = ("%s:%d-%d"):format(ctx.file, ctx.first, ctx.last)
    ctx.selection = table.concat(lines, "\n")
  end
  return ctx
end

local function stage(kind, ctx)
  local parts = { kind == "file" and ctx.file or ctx.position }
  if prompts[kind] then
    table.insert(parts, 1, prompts[kind] .. "只做分析，不修改文件。")
  end
  if ctx.selection then
    table.insert(parts, ctx.selection)
  end
  if kind == "diagnostics" then
    local count = #parts
    for _, d in ipairs(vim.diagnostic.get(ctx.buf)) do
      local line = d.lnum + 1
      if not ctx.first or (line >= ctx.first and line <= ctx.last) then
        local severity = vim.diagnostic.severity[d.severity] or "?"
        table.insert(parts, ("%d:%d [%s] %s"):format(line, d.col + 1, severity, d.message))
      end
    end
    if #parts == count then
      vim.notify("当前范围没有诊断信息", vim.log.levels.INFO)
      return
    end
  end
  -- Pass literal text so braces in source code are never interpreted as prompt variables.
  local text = require("sidekick.text").to_text(table.concat(parts, "\n"))
  require("sidekick.cli").send({ name = "codex", text = text, submit = false })
end

function M.draft(kind)
  -- The picker changes the active window and leaves Visual mode.
  local ctx = capture()
  if not ctx then
    vim.notify("请在源码文件中使用 Codex 快捷键", vim.log.levels.WARN)
    return
  end
  if kind ~= "pick" then
    return stage(kind, ctx)
  end
  local choices = { "explain", "calls", "review", "diagnostics" }
  vim.ui.select(choices, {
    prompt = "Codex 提问模板",
    format_item = function(key)
      return titles[key]
    end,
  }, function(key)
    if key then
      stage(key, ctx)
    end
  end)
end

return M
