-- Build steps for plugins that need one after install or update.
vim.api.nvim_create_autocmd('PackChanged', {
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if kind ~= 'install' and kind ~= 'update' then
      return
    end
    if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
      vim.system({ 'make' }, { cwd = ev.data.path }):wait()
    elseif name == 'nvim-treesitter' then
      if not ev.data.active then
        vim.cmd.packadd 'nvim-treesitter'
      end
      vim.cmd 'TSUpdate'
    end
  end,
})

-- Each plugin file may return { tools = { ... } }: the Mason packages it needs.
local tools = {}
for _, name in ipairs { 'ui', 'treesitter', 'picker', 'lsp', 'completion', 'format', 'git', 'explorer', 'ai', 'debug' } do
  local mod = require('plugins.' .. name)
  if type(mod) == 'table' and mod.tools then
    vim.list_extend(tools, mod.tools)
  end
end
require('mason-tool-installer').setup { ensure_installed = tools }
