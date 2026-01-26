-- Adds git related signs to the gutter, as well as utilities for managing changes
-- NOTE: gitsigns is already included in init.lua but contains only the base
-- config. This will add also the recommended keymaps.

return {
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gitsigns.nav_hunk 'next'
          end
        end, { desc = 'Jump to next git [c]hange' })

        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gitsigns.nav_hunk 'prev'
          end
        end, { desc = 'Jump to previous git [c]hange' })

        -- Actions
        -- visual mode
        map('v', '<leader>hs', function()
          gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git [s]tage hunk' })
        map('v', '<leader>hr', function()
          gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end, { desc = 'git [r]eset hunk' })
        -- normal mode
        map('n', '<leader>hs', gitsigns.stage_hunk, { desc = 'git [s]tage hunk' })
        map('n', '<leader>hr', gitsigns.reset_hunk, { desc = 'git [r]eset hunk' })
        map('n', '<leader>hS', gitsigns.stage_buffer, { desc = 'git [S]tage buffer' })
        map('n', '<leader>hu', gitsigns.stage_hunk, { desc = 'git [u]ndo stage hunk' })
        map('n', '<leader>hR', gitsigns.reset_buffer, { desc = 'git [R]eset buffer' })
        map('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'git [p]review hunk' })
        map('n', '<leader>hb', gitsigns.blame_line, { desc = 'git [b]lame line' })
        map('n', '<leader>hd', gitsigns.diffthis, { desc = 'git [d]iff against index' })
        map('n', '<leader>hD', function()
          gitsigns.diffthis '@'
        end, { desc = 'git [D]iff against last commit' })
        -- Toggles
        map('n', '<leader>tb', gitsigns.toggle_current_line_blame, { desc = '[T]oggle git show [b]lame line' })
        map('n', '<leader>tD', gitsigns.preview_hunk_inline, { desc = '[T]oggle git show [D]eleted' })

        -- Branch diff keybinding with Telescope picker
        map('n', '<leader>gd', function()
          local telescope = require 'telescope.builtin'
          local actions = require 'telescope.actions'
          local action_state = require 'telescope.actions.state'

          telescope.git_branches {
            attach_mappings = function(prompt_bufnr, map_key)
              actions.select_default:replace(function()
                actions.close(prompt_bufnr)
                local selection = action_state.get_selected_entry()
                if not selection then
                  return
                end

                local branch = selection.value

                -- Get the file path relative to git repo root (handles slashes correctly)
                local git_path_cmd = 'git ls-files --full-name ' .. vim.fn.shellescape(vim.fn.expand '%')
                local relative_path = vim.fn.systemlist(git_path_cmd)[1]

                if not relative_path or relative_path == '' then
                  print 'Error: File is not tracked by git'
                  return
                end

                -- Try to get the file from the selected branch
                local cmd = string.format('git show %s:%s', branch, relative_path)
                local output = vim.fn.systemlist(cmd)

                -- If it failed and branch doesn't have 'origin/', try with origin/
                if vim.v.shell_error ~= 0 and not branch:match '^origin/' then
                  cmd = string.format('git show origin/%s:%s', branch, relative_path)
                  output = vim.fn.systemlist(cmd)
                end

                if vim.v.shell_error ~= 0 then
                  print('Error: Could not get file from ' .. branch)
                  print('Command tried: ' .. cmd)
                  return
                end

                vim.cmd 'vsplit'
                local target_buf = vim.api.nvim_create_buf(false, true)
                vim.api.nvim_win_set_buf(0, target_buf)
                vim.api.nvim_buf_set_lines(target_buf, 0, -1, false, output)
                vim.bo[target_buf].buftype = 'nofile'
                vim.bo[target_buf].bufhidden = 'wipe'
                vim.bo[target_buf].filetype = vim.bo[vim.fn.bufnr '#'].filetype
                vim.api.nvim_buf_set_name(target_buf, string.format('[%s] %s', branch, relative_path))

                vim.cmd 'diffthis'
                vim.cmd 'wincmd p'
                vim.cmd 'diffthis'
              end)
              return true
            end,
          }
        end, { desc = 'git [d]iff against selected branch' })
      end,
    },
  },
}
