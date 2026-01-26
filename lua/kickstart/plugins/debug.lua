-- debug.lua
--
-- Shows how to use the DAP plugin to debug your code.
-- Configured for Python debugging with debugpy

return {
  'mfussenegger/nvim-dap',
  dependencies = {
    -- Creates a beautiful debugger UI
    'rcarriga/nvim-dap-ui',

    -- Required dependency for nvim-dap-ui
    'nvim-neotest/nvim-nio',

    -- Installs the debug adapters for you
    'mason-org/mason.nvim',
    'jay-babu/mason-nvim-dap.nvim',

    -- Python specific debug adapter
    'mfussenegger/nvim-dap-python',
  },
  keys = {
    -- Basic debugging keymaps, feel free to change to your liking!
    {
      '<F1>',
      function()
        require('dap').step_into()
      end,
      desc = 'Debug: Step Into',
    },
    {
      '<F2>',
      function()
        require('dap').step_over()
      end,
      desc = 'Debug: Step Over',
    },
    {
      '<F3>',
      function()
        require('dap').step_out()
      end,
      desc = 'Debug: Step Out',
    },
    {
      '<F4>',
      function()
        require('dap').step_back()
      end,
      desc = 'Debug: Run Last',
    },
    {
      '<F5>',
      function()
        require('dap').continue()
      end,
      desc = 'Debug: Start/Continue',
    },
    {
      '<F6>',
      function()
        require('dap').run_last()
      end,
      desc = 'Debug: Run Last',
    },
    {
      '<F9>',
      function()
        require('dap').disconnect()
      end,
      desc = 'Debug: Terminate',
    },
    {
      '<F8>',
      function()
        require('dap').terminate()
      end,
      desc = 'Debug: Terminate',
    },
    {
      '<leader>b',
      function()
        require('dap').toggle_breakpoint()
      end,
      desc = 'Debug: Toggle Breakpoint',
    },
    {
      '<leader>B',
      function()
        require('dap').set_breakpoint(vim.fn.input 'Breakpoint condition: ')
      end,
      desc = 'Debug: Set Breakpoint',
    },
    -- Toggle to see last session result. Without this, you can't see session output in case of unhandled exception.
    {
      '<F7>',
      function()
        require('dapui').toggle()
      end,
      desc = 'Debug: See last session result.',
    },
    -- Python specific
    {
      '<leader>dpm',
      function()
        require('dap-python').test_method()
      end,
      desc = 'Debug: Run Python Test Method',
    },
    {
      '<leader>dpc',
      function()
        require('dap-python').test_class()
      end,
      desc = 'Debug: Run Python Test Class',
    },
  },
  config = function()
    local dap = require 'dap'
    local dapui = require 'dapui'

    require('mason-nvim-dap').setup {
      -- Makes a best effort to setup the various debuggers with
      -- reasonable debug configurations
      automatic_installation = true,

      -- You can provide additional configuration to the handlers,
      -- see mason-nvim-dap README for more information
      handlers = {},

      ensure_installed = {
        -- Python debugger
        'debugpy',
      },
    }

    -- Dap UI setup
    -- For more information, see |:help nvim-dap-ui|
    dapui.setup {
      -- Set icons to characters that are more likely to work in every terminal.
      icons = { expanded = '▾', collapsed = '▸', current_frame = '*' },
      controls = {
        icons = {
          pause = '⏸  : F5',
          play = '▶',
          step_into = '⏎ : F1',
          step_over = '⏭  : F2',
          step_out = '⏮  : F3',
          step_back = 'Step Back : F4',
          run_last = '▶▶ : F6',
          terminate = '⏹  : F8',
          disconnect = '⏏  : F9',
        },
      },
    }

    dap.listeners.after.event_initialized['dapui_config'] = dapui.open
    dap.listeners.before.event_terminated['dapui_config'] = dapui.close
    dap.listeners.before.event_exited['dapui_config'] = dapui.close

    -- Python specific setup
    local python_utils = require 'utils.python'
    local mason_path = vim.fn.stdpath 'data' .. '/mason'

    -- Use Mason's Python to run debugpy as the adapter
    -- This is what runs the debug adapter server
    local debugpy_host_python
    if vim.fn.has 'win32' == 1 then
      debugpy_host_python = mason_path .. '/packages/debugpy/venv/Scripts/python.exe'
    else
      debugpy_host_python = mason_path .. '/packages/debugpy/venv/bin/python'
    end

    -- Check if Mason's debugpy exists, otherwise fall back to project Python
    if vim.fn.executable(debugpy_host_python) ~= 1 then
      debugpy_host_python = python_utils.get_python_path(false)
      if not debugpy_host_python then
        vim.notify('No Python found for debugger!', vim.log.levels.ERROR)
        return
      end
    end

    -- Setup dap-python with the host Python (for running debugpy adapter)
    require('dap-python').setup(debugpy_host_python)

    -- Override the resolve_python function to use YOUR project's Python
    -- This is what will actually run your code
    require('dap-python').resolve_python = function()
      local project_python = python_utils.get_python_path(false)
      vim.notify('Debug session using: ' .. (project_python or 'default'), vim.log.levels.INFO)
      return project_python
    end

    -- Custom debug configurations
    -- These override the default configurations from dap-python
    dap.configurations.python = {
      {
        -- Example 1: Launch current file
        name = 'Launch current file',
        type = 'python',
        request = 'launch',
        program = '${file}', -- This will run the current file
        pythonPath = function()
          dap.configurations.python = {
            {
              -- Example 1: Launch current file
              name = 'Launch current file',
              type = 'python',
              request = 'launch',
              program = '${file}', -- This will run the current file
              pythonPath = function()
                return python_utils.get_python_path(false)
              end,
              cwd = '${workspaceFolder}',
              console = 'integratedTerminal',
            },
            {
              -- Example 2: Launch with arguments
              name = 'Launch with arguments',
              type = 'python',
              request = 'launch',
              program = '${file}',
              args = function()
                local args = vim.fn.input 'Arguments: '
                return vim.split(args, ' ')
              end,
              pythonPath = function()
                return python_utils.get_python_path(false)
              end,
              cwd = '${workspaceFolder}',
              console = 'integratedTerminal',
            },
            {
              -- Example 3: Launch a specific module
              name = 'Python: Module',
              type = 'python',
              request = 'launch',
              module = function()
                return vim.fn.input 'Module name: '
              end,
              pythonPath = function()
                return python_utils.get_python_path(false)
              end,
              cwd = '${workspaceFolder}',
              console = 'integratedTerminal',
            },
            {
              -- Example 4: Attach to a running process
              name = 'Attach to process',
              type = 'python',
              request = 'attach',
              processId = require('dap.utils').pick_process,
              pythonPath = function()
                return python_utils.get_python_path(false)
              end,
            },
            {
              -- Example 5: Django server
              name = 'Django',
              type = 'python',
              request = 'launch',
              program = vim.fn.getcwd() .. '/manage.py',
              args = { 'runserver', '--noreload' },
              pythonPath = function()
                return python_utils.get_python_path(false)
              end,
              django = true,
              console = 'integratedTerminal',
            },
            {
              -- Example 6: Flask application
              name = 'Flask',
              type = 'python',
              request = 'launch',
              module = 'flask',
              env = {
                FLASK_APP = 'app.py',
                FLASK_DEBUG = '1',
              },
              args = { 'run', '--no-debugger', '--no-reload' },
              pythonPath = function()
                return python_utils.get_python_path(false)
              end,
              console = 'integratedTerminal',
            },
          }
          return python_utils.get_python_path(false)
        end,
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
      },
      {
        -- Example 2: Launch with arguments
        name = 'Launch with arguments',
        type = 'python',
        request = 'launch',
        program = '${file}',
        args = function()
          local args = vim.fn.input 'Arguments: '
          return vim.split(args, ' ')
        end,
        pythonPath = function()
          return python_utils.get_python_path(false)
        end,
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
      },
      {
        -- Example 3: Launch a specific module
        name = 'Python: Module',
        type = 'python',
        request = 'launch',
        module = function()
          return vim.fn.input 'Module name: '
        end,
        pythonPath = function()
          return python_utils.get_python_path(false)
        end,
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
      },
      {
        -- Example 4: Attach to a running process
        name = 'Attach to process',
        type = 'python',
        request = 'attach',
        processId = require('dap.utils').pick_process,
        pythonPath = function()
          return python_utils.get_python_path(false)
        end,
      },
      {
        -- Example 5: Django server
        name = 'Django',
        type = 'python',
        request = 'launch',
        program = vim.fn.getcwd() .. '/manage.py',
        args = { 'runserver', '--noreload' },
        pythonPath = function()
          return python_utils.get_python_path(false)
        end,
        django = true,
        console = 'integratedTerminal',
      },
      {
        -- Example 6: Flask application
        name = 'Flask',
        type = 'python',
        request = 'launch',
        module = 'flask',
        env = {
          FLASK_APP = 'app.py',
          FLASK_DEBUG = '1',
        },
        args = { 'run', '--no-debugger', '--no-reload' },
        pythonPath = function()
          return python_utils.get_python_path(false)
        end,
        console = 'integratedTerminal',
      },
    }
  end,
}
