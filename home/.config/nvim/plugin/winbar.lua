function _G.venus_winbar()
  if vim.bo.buftype ~= '' then
    return ''
  end
  local name = vim.fn.expand('%:t')
  if name == '' then
    name = '[No Name]'
  end
  if vim.bo.modified then
    name = name .. ' ●'
  end
  return '%#Normal#%=%* ' .. name .. ' '
end

vim.o.winbar = '%{%v:lua.venus_winbar()%}'
