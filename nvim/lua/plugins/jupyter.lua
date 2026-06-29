-- Jupyter notebook (.ipynb) support.
--
--   jupytext.nvim : opens .ipynb as markdown (via the `jupytext` CLI) and writes it back as .ipynb
--   molten-nvim   : runs code against a Jupyter kernel, shows output (images via snacks.image)
--   quarto-nvim   : cell runner + LSP (pyright, via otter.nvim) inside the markdown code cells
--
-- Python deps live in a dedicated venv, see `venv` below. Set it up with:
--   python3.13 -m venv ~/.local/share/nvim/jupyter-venv
--   ~/.local/share/nvim/jupyter-venv/bin/pip install pynvim jupyter_client ipykernel jupytext nbformat cairosvg pnglatex plotly kaleido pyperclip
--   ~/.local/share/nvim/jupyter-venv/bin/python -m ipykernel install --user --name python3
--   ln -sf ~/.local/share/nvim/jupyter-venv/bin/jupytext ~/.local/bin/jupytext
--   nvim +UpdateRemotePlugins +qa

local venv = vim.fn.stdpath 'data' .. '/jupyter-venv'
if vim.fn.executable(venv .. '/bin/python') == 1 then
  vim.g.python3_host_prog = venv .. '/bin/python'
end

--- Init a kernel for a notebook (from its metadata, or the active venv) and import its saved outputs.
local function init_notebook(e)
  vim.schedule(function()
    local kernels = vim.fn.MoltenAvailableKernels()
    local ok, kernel = pcall(function()
      local f = assert(io.open(e.file, 'r'))
      local metadata = vim.json.decode(f:read 'a').metadata
      f:close()
      return metadata.kernelspec.name
    end)
    if not ok or not vim.tbl_contains(kernels, kernel) then
      kernel = nil
      local env = os.getenv 'VIRTUAL_ENV' or os.getenv 'CONDA_PREFIX'
      if env then
        kernel = env:match '/.+/(.+)'
      end
    end
    if kernel and vim.tbl_contains(kernels, kernel) then
      vim.cmd(('MoltenInit %s'):format(kernel))
    end
    pcall(vim.cmd --[[@as function]], 'MoltenImportOutput')
  end)
end

--- Buffer-local keymaps for notebook buffers.
local function notebook_keymaps(buf)
  local runner = require 'quarto.runner'
  local map = function(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = 'Jupyter: ' .. desc })
  end
  map('n', '<leader>jr', runner.run_cell, 'run cell')
  map('n', '<leader>ja', runner.run_above, 'run cell and above')
  map('n', '<leader>jA', runner.run_all, 'run all cells')
  map('n', '<leader>jl', runner.run_line, 'run line')
  map('v', '<leader>jr', runner.run_range, 'run selection')
  map('n', '<leader>ji', '<cmd>MoltenInit<cr>', 'init kernel')
  map('n', '<leader>jR', '<cmd>MoltenRestart!<cr>', 'restart kernel')
  map('n', '<leader>jx', '<cmd>MoltenInterrupt<cr>', 'interrupt kernel')
  map('n', '<leader>jo', '<cmd>noautocmd MoltenEnterOutput<cr>', 'enter output window')
  map('n', '<leader>jh', '<cmd>MoltenHideOutput<cr>', 'hide output')
  map('n', '<leader>jd', '<cmd>MoltenDelete<cr>', 'delete cell output')
  map('n', '<leader>jb', '<cmd>MoltenOpenInBrowser<cr>', 'open output in browser')
  map('n', ']j', function()
    vim.fn.search('^```{\\?\\w', 'W')
  end, 'next cell')
  map('n', '[j', function()
    vim.fn.search('^```{\\?\\w', 'bW')
  end, 'previous cell')
end

---@type LazySpec[]
return {
  {
    'GCBallesteros/jupytext.nvim',
    lazy = false, -- must be loaded before an .ipynb is read
    opts = {
      style = 'markdown',
      output_extension = 'md',
      force_ft = 'markdown',
    },
  },
  {
    'benlubas/molten-nvim',
    version = '^1.0.0',
    lazy = false,
    build = ':UpdateRemotePlugins',
    dependencies = { 'folke/snacks.nvim' },
    init = function()
      vim.g.molten_image_provider = 'snacks.nvim'
      vim.g.molten_output_win_max_height = 20
      vim.g.molten_auto_open_output = false
      vim.g.molten_wrap_output = true
      vim.g.molten_virt_text_output = true
      vim.g.molten_virt_lines_off_by_1 = true

      local group = vim.api.nvim_create_augroup('jupyter-notebook', { clear = true })

      vim.api.nvim_create_autocmd('BufAdd', { group = group, pattern = '*.ipynb', callback = init_notebook })
      -- BufAdd doesn't fire for files passed on the command line (`nvim foo.ipynb`)
      vim.api.nvim_create_autocmd('BufEnter', {
        group = group,
        pattern = '*.ipynb',
        callback = function(e)
          if vim.v.vim_did_enter ~= 1 then
            init_notebook(e)
          end
        end,
      })

      vim.api.nvim_create_autocmd('BufEnter', {
        group = group,
        pattern = '*.ipynb',
        callback = function(e)
          if vim.b[e.buf].jupyter_activated then
            return
          end
          vim.b[e.buf].jupyter_activated = true
          require('quarto').activate()
          notebook_keymaps(e.buf)
        end,
      })

      -- Write kernel outputs back into the .ipynb on save
      vim.api.nvim_create_autocmd('BufWritePost', {
        group = group,
        pattern = '*.ipynb',
        callback = function()
          if require('molten.status').initialized() == 'Molten' then
            vim.cmd 'MoltenExportOutput!'
          end
        end,
      })
    end,
  },
  {
    'quarto-dev/quarto-nvim',
    ft = { 'quarto', 'markdown' },
    dependencies = { 'jmbuhr/otter.nvim', 'nvim-treesitter/nvim-treesitter' },
    opts = {
      lspFeatures = {
        enabled = true,
        languages = { 'python' },
        chunks = 'all',
        diagnostics = { enabled = true, triggers = { 'BufWritePost' } },
        completion = { enabled = true },
      },
      codeRunner = {
        enabled = true,
        default_method = 'molten',
      },
    },
  },
}
