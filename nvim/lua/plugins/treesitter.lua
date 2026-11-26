vim.pack.add { { src = 'https://github.com/nvim-treesitter/nvim-treesitter', version = 'main' } }

local ts = require 'nvim-treesitter'
local install = ts.install {
  'bash',
  'c',
  'cpp',
  'cmake',
  'diff',
  'json',
  'lua',
  'luadoc',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'rust',
  'toml',
  'vim',
  'vimdoc',
  'yaml',
}

local function attach(buf, lang)
  if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(lang) then
    return
  end
  vim.treesitter.start(buf, lang)
  if vim.treesitter.query.get(lang, 'indents') then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local available = ts.get_available()
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args)
    local lang = vim.treesitter.language.get_lang(args.match)
    if not lang then
      return
    end
    if vim.tbl_contains(ts.get_installed 'parsers', lang) or not vim.tbl_contains(available, lang) then
      attach(args.buf, lang)
    else
      ts.install(lang):await(function()
        attach(args.buf, lang)
      end)
    end
  end,
})

-- install.sh waits on this so parsers are ready after setup.
return { install = install }
