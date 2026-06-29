return {
  { 'Bilal2453/luvit-meta', lazy = true },
  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = 'luvit-meta/library', words = { 'vim%.uv' } },
        { path = 'snacks.nvim', words = { 'Snacks', 'snacks' } },
      },
    },
  },
  {
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = { 'saghen/blink.cmp', 'folke/lazydev.nvim' },
    config = function(_, opts)
      vim.lsp.config('*', { capabilities = require('blink.cmp').get_lsp_capabilities() })
      for server, config in pairs(opts.servers) do
        vim.lsp.config(server, config)
      end
      vim.lsp.enable(vim.tbl_keys(opts.servers))
    end,
    opts = {
      servers = {
        -- Full emmylua_ls config (correct `emmylua` settings schema) lives in
        -- after/lsp/emmylua_ls.lua; here we only enable it.
        emmylua_ls = {},
        eslint = {},
        fallow = {},
        gopls = {},
        oxfmt = {},
        oxlint = {},
        jsonls = {},
        marksman = {},
        -- lua_ls disabled — using emmylua_ls as the single Lua server. Re-enable
        -- this block (and disable emmylua_ls) to switch back.
        -- copilot = {
        --   on_attach = function(client, bufnr)
        --     if client:supports_method('textDocument/inlineCompletion', bufnr) then
        --       vim.lsp.inline_completion.enable(true, { bufnr = bufnr })
        --     end
        --   end,
        -- },
        prismals = {},
        pyright = {},
        tailwindcss = {},
        typos_lsp = {
          filetypes = { '*', 'oil' },
        },
        -- TypeScript 7 native language server (`tsc --lsp --stdio`). Uses the
        -- project's node_modules/.bin/tsc when it is >= 7, otherwise tsc on $PATH.
        -- Replaces typescript-tools.nvim, which needs tsserver.js (gone in TS 7).
        tsc = {
          on_attach = function(client, bufnr)
            require('twoslash-queries').attach(client, bufnr)
          end,
        },
        yamlls = {
          settings = {
            yaml = {
              schemas = {
                kubernetes = '*.yaml',
                ['http://json.schemastore.org/github-workflow'] = '.github/workflows/*',
                ['http://json.schemastore.org/github-action'] = '.github/action.{yml,yaml}',
                ['http://json.schemastore.org/ansible-stable-2.9'] = 'roles/tasks/*.{yml,yaml}',
                ['http://json.schemastore.org/prettierrc'] = '.prettierrc.{yml,yaml}',
                ['http://json.schemastore.org/kustomization'] = 'kustomization.{yml,yaml}',
                ['http://json.schemastore.org/ansible-playbook'] = '*play*.{yml,yaml}',
                ['http://json.schemastore.org/chart'] = 'Chart.{yml,yaml}',
                ['https://json.schemastore.org/dependabot-v2'] = '.github/dependabot.{yml,yaml}',
                ['https://json.schemastore.org/gitlab-ci'] = '*gitlab-ci*.{yml,yaml}',
                ['https://raw.githubusercontent.com/OAI/OpenAPI-Specification/main/schemas/v3.1/schema.json'] = '*api*.{yml,yaml}',
                ['https://raw.githubusercontent.com/compose-spec/compose-spec/master/schema/compose-spec.json'] = '*docker-compose*.{yml,yaml}',
                ['https://raw.githubusercontent.com/argoproj/argo-workflows/master/api/jsonschema/schema.json'] = '*flow*.{yml,yaml}',
              },
            },
          },
        },
      },
    },
  },
}
