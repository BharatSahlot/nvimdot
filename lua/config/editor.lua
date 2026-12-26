local map = vim.keymap.set

-- Files -----------------------------------------------------------------------

require('mini.files').setup({
	mappings = {
		go_in = '<Right>',
		go_in_plus = '<CR>',
		go_out = '<Left>',
		go_out_plus = '<BS>',
		reset = '',
	},
	windows = {
		preview = true,
		width_preview = 50,
	},
})
map('n', '<leader>ff', function() MiniFiles.open() end, { desc = 'File explorer' })

-- Pickers ---------------------------------------------------------------------

local center_window_config = function()
	local height = math.floor(0.618 * vim.o.lines)
	local width = math.floor(0.618 * vim.o.columns)
	return {
		anchor = 'NW', height = height, width = width,
		row = math.floor(0.5 * (vim.o.lines - height)),
		col = math.floor(0.5 * (vim.o.columns - width)),
	}
end

require('mini.pick').setup({ window = { config = center_window_config } })
require('mini.extra').setup()
-- Every vim.ui.select (code actions, LSP menu, ...) opens in mini.pick
vim.ui.select = MiniPick.ui_select

require('telescope').setup({
	pickers = {
		find_files = { theme = 'dropdown' },
		live_grep = { theme = 'dropdown' },
		keymaps = { theme = 'dropdown' },
		diagnostics = {
			theme = 'dropdown',
			wrap_results = true,  -- wrap long messages in the results list
			line_width = 'full',  -- don't truncate the message column
		},
	},
})
require('telescope').load_extension('fzf')

map('n', '<leader>fs', '<cmd>Telescope find_files<CR>', { desc = 'Find files' })
map('n', '<leader>fg', '<cmd>Telescope live_grep<CR>', { desc = 'Grep project' })
map('n', '<leader>b', function()
	MiniPick.builtin.buffers({}, { window = { config = { width = 40, height = 20 } } })
end, { desc = 'Buffers' })
map('n', '<leader>?', '<cmd>Telescope keymaps<CR>', { desc = 'Search keymaps' })

-- Git -------------------------------------------------------------------------

require('gitsigns').setup({ current_line_blame = true, sign_priority = 20 })
require('diffview').setup()
require('neogit').setup()
map('n', '<leader>g', '<cmd>Neogit<CR>', { desc = 'Git (stage, commit, push)' })

-- Misc ------------------------------------------------------------------------

require('wayfinder').setup()
-- require('garbage-day').setup()

-- Keymap hints: pause after a prefix key to see what can follow it -------------

local miniclue = require('mini.clue')
miniclue.setup({
	triggers = {
		{ mode = 'n', keys = '<Leader>' },
		{ mode = 'x', keys = '<Leader>' },
		{ mode = 'n', keys = 'g' },
		{ mode = 'x', keys = 'g' },
		{ mode = 'n', keys = '[' },
		{ mode = 'n', keys = ']' },
		{ mode = 'n', keys = '`' },
		{ mode = 'n', keys = '"' },
		{ mode = 'n', keys = '<C-w>' },
		{ mode = 'n', keys = 'z' },
	},
	clues = {
		{ mode = 'n', keys = '<Leader>a', desc = '+Claude' },
		{ mode = 'x', keys = '<Leader>a', desc = '+Claude' },
		{ mode = 'n', keys = '<Leader>c', desc = '+C++' },
		{ mode = 'x', keys = '<Leader>c', desc = '+C++' },
		{ mode = 'n', keys = '<Leader>d', desc = '+Diagnostics' },
		{ mode = 'n', keys = '<Leader>f', desc = '+Find' },
		{ mode = 'n', keys = '<Leader>t', desc = '+Tests' },
		{ mode = 'n', keys = 'gr', desc = '+LSP' },
		miniclue.gen_clues.g(),
		miniclue.gen_clues.square_brackets(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows(),
		miniclue.gen_clues.z(),
	},
	window = { delay = 300 },
})
