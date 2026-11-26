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

-- One session per directory. It is saved on exit and restored when nvim starts without files.
vim.o.sessionoptions = 'buffers,curdir,folds,help,tabpages,winsize'
local session_dir = vim.fn.stdpath 'state' .. '/sessions'
local function session_file()
  return session_dir .. '/' .. (vim.fn.getcwd():gsub('/', '%%')) .. '.vim'
end
local function has_ui()
  return #vim.api.nvim_list_uis() > 0
end

vim.api.nvim_create_autocmd('VimLeavePre', {
  group = group,
  callback = function()
    if not has_ui() then
      return
    end
    -- Side panels (file tree, diff view, debugger) don't restore well.
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.bo[vim.api.nvim_win_get_buf(win)].buftype ~= '' then
        pcall(vim.api.nvim_win_close, win, true)
      end
    end
    local has_file = vim.iter(vim.api.nvim_list_bufs()):any(function(buf)
      return vim.bo[buf].buflisted and vim.bo[buf].buftype == '' and vim.api.nvim_buf_get_name(buf) ~= ''
    end)
    if not has_file then
      return
    end
    vim.fn.mkdir(session_dir, 'p')
    vim.cmd('mksession! ' .. vim.fn.fnameescape(session_file()))
  end,
})

vim.api.nvim_create_autocmd('StdinReadPre', {
  group = group,
  callback = function()
    vim.g.started_with_stdin = true
  end,
})
vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  nested = true,
  callback = function()
    if not has_ui() or vim.fn.argc() > 0 or vim.g.started_with_stdin then
      return
    end
    local file = session_file()
    if vim.fn.filereadable(file) == 1 then
      vim.cmd('silent! source ' .. vim.fn.fnameescape(file))
    end
  end,
})
