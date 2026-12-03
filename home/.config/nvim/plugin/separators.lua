vim.opt.statusline = '%='
vim.opt.fillchars = {
  stl = ' ',
  stlnc = ' ',
  vert = '┃',
  horiz = '━',
  horizup = '┻',
  horizdown = '┳',
  vertleft = '┫',
  vertright = '┣',
  verthoriz = '╋',
}

local function stacked(layout)
  if layout[1] == 'col' then
    return true
  end
  if layout[1] == 'row' then
    for _, child in ipairs(layout[2]) do
      if stacked(child) then
        return true
      end
    end
  end
  return false
end

local function refresh()
  vim.o.laststatus = stacked(vim.fn.winlayout()) and 3 or 0
end

refresh()

vim.api.nvim_create_autocmd({ 'WinNew', 'WinClosed', 'TabEnter', 'VimEnter' }, {
  group = vim.api.nvim_create_augroup('WindowSeparators', { clear = true }),
  callback = function()
    vim.schedule(refresh)
  end,
})
