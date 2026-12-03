if vim.b.did_ftplugin then
  return
end
vim.b.did_ftplugin = true

local things = require('things')
local buf = vim.api.nvim_get_current_buf()

vim.bo.expandtab = true
vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.comments = 'b:-'
vim.bo.formatoptions = vim.bo.formatoptions .. 'ro'

vim.keymap.set('n', '*', function()
  things.toggle_star(buf, vim.api.nvim_win_get_cursor(0)[1] - 1)
end, { buffer = buf, desc = 'Toggle star' })

vim.api.nvim_create_autocmd({ 'InsertLeave', 'TextChanged' }, {
  group = vim.api.nvim_create_augroup('things.' .. buf, { clear = true }),
  buffer = buf,
  callback = function()
    things.reconcile(buf)
  end,
})
