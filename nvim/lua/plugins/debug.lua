vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/rcarriga/nvim-dap-ui',
  'https://github.com/nvim-neotest/nvim-nio',
  'https://github.com/jay-babu/mason-nvim-dap.nvim',
}

local dap, dapui = require 'dap', require 'dapui'

-- Sets up adapters for the installed tools: codelldb (Rust, C++) and debugpy (Python).
require('mason-nvim-dap').setup { handlers = {} }
dapui.setup {}

dap.listeners.after.event_initialized.dapui = dapui.open
dap.listeners.before.event_terminated.dapui = dapui.close
dap.listeners.before.event_exited.dapui = dapui.close

local map = vim.keymap.set
map('n', '<F5>', dap.continue, { desc = 'Debug: start/continue' })
map('n', '<F10>', dap.step_over, { desc = 'Debug: step over' })
map('n', '<leader>db', dap.toggle_breakpoint, { desc = 'Breakpoint' })
map('n', '<leader>dB', function()
  dap.set_breakpoint(vim.fn.input 'Condition: ')
end, { desc = 'Conditional breakpoint' })
map('n', '<leader>dc', dap.continue, { desc = 'Start/continue' })
map('n', '<leader>dn', dap.step_over, { desc = 'Step over' })
map('n', '<leader>di', dap.step_into, { desc = 'Step into' })
map('n', '<leader>do', dap.step_out, { desc = 'Step out' })
map('n', '<leader>dq', dap.terminate, { desc = 'Stop' })
map('n', '<leader>du', dapui.toggle, { desc = 'Debug UI' })

return { tools = { 'codelldb', 'debugpy' } }
