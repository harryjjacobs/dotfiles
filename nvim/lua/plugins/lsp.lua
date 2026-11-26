vim.pack.add {
  'https://github.com/j-hui/fidget.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
  'https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim',
}

require('fidget').setup {}
require('mason').setup {}

-- Added after Mason so the project's own Python tools win.
local venv = vim.fs.find('.venv', { upward = true, type = 'directory', path = vim.fn.getcwd() })[1]
if venv then
  vim.env.VIRTUAL_ENV = venv
  vim.env.PATH = venv .. '/bin:' .. vim.env.PATH
end

-- Match the project's type checker when it ships pyright.
local python = vim.fn.executable 'pyright-langserver' == 1 and 'pyright' or 'basedpyright'

local servers = {
  rust_analyzer = {
    settings = {
      ['rust-analyzer'] = {
        -- Check only the edited crate on save; whole-workspace checks are slow in large workspaces.
        check = { command = 'clippy', workspace = false },
      },
    },
  },
  clangd = { cmd = { 'clangd', '--background-index', '--clang-tidy', '--header-insertion=never' } },
  ruff = {},
  [python] = {},
  lua_ls = {
    settings = {
      Lua = {
        runtime = { version = 'LuaJIT' },
        workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
        format = { enable = false },
      },
    },
  },
}

local tools = { 'stylua' }
for name in pairs(servers) do
  if name ~= 'pyright' then
    table.insert(tools, name)
  end
end
require('mason-lspconfig').setup { automatic_enable = false }

for name, config in pairs(servers) do
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    vim.keymap.set('n', 'grD', vim.lsp.buf.declaration, { buffer = ev.buf, desc = 'Declaration' })
    if client and client:supports_method('textDocument/inlayHint', ev.buf) then
      vim.keymap.set('n', '<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = ev.buf })
      end, { buffer = ev.buf, desc = 'Inlay hints' })
    end
  end,
})

return { tools = tools }
