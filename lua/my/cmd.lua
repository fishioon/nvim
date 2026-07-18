local curl_command = 'curl -s -S {input}'
local local_env = {}

local function get_env(name, default_var)
  return local_env[name] or vim.env[name] or default_var
end

local function get_code_blocks()
  local start_no = vim.fn.search('```', 'cnWb')
  local end_no = vim.fn.search('```', 'cnW')
  if start_no == 0 or end_no == 0 or start_no == end_no then
    return nil
  end
  local lines = vim.api.nvim_buf_get_lines(0, start_no - 1, end_no - 1, true)
  local kind = lines[1]:sub(4, -1)
  table.remove(lines, 1)
  return kind, lines
end

local function trim_quotes(str)
  local first_char = str:sub(1, 1)
  local last_char = str:sub(-1)
  if (first_char == "'" and last_char == "'") or (first_char == '"' and last_char == '"') then
    return str:sub(2, -2)
  end
  return str
end

local function handle_export(line)
  local key, value = line:match('^@([^=]+)=(.*)$')
  if key then local_env[key] = trim_quotes(value) end
  return line
end

local function envsubst(str)
  local s = str:gsub("{{(.-)}}", function(var)
    local name = var:match("^%s*(.-)%s*$")
    return get_env(name, "{{" .. name .. "}}")
  end)
  s = s:gsub("%${(.-)}", function(var)
    local name = var:match("^%s*(.-)%s*$")
    return get_env(name, "${" .. name .. "}")
  end)
  return s
end

local function parse_host(host)
  local hostname, port = vim.trim(host):match('([^:]+):?(%d*)')
  if port == '' then port = '80' end
  return hostname, port
end

local function har2curl(lines)
  local method = ''
  local path = ''
  local headers = ''
  local host = get_env('host', '')
  local body = ''
  local url = ''
  local header_end = false
  for i = 1, #lines do
    local line = lines[i]
    if method == '' then
      local request_method, request_path = line:match('^(%u+)%s+(%S+)')
      if request_method then
        method, path = request_method, request_path
        url = path:sub(1, 1) == '/' and '' or path
      end
    else
      if not header_end then
        if line == '' or line == '{' then
          header_end = true
          body = line
        else
          if vim.startswith(line, 'host:') or vim.startswith(line, 'Host:') then
            host = line:sub(6)
          else
            headers = headers .. ' -H "' .. line .. '"'
          end
        end
      else
        if body == '' then
          body = line
        else
          body = body .. '\n' .. line
        end
      end
    end
  end
  if url == '' and host ~= '' and path ~= '' then
    local hostname, port = parse_host(host)
    local protocol = port == '443' and 'https://' or 'http://'
    url = protocol .. hostname
    if port ~= '443' and port ~= '80' then
      url = url .. ':' .. port
    end
    url = url .. path
  end
  if method == '' or url == '' then
    error('invalid http request')
  end

  local curl_input = '-X ' .. method .. headers .. " '" .. url .. "'"
  if body ~= '' then
    curl_input = curl_input .. " -d '" .. body .. "'"
  end
  curl_input = curl_input:gsub('%%', '%%%%')

  return get_env('curl', curl_command):gsub('{input}', curl_input)
end

local function get_go_pkg()
  local file = io.open('go.mod', 'r')
  if file then
    local content = file:read('*all')
    file:close()
    local module = content:match('module%s+(%S+)')
    if module then
      local pkg = vim.api.nvim_buf_get_name(0):sub(#vim.uv.cwd() + 1)
      local sub = pkg:match('(.-)/[^/]*$')
      return module .. sub
    end
  end
  return ''
end

local function handle_env(lines)
  for i, line in ipairs(lines) do
    lines[i] = handle_export(envsubst(line))
  end
  return lines
end

local function load_workspace_env()
  local file = io.open('.env', 'r')
  if not file then return end

  for line in file:lines() do
    local key, value = line:match('^export%s+([^=]+)=(.*)$')
    if not key then key, value = line:match('^([^=]+)=(.*)$') end
    if key then vim.env[key] = trim_quotes(value) end
  end
  file:close()
end

local function command_under_cursor()
  load_workspace_env()
  local line = vim.api.nvim_get_current_line()
  if vim.bo.filetype == 'markdown' then
    local kind, lines = get_code_blocks()
    if kind and #kind > 0 and lines then
      lines = handle_env(lines)
      if kind == 'http' then
        return har2curl(lines)
      elseif kind == 'sh' then
        return table.concat(lines, '\n', 1)
      end
    end
  elseif vim.bo.filetype == 'go' then
    local func_name = line:match('^func%s+Test([%w_]+)%(%w+%s*%*?%w+%.?%w*%)%s*%{')
    if func_name then
      return "go test -timeout 30s -run '^Test" .. func_name .. "$' " .. get_go_pkg()
    end
  end
  return handle_export(envsubst(line))
end

return command_under_cursor
