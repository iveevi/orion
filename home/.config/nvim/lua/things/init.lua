local M = {}

local namespace = vim.api.nvim_create_namespace('things')
local tag_pattern = '%s+·([%w%-]+)%s*$'
local states = {}

local function state(buf)
  states[buf] = states[buf] or { dates = {}, texts = {}, pool = {} }
  return states[buf]
end

local function label(date)
  if date == 'undated' then
    return nil
  end
  local year, month, day = date:match('^(%d+)-(%d+)-(%d+)$')
  if not year then
    return { { date, 'Comment' } }
  end
  local time = os.time({ year = tonumber(year), month = tonumber(month), day = tonumber(day), hour = 12 })
  local format = year == os.date('%Y') and '%d %b' or '%d %b %Y'
  return { { os.date(format, time), 'Comment' } }
end

local function attach(buf, row, date)
  local id = vim.api.nvim_buf_set_extmark(buf, namespace, row, 0, {
    virt_text = label(date),
    virt_text_pos = 'right_align',
    invalidate = true,
    undo_restore = true,
  })
  state(buf).dates[id] = date
  return id
end

local function retire(buf, id)
  local s = state(buf)
  if s.texts[id] then
    s.pool[s.texts[id]] = s.dates[id]
  end
  s.texts[id] = nil
end

local function dates_by_row(buf)
  local s = state(buf)
  local rows = {}
  for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(buf, namespace, 0, -1, { details = true })) do
    local id, row, details = mark[1], mark[2], mark[4]
    if details.invalid then
      retire(buf, id)
    elseif rows[row] == nil then
      rows[row] = id
    else
      local kept = rows[row]
      if s.dates[id] < s.dates[kept] then
        kept, id = id, kept
        rows[row] = kept
      end
      retire(buf, id)
      s.dates[id] = nil
      vim.api.nvim_buf_del_extmark(buf, namespace, id)
    end
  end
  return rows
end

function M.reconcile(buf)
  local s = state(buf)
  local rows = dates_by_row(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local today = os.date('%Y-%m-%d')
  for index, line in ipairs(lines) do
    local row = index - 1
    local id = rows[row]
    if line:match('^%s*$') then
      if id then
        retire(buf, id)
        s.dates[id] = nil
        vim.api.nvim_buf_del_extmark(buf, namespace, id)
      end
    else
      if not id then
        local date = s.pool[line] or today
        s.pool[line] = nil
        id = attach(buf, row, date)
      end
      s.texts[id] = line
    end
  end
end

function M.load(buf)
  vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
  states[buf] = nil
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local dates = {}
  for index, line in ipairs(lines) do
    local date = line:match(tag_pattern)
    if date then
      dates[index] = date
      lines[index] = line:gsub(tag_pattern, '')
    end
  end
  local levels = vim.bo[buf].undolevels
  vim.bo[buf].undolevels = -1
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].undolevels = levels
  for index, date in pairs(dates) do
    attach(buf, index - 1, date)
  end
  M.reconcile(buf)
  vim.bo[buf].modified = false
  vim.api.nvim_exec_autocmds('BufModifiedSet', { buffer = buf, modeline = false })
end

function M.write(buf, path)
  M.reconcile(buf)
  local s = state(buf)
  local rows = dates_by_row(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  for index, line in ipairs(lines) do
    local id = rows[index - 1]
    if id then
      lines[index] = line .. '  ·' .. s.dates[id]
    end
  end
  if vim.fn.writefile(lines, path) ~= 0 then
    vim.notify('things: failed to write ' .. path, vim.log.levels.ERROR)
    return false
  end
  if vim.fn.fnamemodify(path, ':p') == vim.api.nvim_buf_get_name(buf) then
    vim.bo[buf].modified = false
    vim.api.nvim_exec_autocmds('BufModifiedSet', { buffer = buf, modeline = false })
  end
  return true
end

function M.toggle_star(buf, row)
  local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
  local indent = line:match('^(%s*)★')
  local replacement = '-'
  local width = #'★'
  if not indent then
    indent = line:match('^(%s*)%-')
    replacement = '★'
    width = 1
  end
  if not indent then
    return
  end
  vim.api.nvim_buf_set_text(buf, row, #indent, row, #indent + width, { replacement })
end

return M
