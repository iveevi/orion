vim.filetype.add({
  extension = {
    things = 'things',
  },
})

local group = vim.api.nvim_create_augroup('things', { clear = true })

vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufNewFile' }, {
  group = group,
  pattern = '*.things',
  callback = function(args)
    require('things').load(args.buf)
  end,
})

vim.api.nvim_create_autocmd('BufWriteCmd', {
  group = group,
  pattern = '*.things',
  nested = true,
  callback = function(args)
    vim.api.nvim_exec_autocmds('BufWritePre', { buffer = args.buf, modeline = false })
    if require('things').write(args.buf, args.file) then
      vim.api.nvim_exec_autocmds('BufWritePost', { buffer = args.buf, modeline = false })
    end
  end,
})
