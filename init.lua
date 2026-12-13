-- Disable unused remote-plugin providers.
vim.g.loaded_perl_provider    = 0
vim.g.loaded_node_provider    = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider    = 0

vim.g.mapleader               = ' '
vim.o.mouse                   = 'a'
vim.o.cursorline              = true
vim.o.number                  = true
vim.o.relativenumber          = true
vim.o.signcolumn              = 'number'
vim.o.ignorecase              = true
vim.o.smartcase               = true
vim.o.laststatus              = 3
vim.o.completeopt             = 'menuone,noinsert,fuzzy,popup'

require('my.plugin')
require('my.keymap')

vim.lsp.config('gopls', {
  cmd = { 'gopls' },
  filetypes = { 'go', 'gomod', 'gowork' },
  root_markers = { 'go.work', 'go.mod', '.git' },
})

vim.lsp.enable('gopls')

require('vim._core.ui2').enable()
