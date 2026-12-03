local badges = {}

local function wanted(win)
  if not vim.api.nvim_win_is_valid(win) then
    return false
  end
  if vim.api.nvim_win_get_config(win).relative ~= '' then
    return false
  end
  return vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ''
end

local function label(win)
  local buf = vim.api.nvim_win_get_buf(win)
  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':t')
  if name == '' then
    name = '[No Name]'
  end
  if vim.bo[buf].modified then
    name = name .. ' ●'
  end
  return ' ' .. name .. ' '
end

local function close(win)
  local badge = badges[win]
  badges[win] = nil
  if badge and vim.api.nvim_win_is_valid(badge.win) then
    vim.api.nvim_win_close(badge.win, true)
  end
end

local function render(win, current)
  local text = label(win)
  local config = {
    relative = 'win',
    win = win,
    anchor = 'NE',
    row = 0,
    col = vim.api.nvim_win_get_width(win),
    width = vim.fn.strdisplaywidth(text),
    height = 1,
    focusable = false,
    zindex = 10,
  }
  local badge = badges[win]
  if badge and vim.api.nvim_win_is_valid(badge.win) then
    vim.api.nvim_win_set_config(badge.win, config)
  else
    local buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = 'wipe'
    config.style = 'minimal'
    config.noautocmd = true
    badge = { win = vim.api.nvim_open_win(buf, false, config), buf = buf }
    badges[win] = badge
  end
  if badge.text ~= text then
    vim.api.nvim_buf_set_lines(badge.buf, 0, -1, false, { text })
    badge.text = text
  end
  local group = win == current and 'WindowBadge' or 'WindowBadgeNC'
  vim.wo[badge.win].winhighlight = 'Normal:' .. group
end

local function refresh()
  local current = vim.api.nvim_get_current_win()
  local visible = {}
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if wanted(win) then
      visible[win] = true
      render(win, current)
    end
  end
  for win in pairs(badges) do
    if not visible[win] then
      close(win)
    end
  end
end

vim.api.nvim_create_autocmd({
  'BufWinEnter',
  'WinEnter',
  'WinClosed',
  'WinResized',
  'VimResized',
  'TabEnter',
  'TermOpen',
  'BufModifiedSet',
  'BufFilePost',
}, {
  group = vim.api.nvim_create_augroup('WindowBadge', { clear = true }),
  callback = function()
    vim.schedule(refresh)
  end,
})
