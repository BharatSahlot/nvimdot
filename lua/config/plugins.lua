local gh = function(x) return 'https://github.com/' .. x end

vim.api.nvim_create_autocmd('PackChanged', {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		if name == 'telescope-fzf-native.nvim' and (kind == 'install' or kind == 'update') then
			vim.system({ 'make' }, { cwd = ev.data.path })
		end
	end,
})

vim.pack.add({
	-- core / libraries
	gh('nvim-mini/mini.nvim'),
	gh('nvim-lua/plenary.nvim'),

	-- ui
	gh('webhooked/kanso.nvim'),
	gh('j-hui/fidget.nvim'),
	gh('SmiteshP/nvim-navic'),
	gh('b0o/incline.nvim'),
	gh('rachartier/tiny-glimmer.nvim'),
	gh('sphamba/smear-cursor.nvim'),
	gh('tris203/precognition.nvim'),

	-- editor
	gh('nvim-treesitter/nvim-treesitter'),
	gh('nvim-telescope/telescope-fzf-native.nvim'),
	gh('nvim-telescope/telescope.nvim'),
	gh('lewis6991/gitsigns.nvim'),
	gh('sindrets/diffview.nvim'),
	gh('NeogitOrg/neogit'),
	gh('error311/wayfinder.nvim'),
	gh('zeioth/garbage-day.nvim'),

	-- lsp
	gh('neovim/nvim-lspconfig'),
	gh('mason-org/mason.nvim'),
	gh('mason-org/mason-lspconfig.nvim'),
	{ src = gh('saghen/blink.cmp'), version = 'v1' },
	gh('oribarilan/lensline.nvim'),
	gh('folke/trouble.nvim'),
	gh('aznhe21/actions-preview.nvim'),
	gh('DNLHC/glance.nvim'),
	gh('rachartier/tiny-inline-diagnostic.nvim'),
	gh('p00f/clangd_extensions.nvim'),
	gh('mrcjkb/rustaceanvim'),

	-- tests
	gh('nvim-neotest/nvim-nio'),
	gh('nvim-neotest/neotest'),

	-- ai
	gh('coder/claudecode.nvim'),
	{ src = gh('olimorris/codecompanion.nvim'), version = vim.version.range('^20.0.0') },
})
