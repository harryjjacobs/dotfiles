vim.pack.add {
  'https://github.com/folke/tokyonight.nvim',
  'https://github.com/nvim-mini/mini.nvim',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/NMAC427/guess-indent.nvim',
}

require('tokyonight').setup { styles = { comments = { italic = false } } }
vim.cmd.colorscheme 'tokyonight-night'

require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
local statusline = require 'mini.statusline'
statusline.setup()
statusline.section_location = function()
  return '%2l:%-2v'
end

-- Open files as tabs across the top.
require('mini.tabline').setup()
require('mini.bufremove').setup()
-- mini.tabline has no option for this, so replace its click handler: middle click closes the buffer.
vim.cmd [[
  function! MiniTablineSwitchBuffer(buf_id, clicks, button, mod)
    if a:button ==# 'm'
      call v:lua.MiniBufremove.delete(a:buf_id)
    else
      execute 'buffer' a:buf_id
    endif
  endfunction
]]
vim.keymap.set('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
vim.keymap.set('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<leader>bd', function()
  MiniBufremove.delete()
end, { desc = 'Close buffer' })
vim.keymap.set('n', '<leader>bo', function()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= vim.api.nvim_get_current_buf() and vim.bo[buf].buflisted then
      MiniBufremove.delete(buf)
    end
  end
end, { desc = 'Close other buffers' })

require('guess-indent').setup {}

require('which-key').setup {
  delay = 0,
  spec = {
    { '<leader>s', group = 'Search', mode = { 'n', 'v' } },
    { '<leader>b', group = 'Buffer' },
    { '<leader>g', group = 'Git' },
    { '<leader>h', group = 'Git hunk', mode = { 'n', 'v' } },
    { '<leader>d', group = 'Debug' },
    { '<leader>t', group = 'Toggle' },
    { '<leader>a', group = 'AI', mode = { 'n', 'v' } },
    { 'gr', group = 'LSP' },
  },
}
