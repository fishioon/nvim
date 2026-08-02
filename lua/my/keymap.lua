local config = require('my.function')

local function nmap_leader(suffix, rhs, desc)
  vim.keymap.set('n', '<Leader>' .. suffix, rhs, { desc = desc })
end

local function keymap_all(lhs, rhs)
  vim.keymap.set('t', lhs, '<C-\\><C-N>' .. rhs)
  vim.keymap.set('i', lhs, '<Esc>' .. rhs)
  vim.keymap.set('n', lhs, rhs)
end

for i = 1, 9 do
  vim.keymap.set('n', '<space>' .. i, i .. 'gt', { desc = 'Go to tab ' .. i })
end
keymap_all('<C-j>', '<C-w>w')
keymap_all('<C-k>', '<C-w>W')

vim.keymap.set('n', '<D-s>', '<Cmd>silent! write<CR>')
vim.keymap.set('i', '<D-s>', '<Esc><Cmd>silent! update<CR>')
vim.keymap.set('t', '<D-s>', '<C-\\><C-N>')

nmap_leader('d', '<cmd>Gcd<cr>', "Change directory to git root")
nmap_leader('D', '<cmd>silent tcd %:h<cr>', "Change directory to file dir")

vim.keymap.set('n', "<Leader>n", '<C-w>gf', { desc = "New tab with under file" })

vim.keymap.set('x', '<D-c>', '"+y', { desc = 'MacOS copy' })
vim.keymap.set('n', '<D-c>', '"+Y', { desc = 'MacOS copy' })
vim.keymap.set('i', '<D-c>', '<C-o>"+Y', { desc = 'MacOS copy' })
vim.keymap.set('n', '<leader>=', 'gggqG')
-- Shorter version of the most frequent way of going outside of terminal window
vim.keymap.set('t', '<C-h>', [[<C-\><C-N><C-w>h]])

-- Leader mappings ============================================================

-- e is for 'explore' and 'edit'
local function explore_directory(path)
  require('mini.extra').pickers.explorer({ cwd = path })
end

nmap_leader('ed', function() explore_directory(vim.fn.getcwd()) end, 'Directory')
nmap_leader('ef', function()
  local path = vim.api.nvim_buf_get_name(0)
  explore_directory(path == '' and vim.fn.getcwd() or vim.fs.dirname(path))
end, 'File directory')
local config_dir = vim.fn.stdpath('config') .. '/lua/my'
nmap_leader('ec', function() explore_directory(config_dir) end, 'Neovim config')
nmap_leader('ek', function() vim.cmd.edit(vim.fn.fnameescape(config_dir .. '/keymap.lua')) end, 'Neovim keymaps')
nmap_leader('eq', config.toggle_quickfix, 'Quickfix')
vim.keymap.set({ 'n', 't' }, '<D-j>', function() config.term_open(true) end, { desc = 'Toggle terminal' })
nmap_leader('cc', function() config.term_open(true, 'claude --dangerously-skip-permissions') end, 'Toggle claude')
nmap_leader('cx', function() config.term_open(true, 'codex --dangerously-bypass-approvals-and-sandbox') end, 'Toggle codex')
vim.keymap.set({ 'n', 't' }, '<D-l>', function()
  config.term_open(true, 'codex --dangerously-bypass-approvals-and-sandbox')
end, { desc = 'Toggle codex' })

nmap_leader('ss', config.term_exec, 'Toggle terminal command')
nmap_leader('sb', config.buffer_exec, 'Toggle terminal command')

-- f is for 'fuzzy find'
nmap_leader(' ', '<Cmd>Pick files<CR>', 'Files')
nmap_leader('/', '<Cmd>Pick grep_live<CR>', 'Grep live')
nmap_leader(';', '<Cmd>Pick history scope=":"<CR>', '":" history')
nmap_leader('f/', '<Cmd>Pick history scope="/"<CR>', '"/" history')
nmap_leader('fa', '<Cmd>Pick git_hunks scope="staged"<CR>', 'Added hunks (all)')
nmap_leader('fA', '<Cmd>Pick git_hunks path="%" scope="staged"<CR>', 'Added hunks (current)')
nmap_leader('fb', '<Cmd>Pick buffers<CR>', 'Buffers')
nmap_leader('fc', '<Cmd>Pick git_commits<CR>', 'Commits (all)')
nmap_leader('fC', '<Cmd>Pick git_commits path="%"<CR>', 'Commits (current)')
nmap_leader('fd', '<Cmd>Pick diagnostic scope="all"<CR>', 'Diagnostic workspace')
nmap_leader('fD', '<Cmd>Pick diagnostic scope="current"<CR>', 'Diagnostic buffer')
nmap_leader('ff', '<Cmd>Pick files<CR>', 'Files')
nmap_leader('fw', '<Cmd>Pick grep pattern="<cword>"<CR>', 'Grep current word')
nmap_leader('fh', '<Cmd>Pick help<CR>', 'Help tags')
nmap_leader('fH', '<Cmd>Pick hl_groups<CR>', 'Highlight groups')
nmap_leader('fl', '<Cmd>Pick buf_lines scope="all"<CR>', 'Lines (all)')
nmap_leader('fL', '<Cmd>Pick buf_lines scope="current"<CR>', 'Lines (current)')
nmap_leader('fm', '<Cmd>Pick git_hunks<CR>', 'Modified hunks (all)')
nmap_leader('fM', '<Cmd>Pick git_hunks path="%"<CR>', 'Modified hunks (current)')
nmap_leader('fr', '<Cmd>Pick resume<CR>', 'Resume')
nmap_leader('fp', '<Cmd>Pick projects<CR>', 'Projects')
nmap_leader('fR', '<Cmd>Pick lsp scope="references"<CR>', 'References (LSP)')
nmap_leader('fs', '<Cmd>Pick lsp scope="workspace_symbol"<CR>', 'Symbols workspace (LSP)')
nmap_leader('fS', '<Cmd>Pick lsp scope="document_symbol"<CR>', 'Symbols buffer (LSP)')
nmap_leader('fv', '<Cmd>Pick visit_paths cwd=""<CR>', 'Visit paths (all)')
nmap_leader('fV', '<Cmd>Pick visit_paths<CR>', 'Visit paths (cwd)')
