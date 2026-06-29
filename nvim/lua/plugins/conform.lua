---@type LazySpec[]
return {
  {
    'stevearc/conform.nvim',
    cmd = { 'ConformInfo' },
    event = { 'BufWritePre' },
    config = function(_, opts)
      require('conform').setup(opts)
      -- Restart prettierd daemon when a prettier config file is saved so it picks up the new config.
      -- Without this, the daemon caches "no config" for a project and ignores newly added config files.
      vim.api.nvim_create_autocmd('BufWritePost', {
        pattern = {
          '.prettierrc',
          '.prettierrc.json',
          '.prettierrc.yml',
          '.prettierrc.yaml',
          '.prettierrc.json5',
          '.prettierrc.js',
          '.prettierrc.cjs',
          '.prettierrc.mjs',
          '.prettierrc.toml',
          'prettier.config.js',
          'prettier.config.cjs',
          'prettier.config.mjs',
        },
        callback = function()
          vim.fn.system 'prettierd stop'
          vim.notify('prettierd restarted (config changed)', vim.log.levels.INFO)
        end,
        desc = 'Restart prettierd when prettier config changes',
      })
    end,
    ---@module 'conform'
    ---@type conform.setupOpts
    opts = {
      notify_on_error = false,
      formatters_by_ft = {
        go = { 'goimports', 'gofmt' },
        javascript = { 'oxfmt', 'prettierd', 'prettier', stop_after_first = true },
        javascriptreact = { 'oxfmt', 'prettierd', 'prettier', stop_after_first = true },
        -- kotlin-lsp formats with IntelliJ's code style (honours .editorconfig).
        -- Must be non-empty, otherwise the '_' prettier fallback below wins.
        kotlin = { lsp_format = 'prefer' },
        lua = { 'stylua', stop_after_first = true },
        markdown = function(bufnr)
          -- Notebooks (.ipynb opened as markdown via jupytext): prettier can't infer a parser from .ipynb
          if vim.api.nvim_buf_get_name(bufnr):match '%.ipynb$' then
            return {}
          end
          -- Only fall back to plain prettier when prettierd isn't installed, so prettier never runs twice.
          return { 'markdownlint-cli2', vim.fn.executable 'prettierd' == 1 and 'prettierd' or 'prettier' }
        end,
        python = { 'ruff' },
        rust = { 'rustfmt' },
        typescript = { 'oxfmt', 'prettierd', 'prettier', stop_after_first = true },
        typescriptreact = { 'oxfmt', 'prettierd', 'prettier', stop_after_first = true },

        ['_'] = { 'prettierd', 'prettier' },
      },
      format_on_save = {
        timeout_ms = 2000,
        lsp_format = 'fallback',
      },
      formatters = {
        -- Keep conform's built-in oxfmt (node_modules/.bin/oxfmt --stdin-filepath),
        -- but only use it in projects with an oxfmt config; others fall through to prettier.
        oxfmt = {
          condition = function(_, ctx)
            return vim.fs.root(ctx.buf, { '.oxfmtrc.json', '.oxfmtrc.jsonc', 'oxfmt.config.ts' }) ~= nil
          end,
        },
        -- eslint_d = {
        --   command = 'eslint_d',
        --   args = { '--fix' },
        -- },
      },
    },
  },
}
