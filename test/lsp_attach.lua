-- Exits non-zero unless every language server named in $EXPECT attaches to the current buffer.
local want = vim.split(vim.env.EXPECT, ',')

local function ready(name)
  local client = vim.lsp.get_clients({ bufnr = 0, name = name })[1]
  return client ~= nil and client.initialized
end

local ok = vim.wait(180000, function()
  return vim.iter(want):all(ready)
end, 500)

local got = vim.tbl_map(function(c)
  return c.name
end, vim.lsp.get_clients { bufnr = 0 })
io.stdout:write(
  string.format('%s: want %s, got %s\n', vim.fn.expand '%', vim.env.EXPECT, table.concat(got, ',')),
  ok and '' or 'FAILED\n'
)
vim.cmd(ok and 'qa!' or 'cq!')
