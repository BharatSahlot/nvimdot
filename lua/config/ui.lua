-- Set explicitly so nvim doesn't auto-detect it from the terminal after startup.
-- That detection makes kanso `hi clear` and reload without a ColorScheme event,
-- which wipes plugin highlights (tiny-inline-diagnostic, trouble, glance, ...).
vim.o.background = 'dark'

require('kanso').setup({
	transparent = true,
	overrides = function(colors)
		return {
			WinSeparator = { fg = colors.palette.gray },
		}
	end,
})
vim.cmd('colorscheme kanso-zen')

vim.api.nvim_create_autocmd('OptionSet', {
      pattern = 'background',
      callback = function() vim.api.nvim_exec_autocmds('ColorScheme', {}) end,
})

vim.opt.fillchars = {
	vert = '│',
	horiz = '─',
	horizup = '┴',
	horizdown = '┬',
	vertleft = '┤',
	vertright = '├',
	verthoriz = '┼',
}

require('mini.statusline').setup()
require('fidget').setup()

-- Breadcrumbs in the winbar
require('nvim-navic').setup({ lsp = { auto_attach = true } })
vim.o.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"

-- Floating filename in the top-right of each window
require('incline').setup({
	window = {
		padding = 0,
		margin = { horizontal = 0, vertical = 0 },
	},
	render = function(props)
		local filename = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ':t')
		if filename == '' then
			filename = '[No Name]'
		end
		local modified = vim.bo[props.buf].modified
		return {
			' ',
			{ filename, gui = modified and 'bold,italic' or 'bold' },
			' ',
			guibg = '#44406e',
		}
	end,
})

require('tiny-glimmer').setup({
	overwrite = {
		undo = { enabled = true },
		redo = { enabled = true },
	},
	animations = {
		fade = {
			from_color = 'DiffDelete',
			to_color = 'DiffAdd',
		},
	},
})

-- require('smear_cursor').setup()
require('precognition').setup({ startVisible = false })
vim.keymap.set('n', '<leader>p', '<cmd>Precognition peek<CR>', { desc = 'Peek motions (precognition)' })
