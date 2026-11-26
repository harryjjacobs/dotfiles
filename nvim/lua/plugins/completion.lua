vim.pack.add { { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range '1.*' } }

require('blink.cmp').setup {
  keymap = {
    preset = 'enter',
    -- Tab accepts an AI suggestion when one is shown.
    ['<Tab>'] = {
      function()
        local ai = package.loaded['copilot.suggestion']
        if ai and ai.is_visible() then
          vim.schedule(ai.accept)
          return true
        end
      end,
      'snippet_forward',
      'fallback',
    },
  },
  completion = { documentation = { auto_show = true, auto_show_delay_ms = 300 } },
  sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
  fuzzy = { implementation = 'prefer_rust' },
  signature = { enabled = true },
}
