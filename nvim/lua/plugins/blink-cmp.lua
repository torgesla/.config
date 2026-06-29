return {
  {
    'saghen/blink.cmp',
    event = { 'InsertEnter', 'CmdlineEnter' },
    dependencies = {
      { 'saghen/blink.compat', opts = {} },
      'kdheepak/cmp-latex-symbols',
      'rafamadriz/friendly-snippets',
      { 'nvim-mini/mini.icons', opts = {} },
    },
    version = '*',
    config = function(_, opts)
      require('blink.cmp').setup(opts)
      -- Markdown: don't fetch/show completions while typing prose (it adds input lag).
      -- Completion is still available on demand with <C-space>.
      -- `show_on_keyword` only accepts a boolean, so flip it per buffer on InsertEnter.
      local trigger = require('blink.cmp.config').completion.trigger
      local defaults = { kw = trigger.show_on_keyword, tc = trigger.show_on_trigger_character }
      local manual_fts = { markdown = true }
      vim.api.nvim_create_autocmd('InsertEnter', {
        group = vim.api.nvim_create_augroup('blink-manual-filetypes', { clear = true }),
        callback = function(ev)
          local manual = manual_fts[vim.bo[ev.buf].filetype] == true
          trigger.show_on_keyword = not manual and defaults.kw
          trigger.show_on_trigger_character = not manual and defaults.tc
        end,
      })
    end,
    opts = {
      appearance = {
        -- use_nvim_cmp_as_default = true,
        -- nerd_font_variant = 'mono',
      },
      cmdline = {
        completion = {
          ghost_text = { enabled = true },
          menu = { auto_show = true },
        },
        keymap = {
          preset = 'inherit',
          -- ['<CR>'] = { 'accept', 'fallback' },
        },
      },
      keymap = {
        preset = 'default',
        ['<Tab>'] = {
          'snippet_forward',
          function() -- sidekick next edit suggestion
            return require('sidekick').nes_jump_or_apply()
          end,
          function() -- copilot inline completion (ghost text)
            return vim.lsp.inline_completion.get()
          end,
          'fallback',
        },
      },
      completion = {
        accept = { auto_brackets = { enabled = false } },
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
        keyword = { range = 'full' },
        menu = {
          auto_show = true,
          draw = {
            columns = { { 'kind_icon' }, { 'label', gap = 1 } },
            components = {
              kind_icon = {
                text = function(ctx)
                  local kind_icon, _, _ = require('mini.icons').get('lsp', ctx.kind)
                  return kind_icon
                end,
                highlight = function(ctx)
                  local _, hl, _ = require('mini.icons').get('lsp', ctx.kind)
                  return hl
                end,
              },
              kind = {
                highlight = function(ctx)
                  local _, hl, _ = require('mini.icons').get('lsp', ctx.kind)
                  return hl
                end,
              },
              -- label = {
              --   text = function(ctx)
              --     return require('colorful-menu').blink_components_text(ctx)
              --   end,
              --   highlight = function(ctx)
              --     return require('colorful-menu').blink_components_highlight(ctx)
              --   end,
              -- },
            },
          },
        },
      },
      fuzzy = {
        implementation = 'prefer_rust_with_warning',
        sorts = { 'exact', 'score', 'sort_text' },
      },
      signature = { enabled = true },
      sources = {
        default = {
          'lsp',
          'path',
          'snippets',
          'buffer',
          -- 'copilot',
          -- 'omni', -- duplicates the lsp source (omnifunc = vim.lsp.omnifunc) and runs synchronously
          -- 'spell',
        },
        per_filetype = {
          lua = { inherit_defaults = true, 'lazydev' },
          -- latex symbols is a huge list routed through blink.compat; only use it where it matters
          markdown = { inherit_defaults = true, 'latex' },
          tex = { inherit_defaults = true, 'latex' },
          plaintex = { inherit_defaults = true, 'latex' },
        },
        providers = {
          buffer = {
            opts = {
              get_bufnrs = function()
                local bufs = {}
                for _, win in ipairs(vim.api.nvim_list_wins()) do
                  bufs[vim.api.nvim_win_get_buf(win)] = true
                end
                return vim.tbl_keys(bufs)
              end,
            },
          },
          -- copilot = {
          --   name = 'copilot',
          --   module = 'blink-cmp-copilot',
          --   score_offset = 100,
          --   async = true,
          -- },
          lazydev = {
            name = 'LazyDev',
            module = 'lazydev.integrations.blink',
            score_offset = 100,
          },
          latex = {
            name = 'latex_symbols',
            module = 'blink.compat.source', -- Feeds through compat layer
            score_offset = -1,
          },
          snippets = {
            should_show_items = function(ctx)
              return ctx.trigger.initial_kind ~= 'trigger_character'
            end,
          },
        },
      },
    },
  },
}
