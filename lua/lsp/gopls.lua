-- gopls config
return {
  init_options = { semanticTokens = true },
  settings = {
    gopls = {
      gofumpt = true,
      codelenses = {
        generate = true,
        regenerate_cgo = true,
        run_govulncheck = true,
        test = true,
        tidy = true,
        upgrade_dependency = true,
        vendor = true,
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
      analyses = {
        nilness = true,
        unusedparams = true,
        unusedwrite = true,
        shadow = true,
      },
      usePlaceholders = true,
      diagnosticsDelay = "500ms",
      staticcheck = true,
      directoryFilters = { "-.git", "-.vscode", "-.idea", "-node_modules" },
    },
  },
}
