---@module 'lazy.core.spec'
---@type LazySpec[]
return {
  { -- Git plugin
    'tpope/vim-fugitive',
    keys = {
      { '<leader>gb', '<cmd>Git blame<cr>', desc = 'Git blame' },
    },
  },
}
