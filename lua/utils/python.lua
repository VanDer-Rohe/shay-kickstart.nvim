-- nvim/lua/utils/python.lua
-- Shared Python interpreter resolver for LSP and DAP
local M = {}

-- Helper functions
local uv = vim.uv or vim.loop

local function join(...)
  local sep = package.config:sub(1, 1)
  return table.concat({ ... }, sep)
end

local function exists(p)
  return p and uv.fs_stat(p) ~= nil
end

local function strip_jsonc_and_trailing_commas(s)
  s = s:gsub('//[^\n]*', '') -- // comments
  s = s:gsub('/%*.-%*/', '') -- /* ... */ comments
  s = s:gsub(',%s*([}%]])', '%1') -- trailing commas
  return s
end

local function json_decode(s)
  local ok, dec
  if vim.json and vim.json.decode then
    ok, dec = pcall(vim.json.decode, s)
  else
    ok, dec = pcall(vim.fn.json_decode, s) -- nvim 0.9
  end
  return ok and dec or nil
end

-- Resolve Python path from VS Code settings
local function resolve_from_vscode(candidates)
  for _, dir in ipairs(candidates) do
    if dir and dir ~= '' then
      local settings_path = join(dir, '.vscode', 'settings.json')
      if exists(settings_path) then
        local raw = table.concat(vim.fn.readfile(settings_path), '\n')
        local data = json_decode(strip_jsonc_and_trailing_commas(raw))
        if type(data) == 'table' then
          local path = data['python.defaultInterpreterPath'] or data['python.pythonPath']
          if type(path) == 'string' and path ~= '' then
            path = path:gsub('%$%{workspaceFolder%}', dir)
            local is_abs = path:match '^%a:[/\\]' or path:match '^/' or path:match '^\\\\'
            if not is_abs then
              path = join(dir, path)
            end
            if vim.fs and vim.fs.normalize then
              path = vim.fs.normalize(path)
            end
            return path, settings_path
          end
        end
      end
    end
  end
end

-- Main function to get Python interpreter path
-- Returns: python_path, source_description
function M.get_python_path(notify)
  -- Default notify to false if not provided
  notify = notify or false

  -- Check for VS Code settings first
  local cwd = vim.fn.getcwd()
  local bufname = vim.api.nvim_buf_get_name(0)
  local bufdir = (vim.fs and vim.fs.dirname and vim.fs.dirname(bufname)) or bufname:match '^(.*)[/\\]'

  local interp, source = resolve_from_vscode { cwd, bufdir }
  if interp and vim.fn.executable(interp) == 1 then
    if notify then
      vim.notify(('Python: Using VS Code interpreter from %s\n%s'):format(source, interp), vim.log.levels.INFO)
    end
    return interp, 'vscode'
  end

  -- Fallback to activated venv
  if vim.env.VIRTUAL_ENV then
    local venv_python
    if vim.fn.has 'win32' == 1 then
      venv_python = vim.env.VIRTUAL_ENV .. '\\Scripts\\python.exe'
    else
      venv_python = vim.env.VIRTUAL_ENV .. '/bin/python'
    end
    if vim.fn.executable(venv_python) == 1 then
      if notify then
        vim.notify(('Python: Using virtual environment\n%s'):format(venv_python), vim.log.levels.INFO)
      end
      return venv_python, 'zenenv'
    end
  end

  -- Fallback to system python
  local system_python = vim.fn.exepath 'python3'
  if system_python == '' then
    system_python = vim.fn.exepath 'python'
  end

  if system_python ~= '' then
    if notify then
      vim.notify(('Python: Using system Python\n%s'):format(system_python), vim.log.levels.INFO)
    end
    return system_python, 'system'
  end

  if notify then
    vim.notify('Python: No Python interpreter found!', vim.log.levels.WARN)
  end
  return nil, nil
end

-- Setup LSP integration
function M.setup_lsp_integration()
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('pyright_vscode_resolver', { clear = true }),
    callback = function(ev)
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if not client then
        return
      end
      if client.name ~= 'pyright' and client.name ~= 'basedpyright' then
        return
      end

      local interp, source_type = M.get_python_path(false)
      if interp and source_type == 'vscode' then
        -- Only notify for VS Code settings, not for system/venv
        vim.notify(('Pyright: Using VS Code interpreter\n%s'):format(interp), vim.log.levels.INFO)

        -- Patch client settings and notify server
        client.config.settings = client.config.settings or {}
        client.config.settings.python = client.config.settings.python or {}
        client.config.settings.python.pythonPath = interp

        client.notify('workspace/didChangeConfiguration', { settings = client.config.settings })
      end
    end,
  })
end

-- Command to show current interpreter
function M.create_show_interpreter_command()
  vim.api.nvim_create_user_command('PyrightShowInterpreter', function()
    local interp, source_type = M.get_python_path(false)
    if interp then
      local source_desc = source_type == 'vscode' and 'VS Code settings' or source_type == 'venv' and 'Virtual environment' or 'System PATH'
      vim.notify(('Python interpreter (%s):\n%s'):format(source_desc, interp), vim.log.levels.INFO)
    else
      vim.notify('No Python interpreter found!', vim.log.levels.WARN)
    end
  end, {})
end

return M
