vim.pack.add {
  'https://github.com/lewis6991/gitsigns.nvim',
  { src = 'https://github.com/esmuellert/codediff.nvim', version = vim.version.range '4.*' },
}

local gitsigns = require 'gitsigns'
gitsigns.setup {
  on_attach = function(buf)
    local function map(mode, keys, fn, desc)
      vim.keymap.set(mode, keys, fn, { buffer = buf, desc = desc })
    end
    map('n', ']c', function()
      if vim.wo.diff then
        return vim.cmd.normal { ']c', bang = true }
      end
      gitsigns.nav_hunk 'next'
    end, 'Next change')
    map('n', '[c', function()
      if vim.wo.diff then
        return vim.cmd.normal { '[c', bang = true }
      end
      gitsigns.nav_hunk 'prev'
    end, 'Previous change')
    map('n', '<leader>hs', gitsigns.stage_hunk, 'Stage hunk')
    map('n', '<leader>hr', gitsigns.reset_hunk, 'Reset hunk')
    map('v', '<leader>hs', function()
      gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, 'Stage lines')
    map('v', '<leader>hr', function()
      gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, 'Reset lines')
    map('n', '<leader>hS', gitsigns.stage_buffer, 'Stage file')
    map('n', '<leader>hR', gitsigns.reset_buffer, 'Reset file')
    map('n', '<leader>hp', gitsigns.preview_hunk_inline, 'Preview hunk')
    map('n', '<leader>hb', function()
      gitsigns.blame_line { full = true }
    end, 'Blame line')
    map('n', '<leader>tb', gitsigns.toggle_current_line_blame, 'Line blame')
  end,
}

require('codediff').setup { explorer = { view_mode = 'tree' } }

local map = vim.keymap.set
map('n', '<leader>gd', '<cmd>CodeDiff<CR>', { desc = 'Review changes' })
map('n', '<leader>gs', '<cmd>CodeDiff --staged<CR>', { desc = 'Review staged changes' })
map('n', '<leader>gh', '<cmd>CodeDiff history %<CR>', { desc = 'File history' })
map('n', '<leader>gH', '<cmd>CodeDiff history<CR>', { desc = 'Repo history' })
map('n', '<leader>gg', function()
  vim.cmd.tabnew()
  local buf = vim.api.nvim_get_current_buf()
  vim.fn.jobstart({ 'lazygit' }, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
      end)
    end,
  })
  vim.cmd.startinsert()
end, { desc = 'Lazygit' })
