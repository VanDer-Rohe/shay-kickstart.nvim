-- Configuration for coder/claudecode.nvim
-- Official Claude Code plugin from Coder
-- Uses WebSocket-based protocol for seamless integration
-- Requires: folke/snacks.nvim, Claude Code CLI

-- Load centralized keymaps
local keymaps = require 'utils.claude.keymaps'

return {
  'coder/claudecode.nvim',
  dependencies = { 'folke/snacks.nvim' },
  enabled = true, -- Set to false to disable this plugin

  opts = {
    -- Server Configuration
    -- Port range for WebSocket server
    port_range = { min = 10000, max = 65535 },

    -- Automatically start the Claude Code server when Neovim starts
    auto_start = true,

    -- Log level: "trace", "debug", "info", "warn", "error"
    log_level = 'info',

    -- Terminal command to launch Claude Code
    -- Default: "claude" (uses system PATH)
    -- For local installation, use full path:
    -- terminal_cmd = "~/.claude/local/claude",
    terminal_cmd = nil,

    -- Working directory for Claude Code
    -- Default: current working directory
    cwd = nil,

    -- Terminal window configuration
    terminal = {
      -- Size of the terminal window (percentage of screen)
      size = 0.3,
      -- Position: "bottom", "top", "left", "right"
      position = 'bottom',
    },

    -- Diff configuration
    diff = {
      -- Auto-accept changes without confirmation
      auto_accept = false,
      -- Show diff in vertical split
      vertical = true,
    },
  },

  -- Keymaps are defined using the centralized keymap configuration
  keys = keymaps.coder_claudecode,

  config = function(_, opts)
    require('claudecode').setup(opts)
  end,
}
