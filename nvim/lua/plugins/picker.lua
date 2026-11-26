local plugins = {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/nvim-telescope/telescope.nvim',
  'https://github.com/nvim-telescope/telescope-ui-select.nvim',
}
if vim.fn.executable 'make' == 1 then
  table.insert(plugins, 'https://github.com/nvim-telescope/telescope-fzf-native.nvim')
end
vim.pack.add(plugins)

local telescope = require 'telescope'
telescope.setup { extensions = { ['ui-select'] = { require('telescope.themes').get_dropdown() } } }
pcall(telescope.load_extension, 'fzf')
pcall(telescope.load_extension, 'ui-select')

local builtin = require 'telescope.builtin'
local map = vim.keymap.set
map('n', '<C-p>', builtin.find_files, { desc = 'Find files' })
map('n', '<leader>sf', builtin.find_files, { desc = 'Files' })
map('n', '<leader>sg', builtin.live_grep, { desc = 'Grep' })
map({ 'n', 'v' }, '<leader>sw', builtin.grep_string, { desc = 'Current word' })
map('n', '<leader>sh', builtin.help_tags, { desc = 'Help' })
map('n', '<leader>sk', builtin.keymaps, { desc = 'Keymaps' })
map('n', '<leader>sd', builtin.diagnostics, { desc = 'Diagnostics' })
map('n', '<leader>sr', builtin.resume, { desc = 'Resume last search' })
map('n', '<leader>s.', builtin.oldfiles, { desc = 'Recent files' })
map('n', '<leader>sc', builtin.commands, { desc = 'Commands' })
map('n', '<leader>sn', function()
  builtin.find_files { cwd = vim.fn.stdpath 'config', follow = true }
end, { desc = 'Neovim config' })
map('n', '<leader><leader>', builtin.buffers, { desc = 'Open buffers' })
map('n', '<leader>/', builtin.current_buffer_fuzzy_find, { desc = 'Search in buffer' })

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local function lmap(keys, fn, desc)
      map('n', keys, fn, { buffer = ev.buf, desc = desc })
    end
    lmap('grd', builtin.lsp_definitions, 'Definition')
    lmap('gd', builtin.lsp_definitions, 'Definition')
    lmap('grr', builtin.lsp_references, 'References')
    lmap('gri', builtin.lsp_implementations, 'Implementation')
    lmap('grt', builtin.lsp_type_definitions, 'Type definition')
    lmap('gO', builtin.lsp_document_symbols, 'Document symbols')
    lmap('gW', builtin.lsp_dynamic_workspace_symbols, 'Workspace symbols')
  end,
})
