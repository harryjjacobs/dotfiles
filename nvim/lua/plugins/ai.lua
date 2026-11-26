vim.pack.add { 'https://github.com/zbirenbaum/copilot.lua' }

require('copilot').setup {
  panel = { enabled = false },
  suggestion = {
    auto_trigger = true,
    hide_during_completion = true,
    -- Tab is mapped in completion.lua.
    keymap = { accept = false },
  },
}
