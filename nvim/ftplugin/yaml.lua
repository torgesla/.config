-- Jump to the next/previous visible line outside closed folds.
local function navigate_fold(direction)
  local view = vim.fn.winsaveview()
  local lnum = view.lnum
  local new_lnum = lnum
  local open = true

  while lnum == new_lnum or open do
    vim.cmd('normal! ' .. direction)
    new_lnum = vim.fn.line '.'
    open = vim.fn.foldclosed(new_lnum) < 0
  end

  if open then
    vim.fn.winrestview(view)
  end
end

vim.opt_local.cursorcolumn = true -- Highlight the current column
vim.opt_local.softtabstop = 2
vim.opt_local.foldmethod = 'indent'
vim.opt_local.foldlevel = 99

vim.keymap.set('n', 'zj', function()
  navigate_fold 'j'
end, { buffer = true, silent = true })
vim.keymap.set('n', 'zk', function()
  navigate_fold 'k'
end, { buffer = true, silent = true })
