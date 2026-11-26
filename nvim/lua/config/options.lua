vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = true

vim.o.number = true
vim.o.mouse = 'a'
vim.o.showmode = false
vim.o.breakindent = true
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.signcolumn = 'yes'
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.o.inccommand = 'split'
vim.o.cursorline = true
vim.o.scrolloff = 10
vim.o.confirm = true
vim.o.autoread = true

-- Project .nvim.lua files; each must be approved once with :trust.
vim.o.exrc = true

-- Use OSC 52 only when no clipboard tool exists (e.g. over SSH or in a bare container).
if vim.fn.executable 'xclip' == 0 and vim.fn.executable 'xsel' == 0 and vim.fn.executable 'wl-copy' == 0 then
  vim.g.clipboard = 'osc52'
end
vim.schedule(function()
  vim.o.clipboard = 'unnamedplus'
end)

-- Let :! use the dotfiles' bash aliases.
local aliases = vim.fs.normalize(vim.fn.resolve(vim.fn.stdpath 'config') .. '/../shell/bash_aliases')
local shell = vim.fs.basename(vim.o.shell)
-- Containers often leave $SHELL unset, so nvim falls back to sh.
if (shell == 'bash' or shell == 'sh') and vim.fn.executable 'bash' == 1 and vim.uv.fs_stat(aliases) then
  vim.o.shell = 'env BASH_ENV=' .. aliases .. ' bash'
end
