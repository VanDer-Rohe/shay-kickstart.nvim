-- Claude Code Plugin Loader
-- This file explicitly loads only the plugin specs from this directory
-- (excluding helper modules like keymaps.lua)

return {
  -- Load greggh's claude-code plugin
  require('custom.plugins.claude.greggh-claude-code'),

  -- Load coder's claudecode plugin
  require('custom.plugins.claude.coder-claudecode'),
}
