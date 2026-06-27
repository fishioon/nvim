-- Define main config table to be able to use it in scripts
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
-- vim.o.splitbelow              = true
-- vim.o.splitright              = true
vim.o.tabstop                 = 4
vim.o.cmdheight               = 1
vim.o.autocomplete            = false
vim.o.completeopt             = 'menu,menuone,noinsert,fuzzy,popup'
vim.o.autocompletedelay       = 300

require('my.function')
require('my.plugin')
require('my.keymap')

require('vim._core.ui2').enable({
  enable = true,
})
