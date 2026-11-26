local group = vim.api.nvim_create_augroup('config', { clear = true })

vim.api.nvim_create_autocmd('TextYankPost', {
  group = group,
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Reload files changed outside nvim, such as by an agent in another pane.
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'TermLeave' }, {
  group = group,
  callback = function()
    if vim.fn.mode() ~= 'c' then
      vim.cmd.checktime()
    end
  end,
})
-- Focus events don't fire while nvim keeps focus, so also poll.
vim.uv.new_timer():start(
  2000,
  2000,
  vim.schedule_wrap(function()
    if vim.fn.mode() ~= 'c' and vim.fn.getcmdwintype() == '' then
      vim.cmd.checktime()
    end
  end)
)
