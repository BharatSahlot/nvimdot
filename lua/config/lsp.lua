local map = vim.keymap.set

require('mason').setup()
require('mason-lspconfig').setup()

-- Installed with rustup (`rustup component add rust-analyzer`) so it matches the
-- compiler. rustaceanvim starts it (don't vim.lsp.enable it too, or two copies run);
-- it also provides the neotest adapter used in tests.lua.
vim.g.rustaceanvim = {
	tools = {
		on_initialized = function(_, client_id) require('config.tests').on_rust_ready(client_id) end,
	},
	server = {
		default_settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } },
	},
}

-- Format Rust files with rustfmt (through rust-analyzer) on save.
-- `:noautocmd w` saves without formatting.
vim.api.nvim_create_autocmd('BufWritePre', {
	group = vim.api.nvim_create_augroup('rust_format_on_save', { clear = true }),
	pattern = '*.rs',
	callback = function(args)
		vim.lsp.buf.format({ bufnr = args.buf, name = 'rust-analyzer', timeout_ms = 2000 })
	end,
})

require('blink.cmp').setup({
	keymap = { preset = 'enter' },
})

-- Reference counts next to functions
require('lensline').setup({
	profiles = {
		{
			name = 'minimal',
			style = {
				placement = 'inline',
				prefix = '',
			},
			providers = {
				{ name = 'usages', enabled = true, include = { 'refs' }, event = { 'LspAttach', 'BufWritePost' } },
			},
		},
	},
})

-- Diagnostics -----------------------------------------------------------------

vim.diagnostic.config({
	virtual_lines = false,
	virtual_text = false,  -- drawn by tiny-inline-diagnostic instead
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = '▌',
			[vim.diagnostic.severity.WARN] = '▌',
			[vim.diagnostic.severity.HINT] = '▌',
			[vim.diagnostic.severity.INFO] = '▌',
		},
	},
})

-- Inline diagnostics: every line shows its diagnostic, the cursor line shows the
-- full wrapped message. If the arrows show up as boxes, use preset = 'nonerdfont'.
require('tiny-inline-diagnostic').setup({
	preset = 'minimal',
	options = {
		show_source = { enabled = true },  -- clang vs clang-tidy
		multilines = { enabled = true },
		show_all_diags_on_cursorline = true,
		overflow = { mode = 'wrap' },
	},
})

require('trouble').setup({
	focus = true,
	win = { wo = { wrap = true } },  -- wrap long clang errors instead of cutting them off
})

map('n', '<leader>dl', function()
	vim.diagnostic.open_float({ scope = 'line', border = 'rounded', source = true })
end, { desc = 'Line diagnostics (full message)' })
map('n', '<leader>dd', '<cmd>Trouble diagnostics toggle filter.buf=0<CR>', { desc = 'File diagnostics (panel)' })
map('n', '<leader>dD', '<cmd>Trouble diagnostics toggle<CR>', { desc = 'Project diagnostics (panel)' })
map('n', '<leader>df', '<cmd>Telescope diagnostics bufnr=0<CR>', { desc = 'File diagnostics (picker)' })
map('n', '<leader>dF', '<cmd>Telescope diagnostics<CR>', { desc = 'Project diagnostics (picker)' })

-- LSP navigation --------------------------------------------------------------
-- Built-in gr* mappings, rerouted to Telescope so results come up in a list.
-- Press `gr` and pause to see them all.

require('actions-preview').setup()
local code_actions = require('actions-preview').code_actions

map('n', 'gd', '<cmd>Telescope lsp_definitions<CR>', { desc = 'Definition (toggles decl/def in C++)' })
map('n', 'gD', vim.lsp.buf.declaration, { desc = 'Declaration' })
map('n', 'grr', '<cmd>Telescope lsp_references<CR>', { desc = 'References' })
map('n', 'gri', '<cmd>Telescope lsp_implementations<CR>', { desc = 'Implementations' })
map('n', 'grt', '<cmd>Telescope lsp_type_definitions<CR>', { desc = 'Type definition' })
map('n', 'grc', '<cmd>Telescope lsp_incoming_calls<CR>', { desc = 'Incoming calls' })
map('n', 'grC', '<cmd>Telescope lsp_outgoing_calls<CR>', { desc = 'Outgoing calls' })
map({ 'n', 'x' }, 'gra', code_actions, { desc = 'Code actions (with preview)' })
map('n', 'grl', '<cmd>Trouble lsp toggle<CR>', { desc = 'All LSP locations (panel)' })

-- Peek window: browse and edit locations without leaving the current spot
require('glance').setup({ use_trouble_qf = true })
map('n', 'gR', '<cmd>Glance references<CR>', { desc = 'Peek references' })
map('n', 'gM', '<cmd>Glance implementations<CR>', { desc = 'Peek implementations' })
map('n', 'gY', '<cmd>Glance type_definitions<CR>', { desc = 'Peek type definition' })

-- One menu for everything, for when you don't remember the key
local lsp_actions = {
	{ 'Definition',                'Telescope lsp_definitions' },
	{ 'Declaration',               vim.lsp.buf.declaration },
	{ 'Implementations',           'Telescope lsp_implementations' },
	{ 'References',                'Telescope lsp_references' },
	{ 'Type definition',           'Telescope lsp_type_definitions' },
	{ 'Incoming calls',            'Telescope lsp_incoming_calls' },
	{ 'Outgoing calls',            'Telescope lsp_outgoing_calls' },
	{ 'Document symbols',          'Telescope lsp_document_symbols' },
	{ 'Workspace symbols',         'Telescope lsp_dynamic_workspace_symbols' },
	{ 'Code actions',              code_actions },
	{ 'Rename',                    vim.lsp.buf.rename },
	{ 'Hover',                     vim.lsp.buf.hover },
	{ 'Peek definition',           'Glance definitions' },
	{ 'Peek references',           'Glance references' },
	{ 'Peek implementations',      'Glance implementations' },
	{ 'All locations (panel)',     'Trouble lsp toggle' },
	{ 'C++: switch header/source', 'ClangdSwitchSourceHeader' },
	{ 'C++: type hierarchy',       'ClangdTypeHierarchy' },
	{ 'C++: symbol info',          'ClangdSymbolInfo' },
	{ 'C++: AST of line',          'ClangdAST' },
}
map('n', '<leader>l', function()
	vim.ui.select(lsp_actions, {
		prompt = 'LSP',
		format_item = function(item) return item[1] end,
	}, function(item)
		if not item then return end
		if type(item[2]) == 'string' then vim.cmd(item[2]) else item[2]() end
	end)
end, { desc = 'LSP actions menu' })

-- C++ (clangd_extensions provides the Clangd* commands) ------------------------

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not (client and client.name == 'clangd') then return end
		local function bmap(mode, lhs, rhs, desc)
			map(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
		end
		bmap('n', '<leader>o', '<cmd>ClangdSwitchSourceHeader<CR>', 'Switch header/source')
		bmap('n', '<leader>ct', '<cmd>ClangdTypeHierarchy<CR>', 'Type hierarchy')
		bmap('n', '<leader>ci', '<cmd>ClangdSymbolInfo<CR>', 'Symbol info')
		bmap('n', '<leader>ca', '<cmd>ClangdAST<CR>', 'AST of current line')
		bmap('x', '<leader>ca', ':ClangdAST<CR>', 'AST of selection')
		bmap('n', '<leader>cm', '<cmd>ClangdMemoryUsage<CR>', 'clangd memory usage')
	end,
})
