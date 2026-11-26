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

require('guess-indent').setup {}

require('which-key').setup {
  delay = 0,
  spec = {
    { '<leader>s', group = 'Search', mode = { 'n', 'v' } },
    { '<leader>g', group = 'Git' },
    { '<leader>h', group = 'Git hunk', mode = { 'n', 'v' } },
    { '<leader>d', group = 'Debug' },
    { '<leader>t', group = 'Toggle' },
    { 'gr', group = 'LSP' },
  },
}
