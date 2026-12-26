-- Leader must be set before any <leader> mapping is created
vim.g.mapleader = '\''

vim.opt.number = true
vim.opt.autoindent = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.signcolumn = 'yes'
vim.opt.laststatus = 3

require('config.plugins')  -- vim.pack list + build hooks
require('config.ui')       -- colorscheme, statusline, winbar, animations
require('config.editor')   -- files, pickers, git, keymap hints
require('config.lsp')      -- LSP, diagnostics, C++ helpers
require('config.tests')    -- test runner and results panel
require('config.claude')   -- Claude Code integration, external-change reload
