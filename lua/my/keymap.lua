local config = require('my.function')
local plugins = require('my.plugin')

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

-- b is for 'buffer'
nmap_leader('ba', '<Cmd>b#<CR>', 'Alternate')
nmap_leader('bd', function() plugins.bufremove().delete() end, 'Delete')
nmap_leader('bD', function() plugins.bufremove().delete(0, true) end, 'Delete!')
nmap_leader('bs', config.new_scratch_buffer, 'Scratch')
nmap_leader('bw', function() plugins.bufremove().wipeout() end, 'Wipeout')
nmap_leader('bW', function() plugins.bufremove().wipeout(0, true) end, 'Wipeout!')

-- e is for 'explore' and 'edit'
local function explore_directory(path)
  local _, mini_extra = plugins.pick()
  mini_extra.pickers.explorer({ cwd = path })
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
nmap_leader(' ', '<Cmd>Pick smart_files<CR>', 'Smart Files')
nmap_leader('/', '<Cmd>Pick grep_live<CR>', 'Grep live')
nmap_leader(';', '<Cmd>Pick history scope=":"<CR>', '":" history')
nmap_leader('f/', '<Cmd>Pick history scope="/"<CR>', '"/" history')
nmap_leader('f:', '<Cmd>Pick history scope=":"<CR>', '":" history')
nmap_leader('f;', '<Cmd>Pick history scope=":"<CR>', '":" history')
nmap_leader('fa', '<Cmd>Pick git_hunks scope="staged"<CR>', 'Added hunks (all)')
nmap_leader('fA', '<Cmd>Pick git_hunks path="%" scope="staged"<CR>', 'Added hunks (current)')
nmap_leader('fb', '<Cmd>Pick buffers<CR>', 'Buffers')
nmap_leader('fc', '<Cmd>Pick git_commits<CR>', 'Commits (all)')
nmap_leader('fC', '<Cmd>Pick git_commits path="%"<CR>', 'Commits (current)')
nmap_leader('fd', '<Cmd>Pick diagnostic scope="all"<CR>', 'Diagnostic workspace')
nmap_leader('fD', '<Cmd>Pick diagnostic scope="current"<CR>', 'Diagnostic buffer')
nmap_leader('ff', '<Cmd>Pick files<CR>', 'Files')
nmap_leader('fg', '<Cmd>Pick grep_live<CR>', 'Grep live')
nmap_leader('fw', '<Cmd>Pick grep pattern="<cword>"<CR>', 'Grep current word')
nmap_leader('fG', '<Cmd>Pick grep pattern="<cword>"<CR>', 'Grep current word')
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

-- g is for git
local git_log_cmd = [[Git log --pretty=format:\%h\ \%as\ │\ \%s --topo-order]]
nmap_leader('ga', '<Cmd>Git diff --cached<CR>', 'Added diff')
nmap_leader('gA', '<Cmd>Git diff --cached -- %<CR>', 'Added diff buffer')
nmap_leader('gc', '<Cmd>Git commit<CR>', 'Commit')
nmap_leader('gC', '<Cmd>Git commit --amend<CR>', 'Commit amend')
nmap_leader('gd', '<Cmd>Git diff<CR>', 'Diff')
nmap_leader('gD', '<Cmd>Git diff -- %<CR>', 'Diff buffer')
nmap_leader('gg', config.open_lazygit, 'Git tab')
nmap_leader('gl', '<Cmd>' .. git_log_cmd .. '<CR>', 'Log')
nmap_leader('gL', '<Cmd>' .. git_log_cmd .. ' --follow -- %<CR>', 'Log buffer')
nmap_leader('go', function()
  local diff = plugins.diff()
  vim.schedule(diff.toggle_overlay)
end, 'Toggle overlay')
nmap_leader('gs', function() plugins.git().show_at_cursor() end, 'Show at cursor')
vim.keymap.set('x', '<Leader>gs', function() plugins.git().show_at_cursor() end, { desc = 'Show at selection' })

-- L is for Lua
nmap_leader('LL', '<Cmd>luafile %<CR><Cmd>echo "Sourced lua"<CR>', 'Source buffer')
nmap_leader('Lx', config.execute_lua_line, 'Execute Lua line')

vim.keymap.set('n', '<C-W>:', function()
  vim.ui.input({
    prompt = '(capture) :',
    completion = 'command',
  }, function(input)
    if input == '' or input == nil then return end
    local output = vim.api.nvim_exec2(input, { output = true }).output
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(output, '\n'))
    vim.api.nvim_open_win(buf, true, {
      height = vim.o.cmdwinheight,
      split = 'below',
      win = 0,
    })
  end)
end)
