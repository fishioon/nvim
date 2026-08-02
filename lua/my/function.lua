local M = {}

-- Tabpage with lazygit
function M.open_lazygit()
  vim.cmd.tabnew()
  vim.cmd('setlocal nonumber signcolumn=no')

  -- Unset vim environment variables to be able to call `vim` without errors
  -- Use custom `--git-dir` and `--work-tree` to be able to open inside
  -- symlinked submodules
  vim.fn.jobstart('VIMRUNTIME= VIM= lazygit --git-dir=$(git rev-parse --git-dir) --work-tree=$(realpath .)', {
    term = true,
    on_exit = function()
      vim.cmd('silent! checktime')
      vim.cmd('silent! bw')
    end,
  })
  vim.cmd('startinsert')
end

-- Toggle quickfix window
function M.toggle_quickfix()
  local is_open = vim.fn.getqflist({ winid = 0 }).winid ~= 0
  vim.cmd(is_open and 'cclose' or 'copen')
end

function M.term_open(toggle, cmd)
  cmd = cmd or os.getenv('SHELL')
  local prefix = 'term://' .. vim.fn.fnamemodify(vim.fn.getcwd(), ':~')
  local suffix = ':' .. cmd

  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    local name = vim.api.nvim_buf_get_name(buf)
    if vim.startswith(name, 'term://') and vim.endswith(name, suffix) then
      if toggle then
        vim.api.nvim_win_close(win, true)
      else
        vim.api.nvim_set_current_win(win)
        vim.cmd('startinsert')
      end
      return
    end
  end

  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local name = vim.api.nvim_buf_get_name(buf)
    if vim.startswith(name, prefix) and vim.endswith(name, ':' .. cmd) then
      vim.cmd('vsplit #' .. buf)
      vim.cmd('startinsert')
      return
    end
  end

  vim.cmd('vsplit | terminal ' .. cmd)
  vim.cmd('startinsert')
end

function M.term_exec()
  local text = require('my.cmd')()
  M.term_open(false)
  vim.api.nvim_paste(text, true, -1)
  vim.api.nvim_input('<CR>')
end

function M.buffer_exec()
  local text = require('my.cmd')()
  vim.cmd('r !' .. text)
end

return M
