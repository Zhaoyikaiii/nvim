-- Run with this repository as your Neovim config after installing its plugins:
-- nvim --headless "+lua dofile('tests/smoke.lua')"
vim.schedule(function()
  local temporary_file
  local ok, err = xpcall(function()
    if not vim.g.did_very_lazy then
      vim.api.nvim_exec_autocmds("User", { pattern = "VeryLazy", modeline = false })
    end
    require("lazy").load({
      plugins = {
        "nvim-lspconfig",
        "blink.cmp",
        "conform.nvim",
        "nvim-treesitter",
        "nvim-treesitter-textobjects",
        "neotest",
        "nvim-dap-go",
        "telescope.nvim",
      },
    })

    local servers = vim.lsp.config
    assert(servers.gopls.settings.gopls.gofumpt, "gopls overrides were not loaded")
    assert(servers.gopls.settings.gopls.diagnosticsDelay == "500ms")
    assert(servers.gopls.settings.gopls.codelenses.gc_details == nil)
    assert(vim.lsp.is_enabled("jsonls"), "JSON language server was not enabled")
    assert(servers.gopls.init_options.semanticTokens, "gopls semantic tokens were not enabled")
    assert(servers.basedpyright.settings.basedpyright.analysis.typeCheckingMode == "standard")
    assert(servers.vtsls.settings.vtsls.autoUseWorkspaceTsdk)
    assert(not vim.lsp.is_enabled("rust_analyzer"), "duplicate Rust LSP was enabled")
    assert(vim.g.rustaceanvim.server.default_settings["rust-analyzer"].procMacro.enable)
    print("PASS: language settings and single Rust LSP owner")

    local opts = LazyVim.opts("nvim-treesitter")
    assert(opts.highlight.enable and opts.folds.enable)
    for _, lang in ipairs({ "lua", "go", "rust", "python", "typescript" }) do
      assert(vim.tbl_contains(opts.ensure_installed, lang), "missing parser: " .. lang)
    end
    assert(type(require("nvim-treesitter").get_installed) == "function")
    print("PASS: inherited Treesitter configuration")

    local conform = LazyVim.opts("conform.nvim")
    assert(conform.format_on_save == nil and conform.default_format_opts.timeout_ms == 3000)
    assert(conform.formatters_by_ft.python[1] == "ruff_organize_imports")
    assert(#LazyVim.opts("nvim-lint").linters_by_ft.python == 0)
    local tools = LazyVim.opts("mason.nvim").ensure_installed
    assert(#tools == #LazyVim.dedup(tools), "duplicate Mason installations")
    print("PASS: formatting, diagnostic and tool ownership")

    vim.cmd("noautocmd enew")
    local buf = vim.api.nvim_get_current_buf()
    vim.bo[buf].buftype = "nofile"
    require("luasnip").lsp_expand("hello ${1:world}$0")
    assert(vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == "hello world")
    require("luasnip").unlink_current()
    assert(LazyVim.opts("blink.cmp").snippets.preset == "luasnip")
    print("PASS: LuaSnip expands through the configured snippet engine")

    temporary_file = vim.fn.tempname() .. ".rs"
    vim.fn.writefile({ string.rep(" ", 110 * 1024), "fn main() {}" }, temporary_file)
    assert(vim.filetype.match({ filename = temporary_file, buf = buf }) == "rust")
    vim.fn.delete(temporary_file)
    temporary_file = nil
    print("PASS: large Rust files retain their language")

    local cwd = vim.uv.cwd()
    vim.fn.setreg("0", "keep-yank-history")
    vim.fn.setreg("/", "keep-search-history")
    vim.cmd.cd(vim.fn.stdpath("cache"))
    vim.cmd.cd(cwd)
    local undo = vim.bo[buf].undolevels
    vim.cmd("MemoryCleanup")
    assert(vim.bo[buf].undolevels == undo)
    assert(vim.fn.getreg("0") == "keep-yank-history")
    assert(vim.fn.getreg("/") == "keep-search-history")
    assert(vim.fn.exists(":MemoryStatus") == 2)
    assert(type(require("neotest-golang")) == "table")
    assert(type(require("rustaceanvim.neotest")) == "table")
    assert(require("dap").adapters.go)
    print("PASS: directory changes, test adapters and Go debugger setup")
    vim.api.nvim_buf_delete(buf, { force = true })
    assert(vim.v.errmsg == "", vim.v.errmsg)
  end, debug.traceback)
  if temporary_file then
    vim.fn.delete(temporary_file)
  end
  if not ok then
    io.stderr:write(err .. "\n")
    vim.cmd("cquit 1")
    return
  end
  print("All configuration smoke checks passed")
  vim.cmd("qa!")
end)
