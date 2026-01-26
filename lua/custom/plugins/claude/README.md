# Claude Code Plugin Configuration

This directory contains configuration for two Claude Code plugins for Neovim. Both plugins integrate the Claude Code CLI into Neovim, but with different approaches.

## Available Plugins

### 1. coder/claudecode.nvim (Official)
**File:** `coder-claudecode.lua`

The official Claude Code plugin from Coder, using a WebSocket-based protocol.

**Features:**
- WebSocket server for seamless integration
- Native diff support for accepting/rejecting changes
- Send code selections to Claude
- Focus management
- Real-time context tracking
- More robust integration with Claude Code

**Requirements:**
- `folke/snacks.nvim`
- Claude Code CLI

**Best for:** Users who want the most complete integration with advanced features like diff support.

### 2. greggh/claude-code.nvim (Community)
**File:** `greggh-claude-code.lua`

A community-maintained plugin with simpler terminal-based integration.

**Features:**
- Simple terminal window integration
- Conversation history management
- Continue previous conversations
- Resume with conversation picker
- Floating window support
- Lighter weight

**Requirements:**
- `plenary.nvim`
- Claude Code CLI

**Best for:** Users who prefer a simpler, terminal-focused workflow with conversation management.

## Installation

### Prerequisites

1. **Install Claude Code CLI:**
   ```bash
   curl -fsSL claude.ai/install.sh | bash
   ```

2. **Verify installation:**
   ```bash
   claude --version
   ```

### Plugin Setup

The plugins are already configured in this directory. They will be automatically loaded by lazy.nvim.

**Important:** Only enable ONE plugin at a time to avoid conflicts.

## Switching Between Plugins

To switch between plugins:

1. Open the plugin file you want to **disable**:
   - For coder plugin: `lua/custom/plugins/claude/coder-claudecode.lua`
   - For greggh plugin: `lua/custom/plugins/claude/greggh-claude-code.lua`

2. Change the `enabled` field:
   ```lua
   enabled = false,  -- Disable this plugin
   ```

3. Open the other plugin file and set:
   ```lua
   enabled = true,   -- Enable this plugin
   ```

4. Restart Neovim or run `:Lazy sync`

## Keybindings

All keybindings are centralized in `keymaps.lua`. Here's a quick reference:

### Common Keymaps (Both Plugins)
- `<leader>ac` - Toggle Claude Code terminal
- `<leader>a` - Show AI/Claude Code menu (which-key)

### coder/claudecode.nvim Only
- `<leader>af` - Focus Claude Code window
- `<leader>as` - Send selection to Claude
- `<leader>aA` - Accept Claude's proposed changes
- `<leader>aD` - Deny/reject Claude's changes
- `<leader>aS` - Open Claude Code settings
- `<leader>ai` - Show Claude Code status

### greggh/claude-code.nvim Only
- `<leader>aR` - Continue most recent conversation
- `<leader>ar` - Resume conversation (with picker)
- `<leader>aV` - Enable verbose mode

### Terminal Mode (Both Plugins)
When inside the Claude Code terminal:
- `<C-h/j/k/l>` - Navigate between windows
- `<C-f/b>` - Scroll forward/backward
- `jk` - Exit terminal mode (from main config)

## Customization

### Modifying Keybindings

Edit `keymaps.lua` to customize keybindings. The file is organized into sections:

```lua
M.base = {
  toggle = '<leader>ac',  -- Change this to modify the main toggle key
  -- ... other shared keys
}
```

### Plugin-Specific Configuration

Each plugin has its own configuration file:

**coder-claudecode.lua:**
```lua
opts = {
  auto_start = true,      -- Auto-start server
  log_level = 'info',     -- Log level
  terminal_cmd = nil,     -- Claude CLI command
  -- ... more options
}
```

**greggh-claude-code.lua:**
```lua
window = {
  split_ratio = 0.3,      -- Terminal size (30% of screen)
  position = 'botright',  -- Window position
  enter_insert = true,    -- Auto-enter insert mode
  -- ... more options
}
```

## Troubleshooting

### Claude Code CLI not found
If you see errors about Claude not being found:

1. Verify Claude is installed: `which claude`
2. If using a custom installation path, update the config:
   ```lua
   terminal_cmd = "/path/to/your/claude",
   ```

### Port conflicts (coder plugin)
If you see WebSocket port errors:
```lua
port_range = { min = 20000, max = 25000 },  -- Use different port range
```

### Both plugins loading at once
Make sure only ONE plugin has `enabled = true`. Check both:
- `coder-claudecode.lua`
- `greggh-claude-code.lua`

### Terminal window issues (greggh plugin)
Try different window configurations:
```lua
window = {
  position = 'float',  -- Use floating window instead
  float = {
    width = '90%',
    height = '90%',
    border = 'rounded',
  }
}
```

## Commands Reference

### coder/claudecode.nvim
- `:ClaudeCode` - Toggle Claude Code terminal
- `:ClaudeCodeFocus` - Focus Claude window
- `:ClaudeCodeSend` - Send selection to Claude
- `:ClaudeCodeDiffAccept` - Accept changes
- `:ClaudeCodeDiffDeny` - Reject changes
- `:ClaudeCodeSettings` - Open settings
- `:ClaudeCodeStatus` - Show status

### greggh/claude-code.nvim
- `:ClaudeCode` - Toggle Claude Code terminal
- `:ClaudeCodeContinue` - Continue recent conversation
- `:ClaudeCodeResume` - Show conversation picker
- `:ClaudeCodeVerbose` - Enable verbose logging

## Recommended Workflow

### With coder/claudecode.nvim
1. Open Neovim in your project
2. Press `<leader>ac` to open Claude
3. Select code and press `<leader>as` to send to Claude
4. When Claude suggests changes, use `<leader>aA` to accept or `<leader>aD` to reject

### With greggh/claude-code.nvim
1. Open Neovim in your project
2. Press `<leader>ac` to open Claude
3. Work in the terminal, ask questions
4. Close terminal, work on code
5. Press `<leader>aR` to continue the same conversation later

## Additional Resources

- [coder/claudecode.nvim GitHub](https://github.com/coder/claudecode.nvim)
- [greggh/claude-code.nvim GitHub](https://github.com/greggh/claude-code.nvim)
- [Claude Code Documentation](https://docs.claude.com)

## Tips

1. **Try both plugins** - Test each for a few days to see which workflow suits you better
2. **Customize keymaps** - Edit `keymaps.lua` to match your personal preferences
3. **Use which-key** - Press `<leader>a` and wait to see all available Claude commands
4. **Terminal workflow** - Remember that both plugins work in terminal mode, so learn terminal navigation keys
5. **Context awareness** - Claude has access to your open files, so make sure relevant files are open in buffers

## File Structure

```
lua/custom/plugins/claude/
├── README.md                    # This file
├── keymaps.lua                  # Centralized keybinding configuration
├── coder-claudecode.lua         # Official coder plugin config
└── greggh-claude-code.lua       # Community greggh plugin config
```

---

**Current Status:**
- ✓ Both plugins installed and configured
- ✓ Centralized keymap management
- ✓ Easy plugin switching system
- ⚠️ Only enable ONE plugin at a time
