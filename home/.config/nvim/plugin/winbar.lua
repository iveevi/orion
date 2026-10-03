function _G.venus_winbar()
  local name = vim.fn.expand('%:t')
  if name == '' then
    name = '[No Name]'
  end
  if vim.bo.modified then
    name = name .. ' ●'
  end
  local focused = vim.g.actual_curwin == tostring(vim.api.nvim_get_current_win())
  local group = focused and 'VenusWinbar' or 'VenusWinbarNC'
  return '%=%#' .. group .. '# ' .. name .. ' '
end

local expression = '%{%v:lua.venus_winbar()%}'

local function refresh(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local floating = vim.api.nvim_win_get_config(win).relative ~= ''
  local plain = vim.bo[buf].buftype == '' and not floating
  vim.api.nvim_set_option_value('winbar', plain and expression or '', { scope = 'local', win = win })
end

vim.api.nvim_create_autocmd({ 'BufWinEnter', 'TermOpen', 'FileType', 'WinNew' }, {
  group = vim.api.nvim_create_augroup('VenusWinbar', { clear = true }),
  callback = function()
    refresh(vim.api.nvim_get_current_win())
  end,
})
