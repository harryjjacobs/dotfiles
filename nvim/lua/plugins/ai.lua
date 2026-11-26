vim.pack.add { { src = 'https://github.com/coder/claudecode.nvim', version = vim.version.range '*' } }

-- Run `claude` in another pane. It finds this nvim (or use /ide), sees the open file and selection, and shows its edits
-- here as diffs.
require('claudecode').setup { terminal = { provider = 'none' }, log_level = 'warn' }
local map = vim.keymap.set
map('n', '<leader>ab', '<cmd>ClaudeCodeAdd %<CR>', { desc = 'Add file to Claude' })
map('v', '<leader>as', '<cmd>ClaudeCodeSend<CR>', { desc = 'Send selection to Claude' })
map('n', '<leader>aa', '<cmd>ClaudeCodeDiffAccept<CR>', { desc = 'Accept Claude diff' })
map('n', '<leader>ad', '<cmd>ClaudeCodeDiffDeny<CR>', { desc = 'Reject Claude diff' })
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'neo-tree',
  callback = function(ev)
    map('n', '<leader>as', '<cmd>ClaudeCodeTreeAdd<CR>', { buffer = ev.buf, desc = 'Add file to Claude' })
  end,
})
