-- Configuration for greggh/claude-code.nvim
-- Community Claude Code plugin
-- Simpler terminal-based integration
-- Requires: plenary.nvim, Claude Code CLI

-- Load centralized keymaps
local keymaps = require 'utils.claude.keymaps'

return {
  'greggh/claude-code.nvim',
  dependencies = { 'nvim-lua/plenary.nvim' },
  enabled = false, -- Set to false to disable this plugin

  -- Keymaps are defined using the centralized keymap configuration
  keys = keymaps.greggh_claude_code,

  config = function()
    require('claude-code').setup {
      -- Window configuration
      window = {
        -- Screen percentage for terminal window (0.0 to 1.0)
        split_ratio = 0.3,

        -- Window position:
        -- "botright" - bottom right corner
        -- "topleft" - top left corner
        -- "float" - floating window
        position = 'botright',

        -- Automatically enter insert mode when opening terminal
        enter_insert = true,

        -- Floating window configuration (only used if position = "float")
        float = {
          -- Width as percentage or absolute value
          width = '80%',

          -- Height as percentage or absolute value
          height = '80%',

          -- Row position (0 = top, 1 = center, 2 = bottom)
          row = 1,

          -- Column position (0 = left, 1 = center, 2 = right)
          col = 1,

          -- Border style: "none", "single", "double", "rounded", "solid", "shadow"
          border = 'rounded',

          -- Position relative to: "editor", "win", "cursor"
          relative = 'editor',
        },
      },

      -- Base command to launch Claude Code
      -- Default: "claude"
      -- For local installation, specify full path
      command = 'claude',

      -- Command variants for different modes
      command_variants = {
        -- Resume the most recent conversation
        continue = '--continue',

        -- Enable verbose/debug logging
        verbose = '--verbose',

        -- Custom command flags can be added here
        -- example: '--flag-name'
      },

      -- Keymaps configuration (defined in centralized keymaps file)
      keymaps = {
        -- Toggle main Claude Code terminal
        toggle = {
          normal = keymaps.base.toggle,
          variants = {
            continue = keymaps.base.continue,
            verbose = keymaps.base.verbose,
          },
        },
      },
    }
  end,
}
