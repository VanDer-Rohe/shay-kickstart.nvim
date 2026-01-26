return {
  'github/copilot.vim',
  event = 'InsertEnter',
  config = function()
    -- ============================================================================
    -- COPILOT.VIM CONFIGURATION
    -- ============================================================================
    -- This configuration provides a starting point for using GitHub Copilot in Neovim.
    -- Uncomment and modify the settings below to customize your experience.
    --
    -- For full documentation, see:
    --   :help copilot
    --   https://github.com/github/copilot.vim
    -- ============================================================================

    -- ============================================================================
    -- BASIC SETTINGS
    -- ============================================================================

    -- Enable Copilot (default: enabled)
    -- Uncomment to disable Copilot by default:
    -- vim.g.copilot_enabled = false

    -- Set filetypes where Copilot should be disabled
    -- Uncomment and customize to disable for specific file types:
    vim.g.copilot_filetypes = {
      ['*'] = true, -- Enable for all by default
      gitcommit = false, -- Disable for git commits
      python = true, -- Enable for python
      markdown = false, -- Disable for markdown
      yaml = false, -- Disable for yaml
      ['.env'] = false, -- Disable for .env files
    }

    -- Proxy settings (if needed for corporate networks)
    -- Uncomment and configure if you're behind a proxy:
    -- vim.g.copilot_proxy = 'http://proxy.example.com:8080'
    -- vim.g.copilot_proxy_strict_ssl = false  -- Set to false for self-signed certs

    -- Node.js path (auto-detected by default)
    -- Uncomment if you need to specify a custom Node.js installation:
    -- vim.g.copilot_node_command = '/path/to/node'

    -- ============================================================================
    -- DEFAULT KEYMAPS (ACTIVE)
    -- ============================================================================
    -- These are the essential keymaps to get you started with Copilot

    -- Accept suggestion
    vim.keymap.set('i', '<C-c>', 'copilot#Accept("\\<CR>")', {
      expr = true,
      replace_keycodes = false,
      desc = 'Copilot: Accept suggestion',
    })

    -- Disable default Tab mapping (we're using Ctrl-y instead)
    vim.g.copilot_no_tab_map = true

    -- Next suggestion
    vim.keymap.set('i', '<C-]>', '<Plug>(copilot-next)', {
      desc = 'Copilot: Next suggestion',
    })

    -- Previous suggestion
    vim.keymap.set('i', '<C-[>', '<Plug>(copilot-previous)', {
      desc = 'Copilot: Previous suggestion',
    })

    -- Dismiss current suggestion
    vim.keymap.set('i', '<C-\\>', '<Plug>(copilot-dismiss)', {
      desc = 'Copilot: Dismiss suggestion',
    })

    -- Toggle Copilot on/off
    -- write a function to toggle copilot and print status using Copilot_enable and Copilot_disable commands keep track of state using Copilot_status to see if its enabled or disabled

    vim.keymap.set('n', '<leader>tc', function()
      local status = vim.api.nvim_exec2('Copilot status', { output = true })
      if status.output == 'Copilot: Ready' then
        vim.cmd 'Copilot disable'
        print 'Copilot Disabled'
      else
        vim.cmd 'Copilot enable'
        print 'Copilot Enabled'
      end
    end, { desc = '[T]oggle [C]opilot' })
    -- ============================================================================
    -- ADDITIONAL KEYMAPS (COMMENTED - UNCOMMENT TO USE)
    -- ============================================================================

    -- Alternative accept mapping using Tab
    -- Uncomment if you prefer Tab to accept suggestions (conflicts with some completion plugins):
    -- vim.keymap.set('i', '<Tab>', 'copilot#Accept("\\<CR>")', {
    --   expr = true,
    --   replace_keycodes = false,
    --   desc = 'Copilot: Accept suggestion',
    -- })
    -- vim.g.copilot_no_tab_map = true  -- Required when using custom Tab mapping

    -- Alternative navigation using Alt/Meta key
    -- Uncomment for Alt-based navigation (may not work in all terminals):
    -- vim.keymap.set('i', '<M-]>', '<Plug>(copilot-next)', {
    --   desc = 'Copilot: Next suggestion',
    -- })
    -- vim.keymap.set('i', '<M-[>', '<Plug>(copilot-previous)', {
    --   desc = 'Copilot: Previous suggestion',
    -- })

    -- Suggest command to manually trigger suggestions
    -- Uncomment to add manual trigger:
    -- vim.keymap.set('i', '<C-Space>', '<Plug>(copilot-suggest)', {
    --   desc = 'Copilot: Trigger suggestion',
    -- })

    -- Accept word (partial acceptance)
    -- Uncomment to accept only the next word from suggestion:
    vim.keymap.set('i', '<C-Right>', '<Plug>(copilot-accept-word)', {
      desc = 'Copilot: Accept word',
    })

    -- Accept line (partial acceptance)
    -- Uncomment to accept only the next line from suggestion:
    vim.keymap.set('i', '<C-Down>', '<Plug>(copilot-accept-line)', {
      desc = 'Copilot: Accept line',
    })

    -- ============================================================================
    -- WHICH-KEY INTEGRATION
    -- ============================================================================
    -- Register Copilot keymaps with which-key for better discoverability

    local ok, wk = pcall(require, 'which-key')
    if ok then
      wk.add {
        -- Insert mode mappings (shown when you press the prefix in insert mode)
        mode = 'i',
        { '<C-y>', desc = 'Copilot: Accept suggestion' },
        { '<C-n>', desc = 'Copilot: Next suggestion' },
        { '<C-p>', desc = 'Copilot: Previous suggestion' },
        { '<C-\\>', desc = 'Copilot: Dismiss suggestion' },

        -- Commented alternative mappings (uncomment if you enable them above)
        -- { '<Tab>', desc = 'Copilot: Accept suggestion' },
        -- { '<M-]>', desc = 'Copilot: Next suggestion' },
        -- { '<M-[>', desc = 'Copilot: Previous suggestion' },
        -- { '<C-Space>', desc = 'Copilot: Trigger suggestion' },
        -- { '<C-Right>', desc = 'Copilot: Accept word' },
        -- { '<C-Down>', desc = 'Copilot: Accept line' },
      }

      -- Normal mode toggle mapping
      wk.add {
        { '<leader>tc', desc = '[T]oggle [C]opilot' },
      }
    end

    -- ============================================================================
    -- COPILOT COMMANDS
    -- ============================================================================
    -- These commands are available by default (no configuration needed):
    --
    -- :Copilot setup          - Initial setup and authentication
    -- :Copilot enable         - Enable Copilot
    -- :Copilot disable        - Disable Copilot
    -- :Copilot toggle         - Toggle Copilot on/off
    -- :Copilot status         - Check Copilot status
    -- :Copilot panel          - Open Copilot panel with multiple suggestions
    -- :Copilot auth           - Authenticate with GitHub
    -- :Copilot signout        - Sign out from GitHub
    -- :Copilot version        - Show Copilot version
    --
    -- ============================================================================

    -- ============================================================================
    -- BUILT-IN PLUG MAPPINGS (REFERENCE)
    -- ============================================================================
    -- These are the available <Plug> mappings from copilot.vim.
    -- You can map them to any key combination you prefer.
    --
    -- <Plug>(copilot-accept)          - Accept current suggestion
    -- <Plug>(copilot-next)            - Cycle to next suggestion
    -- <Plug>(copilot-previous)        - Cycle to previous suggestion
    -- <Plug>(copilot-dismiss)         - Dismiss current suggestion
    -- <Plug>(copilot-suggest)         - Manually trigger suggestion
    -- <Plug>(copilot-accept-word)     - Accept next word from suggestion
    -- <Plug>(copilot-accept-line)     - Accept next line from suggestion
    --
    -- Example custom mapping:
    -- vim.keymap.set('i', '<C-j>', '<Plug>(copilot-next)', { desc = 'Copilot: Next' })
    -- ============================================================================

    -- ============================================================================
    -- ADVANCED CONFIGURATION (COMMENTED - FOR REFERENCE)
    -- ============================================================================

    -- Customize the suggestion highlight color
    -- Uncomment and modify to change how suggestions appear:
    -- vim.cmd([[
    --   highlight CopilotSuggestion guifg=#555555 ctermfg=8
    -- ]])

    -- Auto-trigger suggestions after a delay
    -- Copilot auto-triggers by default, but you can customize the behavior:
    -- vim.g.copilot_auto_trigger = true  -- default: true

    -- Workspace trust (for monorepos or specific directories)
    -- Uncomment to set workspace folders:
    -- vim.g.copilot_workspace_folders = {
    --   '/path/to/workspace1',
    --   '/path/to/workspace2',
    -- }

    -- ============================================================================
    -- TIPS AND TRICKS
    -- ============================================================================
    -- 1. First time setup: Run :Copilot setup to authenticate
    -- 2. Check status: Use :Copilot status to verify everything is working
    -- 3. Panel view: Use :Copilot panel to see multiple suggestions at once
    -- 4. Language-specific: Copilot works best with popular languages
    -- 5. Context matters: More context in your file = better suggestions
    -- 6. Comments help: Write comments to guide Copilot's suggestions
    -- 7. File extension: Ensure files have proper extensions for best results
    -- ============================================================================
  end,
}
