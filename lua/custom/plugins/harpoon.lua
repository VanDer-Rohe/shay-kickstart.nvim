return {
  'ThePrimeagen/harpoon',
  branch = 'harpoon2',
  dependencies = { 'nvim-lua/plenary.nvim' },

  config = function()
    local harpoon = require 'harpoon'
    local list = harpoon:list()
    --
    -- REQUIRED: setup call
    harpoon:setup {
      settings = {
        save_on_toggle = true,
      },
      default = {
        display = function(list_item)
          -- Get the current working directory
          local cwd = vim.fn.getcwd()
          local path = list_item.value

          -- Make path relative to cwd if it's a full path
          if path:match '^[A-Z]:' or path:match '^/' then
            local relative = vim.fn.fnamemodify(path, ':~:.')
            return relative
          end

          return path
        end,
      },
    }

    -- Keymaps ----------------------------------------------------
    local opts = { noremap = true, silent = true }

    -- Add file
    vim.keymap.set('n', '<leader>a', function()
      harpoon:list():add()
    end, opts)

    -- Toggle quick menu with a local "d" (and "dd") delete binding
    vim.keymap.set('n', '<C-e>', function()
      harpoon.ui:toggle_quick_menu(list, {
        keymaps = {
          ['d'] = function()
            local idx = vim.fn.line '.'
            list:remove_at(idx)
          end,
          ['dd'] = function()
            local idx = vim.fn.line '.'
            list:remove_at(idx)
          end,
        },
      })
    end, { noremap = true, silent = true, desc = 'Harpoon: Quick Menu' })

    -- Navigate files
    vim.keymap.set('n', '<C-h>', function()
      harpoon:list():select(1)
    end, opts)
    vim.keymap.set('n', '<C-j>', function()
      harpoon:list():select(2)
    end, opts)
    vim.keymap.set('n', '<C-k>', function()
      harpoon:list():select(3)
    end, opts)
    vim.keymap.set('n', '<C-l>', function()
      harpoon:list():select(4)
    end, opts)

    -- Previous/Next navigation
    vim.keymap.set('n', '<C-p>', function()
      harpoon:list():prev()
    end, opts)
    vim.keymap.set('n', '<C-n>', function()
      harpoon:list():next()
    end, opts)
  end,
}
