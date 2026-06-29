-- Kotlin: JetBrains' official kotlin-lsp (IntelliJ-based) driven by kotlin.nvim.
--
-- Install the server:  brew install JetBrains/utils/kotlin-lsp
-- (it bundles its own JBR runtime, so no system JDK is needed to *run* it).
--
-- kotlin.nvim registers and starts `kotlin_lsp` itself, with the
-- workspace/configuration handler, JetBrains client extensions (intentions,
-- extract/inline refactorings), completion fix-ups and a per-project system
-- path. Do NOT also add `kotlin_lsp` (or the deprecated fwcd
-- `kotlin_language_server`) to lspconfig.lua's servers — a second client
-- would lack those handlers and break inlay hints / code actions.
--
-- NOTE: kotlin-lsp builds are time-limited pre-release builds. If the server
-- refuses to start (exit code 7), run `brew upgrade kotlin-lsp`.
-- Per-project overrides: drop a `.kotlin-lsp.lua` returning an opts table in the project root.
---@type LazySpec[]
return {
  {
    'AlexandrosAlexiou/kotlin.nvim',
    ft = { 'kotlin' },
    dependencies = { 'neovim/nvim-lspconfig', 'stevearc/oil.nvim', 'folke/trouble.nvim' },
    init = function()
      -- No Mason here: point kotlin.nvim at the Homebrew install (it expects
      -- <dir>/bin/intellij-server).
      if not vim.env.KOTLIN_LSP_DIR then
        local dir = '/opt/homebrew/opt/kotlin-lsp/libexec'
        if vim.uv.fs_stat(dir) then
          vim.env.KOTLIN_LSP_DIR = dir
        end
      end
    end,
    opts = {
      jvm_args = { '-Xmx4g' },
      inlay_hints = {
        enabled = true,
        parameters = true,
        parameters_compiled = true,
        types_property = true,
        types_variable = true,
        function_return = true,
        function_parameter = true,
        lambda_return = true,
        call_chains = false,
      },
      -- Don't send usage statistics to JetBrains.
      data_sharing = 'none',
    },
  },
}
