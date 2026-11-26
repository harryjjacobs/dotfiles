vim.pack.add { 'https://github.com/stevearc/conform.nvim' }

require('conform').setup {
  notify_on_error = false,
  format_on_save = { timeout_ms = 1000, lsp_format = 'fallback' },
  formatters_by_ft = {
    rust = { 'rustfmt' },
    python = { 'ruff_format' },
    lua = { 'stylua' },
    -- clangd's built-in formatter may not match the project's clang-format version.
    c = { 'clang_format', lsp_format = 'never' },
    cpp = { 'clang_format', lsp_format = 'never' },
  },
}

vim.keymap.set({ 'n', 'v' }, '<leader>f', function()
  require('conform').format { async = true }
end, { desc = 'Format' })
