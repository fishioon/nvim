local M = {}

vim.pack.add({
  'https://github.com/nvim-mini/mini.nvim',
})

local configured = {}

local function setup(name)
  if configured[name] then return configured[name] end
  local module = require('mini.' .. name)
  module.setup()
  configured[name] = module
  return module
end

setup('surround')
setup('pairs')

local pick, extra

function M.pick()
  if pick then return pick, extra end

  setup('icons')
  local loaded_pick = setup('pick')
  local loaded_extra = setup('extra')

  loaded_pick.registry.projects = function()
    local cwd = vim.fn.expand('~/git')
    local choose = function(item)
      vim.schedule(function() loaded_pick.builtin.files(nil, { source = { cwd = item.path } }) end)
    end
    return loaded_extra.pickers.explorer({ cwd = cwd }, { source = { choose = choose } })
  end

  loaded_pick.registry.smart_files = function()
    local show_with_icons = function(buf_id, items, query) loaded_pick.default_show(buf_id, items, query,
        { show_icons = true }) end
    local cmd = { 'rg', '--files', '--color=never', '--sortr=modified' }
    local cur_file = vim.fn.expand('%:t')
    if cur_file ~= '' then table.insert(cmd, '--glob=!' .. cur_file) end
    return loaded_pick.builtin.cli({ command = cmd }, { source = { show = show_with_icons } })
  end

  pick, extra = loaded_pick, loaded_extra
  return pick, extra
end

local git

function M.git()
  if not git then git = setup('git') end
  return git
end

local diff

function M.diff()
  if not diff then diff = setup('diff') end
  return diff
end

local bufremove

function M.bufremove()
  if not bufremove then bufremove = require('mini.bufremove') end
  return bufremove
end

local config_group = vim.api.nvim_create_augroup('my.config', { clear = true })

local function lazy_command(name, load)
  if vim.fn.exists(':' .. name) == 2 then return end
  vim.api.nvim_create_autocmd('CmdUndefined', {
    group = config_group,
    pattern = name,
    once = true,
    callback = load,
  })
end

lazy_command('Pick', M.pick)
lazy_command('Git', M.git)

vim.schedule(function()
  local deferred = {
    M.diff,
    M.git,
    M.pick,
    M.bufremove,
    function() vim.diagnostic.config({ virtual_text = true }) end,
  }

  for _, load in ipairs(deferred) do
    local ok, err = pcall(load)
    if not ok then vim.notify('Deferred config failed: ' .. err, vim.log.levels.ERROR) end
  end
end)

vim.api.nvim_create_user_command('Gcd', function()
  local root = vim.fs.root(0, '.git') or vim.fn.getcwd()
  vim.cmd.tcd(vim.fn.fnameescape(root))
end, {
  desc = 'Change tab directory to Git root',
})
vim.api.nvim_create_user_command('CopyName', 'let @+ = expand("%:p")', {
  desc = 'Copy current file path',
})
vim.api.nvim_create_user_command('JJ', 'silent tabfirst | silent edit ~/Documents/note/tmp.md | silent tcd %:h', {
  desc = 'Open temporary notes',
})
vim.api.nvim_create_user_command('SSH', function(opts)
  local ssh_cmd = 'ssh ' .. opts.args
  vim.cmd('tabnew | terminal ' .. ssh_cmd)
  vim.cmd.startinsert()
end, {
  nargs = '+',
  complete = 'file',
  desc = 'SSH to host in new tab',
})

vim.api.nvim_create_autocmd('FileType', {
  group = config_group,
  pattern = { 'c', 'lua', 'javascript', 'yaml', 'helm', 'json' },
  desc = 'Use two-space indentation',
  callback = function(args)
    local bo = vim.bo[args.buf]
    bo.tabstop = 2
    bo.shiftwidth = 2
    bo.softtabstop = 2
    bo.expandtab = true
  end,
})

vim.api.nvim_create_autocmd('TabNewEntered', {
  group = config_group,
  desc = 'Use Git root as tab-local working directory',
  callback = function() vim.cmd.Gcd() end,
})

return M
