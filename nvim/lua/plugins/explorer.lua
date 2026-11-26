vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '3.*' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}

require('neo-tree').setup {
  close_if_last_window = true,
  -- Keep Space as the leader key inside the tree.
  window = { mappings = { ['<space>'] = 'none' } },
  filesystem = {
    follow_current_file = { enabled = true },
    use_libuv_file_watcher = true,
    filtered_items = { visible = true },
    window = { mappings = { ['\\'] = 'close_window' } },
  },
}

vim.keymap.set('n', '\\', '<cmd>Neotree reveal<CR>', { desc = 'File tree' })
vim.keymap.set('n', '<leader>e', '<cmd>Neotree toggle<CR>', { desc = 'File tree' })
vim.keymap.set('n', '<leader>ge', '<cmd>Neotree git_status<CR>', { desc = 'Changed files tree' })
