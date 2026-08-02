vim.pack.add({ 'https://github.com/nvim-mini/mini.nvim' })

vim.schedule(function()
  require('mini.surround').setup()
  require('mini.pairs').setup()
  require('mini.diff').setup()
  -- require('mini.git').setup()

  local pick = require('mini.pick')
  local extra = require('mini.extra')
  pick.setup()
  extra.setup()

  pick.registry.projects = function()
    local cwd = vim.fn.expand('~/git')
    local choose = function(item)
      vim.schedule(function() pick.builtin.files(nil, { source = { cwd = item.path } }) end)
    end
    return extra.pickers.explorer({ cwd = cwd }, { source = { choose = choose } })
  end

  -- vim.diagnostic.config({ virtual_text = true })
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
vim.api.nvim_create_user_command('SSH', function(opts)
  vim.cmd('tabnew | terminal ssh ' .. opts.args)
  vim.cmd.startinsert()
end, {
  nargs = '+',
  complete = 'file',
  desc = 'SSH to host in new tab',
})

local config_group = vim.api.nvim_create_augroup('my.config', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
  group = config_group,
  pattern = { 'c', 'lua', 'javascript', 'yaml', 'helm', 'json' },
  desc = 'Use two-space indentation',
  command = 'setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab',
})

vim.api.nvim_create_autocmd('TabNewEntered', {
  group = config_group,
  desc = 'Use Git root as tab-local working directory',
  callback = function()
    vim.schedule(vim.cmd.Gcd)
  end,
})
