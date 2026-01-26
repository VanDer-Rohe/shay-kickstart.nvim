-- Centralized Keymap Configuration for Claude Code Plugins
-- This file contains all keybindings for both coder/claudecode.nvim and greggh/claude-code.nvim
-- Modify these keymaps to customize your workflow

local M = {}

-- ============================================================================
-- BASE KEYBINDINGS (used across multiple plugins)
-- ============================================================================
M.base = {
  -- Main toggle key (used by both plugins)
  toggle = '<leader>ac',

  -- Continue/resume conversation
  continue = '<leader>aR',

  -- Verbose mode
  verbose = '<leader>aV',

  -- Focus Claude window
  focus = '<leader>af',

  -- Send code to Claude
  send = '<leader>as',

  -- Accept diff/changes
  accept = '<leader>aA',

  -- Deny/reject diff/changes
  deny = '<leader>aD',
}

-- ============================================================================
-- CODER/CLAUDECODE.NVIM KEYMAPS
-- ============================================================================
-- Official Claude Code plugin with WebSocket integration
-- All commands work with this plugin
M.coder_claudecode = {
  -- AI/Claude Code group prefix
  { '<leader>a', nil, desc = 'AI/Claude Code' },

  -- Toggle Claude Code terminal
  {
    M.base.toggle,
    '<cmd>ClaudeCode<cr>',
    desc = 'Toggle Claude Code',
    mode = 'n',
  },

  -- Focus Claude Code window (brings focus without toggling)
  {
    M.base.focus,
    '<cmd>ClaudeCodeFocus<cr>',
    desc = 'Focus Claude Code',
    mode = 'n',
  },

  -- Send visual selection to Claude
  -- Sends the selected code to Claude for analysis/modification
  {
    M.base.send,
    '<cmd>ClaudeCodeSend<cr>',
    desc = 'Send Selection to Claude',
    mode = { 'n', 'v' },
  },

  -- Accept proposed changes from Claude
  -- Accepts the diff/changes suggested by Claude
  {
    M.base.accept,
    '<cmd>ClaudeCodeDiffAccept<cr>',
    desc = 'Accept Claude Changes',
    mode = 'n',
  },

  -- Deny/reject proposed changes from Claude
  -- Rejects the diff/changes suggested by Claude
  {
    M.base.deny,
    '<cmd>ClaudeCodeDiffDeny<cr>',
    desc = 'Reject Claude Changes',
    mode = 'n',
  },

  -- Open Claude Code settings
  {
    '<leader>aS',
    '<cmd>ClaudeCodeSettings<cr>',
    desc = 'Claude Code Settings',
    mode = 'n',
  },

  -- Show Claude Code status/info
  {
    '<leader>ai',
    '<cmd>ClaudeCodeStatus<cr>',
    desc = 'Claude Code Status',
    mode = 'n',
  },
}

-- ============================================================================
-- GREGGH/CLAUDE-CODE.NVIM KEYMAPS
-- ============================================================================
-- Community plugin with simpler terminal integration
-- Note: Some commands may not be available or work differently
M.greggh_claude_code = {
  -- AI/Claude Code group prefix
  { '<leader>a', nil, desc = 'AI/Claude Code' },

  -- Toggle Claude Code terminal
  {
    M.base.toggle,
    '<cmd>ClaudeCode<cr>',
    desc = 'Toggle Claude Code',
    mode = 'n',
  },

  -- Continue/Resume conversation
  -- Note: This command is specific to greggh/claude-code.nvim
  {
    M.base.continue,
    '<cmd>ClaudeCodeContinue<cr>',
    desc = 'Continue Conversation',
    mode = 'n',
  },

  -- Resume with conversation picker
  -- Note: This command is specific to greggh/claude-code.nvim
  {
    '<leader>ar',
    '<cmd>ClaudeCodeResume<cr>',
    desc = 'Resume (Picker)',
    mode = 'n',
  },

  -- Verbose mode
  -- Note: This command is specific to greggh/claude-code.nvim
  {
    M.base.verbose,
    '<cmd>ClaudeCodeVerbose<cr>',
    desc = 'Verbose Mode',
    mode = 'n',
  },

  -- Alternative toggle using Ctrl+comma (default from plugin)
  -- Uncomment if you prefer this binding
  -- {
  --   '<C-,>',
  --   '<cmd>ClaudeCode<cr>',
  --   desc = 'Toggle Claude Code',
  --   mode = 'n',
  -- },
}

-- ============================================================================
-- TERMINAL MODE KEYMAPS (work in Claude terminal window)
-- ============================================================================
-- These keymaps are active when inside the Claude Code terminal window
-- They provide easy navigation and control without leaving terminal mode

-- Terminal window navigation (Ctrl+hjkl to move between windows)
-- vim.keymap.set('t', '<C-h>', [[<C-\><C-n><C-w>h]], { desc = 'Move to left window', silent = true })
-- vim.keymap.set('t', '<C-j>', [[<C-\><C-n><C-w>j]], { desc = 'Move to window below', silent = true })
-- vim.keymap.set('t', '<C-k>', [[<C-\><C-n><C-w>k]], { desc = 'Move to window above', silent = true })
-- vim.keymap.set('t', '<C-l>', [[<C-\><C-n><C-w>l]], { desc = 'Move to right window', silent = true })

-- Terminal scrolling (Ctrl+f/b for forward/backward)
-- vim.keymap.set('t', '<C-f>', [[<C-\><C-n><C-f>]], { desc = 'Scroll forward', silent = true })
-- vim.keymap.set('t', '<C-b>', [[<C-\><C-n><C-b>]], { desc = 'Scroll backward', silent = true })

-- ============================================================================
-- CUSTOMIZATION TIPS
-- ============================================================================
--
-- To customize keymaps:
-- 1. Edit the M.base table to change shared keybindings
-- 2. Edit plugin-specific tables to add/remove keymaps
-- 3. Uncomment optional keymaps as needed
--
-- Common leader key prefixes in this config:
-- <leader>a  - AI/Claude Code general
-- <leader>ac - Toggle Claude Code
-- <leader>af - Focus Claude
-- <leader>as - Send to Claude
-- <leader>aA - Accept changes
-- <leader>aD - Deny changes
-- <leader>aR - Resume/Continue
-- <leader>aV - Verbose mode
--
-- Terminal mode bindings:
-- Ctrl+h/j/k/l - Navigate between windows
-- Ctrl+f/b     - Scroll forward/backward
-- jk           - Exit terminal mode (from your main config)
--
-- ============================================================================

return M
