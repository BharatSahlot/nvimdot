local M = {}
local map = vim.keymap.set
local neotest = require('neotest')
local nio = require('nio')

local client          -- neotest's client, handed to us through the consumer below
local ready = false   -- rust-analyzer has loaded the project
local pending         -- action requested before that

-- rustaceanvim finds failures by matching panic text. rust-analyzer passes --nocapture,
-- which mixes the panics of parallel tests together, so failures got reported as
-- skipped. Drop the flag and trust cargo's own "test foo ... FAILED" lines instead.
local rust = require('rustaceanvim.neotest')
local rust_adapter = vim.tbl_extend('force', {}, rust)

function rust_adapter.build_spec(args)
	local spec = rust.build_spec(args)
	if spec and spec.command then
		spec.command = vim.tbl_filter(function(arg) return arg ~= '--nocapture' end, spec.command)
	end
	return spec
end

function rust_adapter.results(spec, result)
	local results = rust.results(spec, result)
	if not spec.context.is_cargo_test then return results end
	local ok, output = pcall(require('neotest.lib').files.read, result.output)
	if not ok then return results end

	local names = { ok = 'passed', FAILED = 'failed', ignored = 'skipped' }
	local status = {}
	for line in output:gsub('\27%[[%d;]*m', ''):gmatch('[^\r\n]+') do
		local name, word = line:match('^test (.-) %.%.%. (%a+)')
		if name and names[word] then
			status[name:gsub(' %- should panic$', '')] = names[word]
		end
	end
	for _, pos in spec.context.tree:iter() do
		local found = pos.type == 'test' and status[pos.id:sub(#pos.path + 3)]
		if found then
			results[pos.id] = vim.tbl_extend('force', { output = result.output }, results[pos.id] or {}, { status = found })
		end
	end
	return results
end

neotest.setup({
	adapters = { rust_adapter },
	consumers = {
		config_client = function(c)
			client = c
			return {}
		end,
	},
	summary = {
		open = 'botright vsplit | vertical resize 50',
		mappings = {
			jumpto = { '<CR>', 'i' },
			expand = { '<Tab>', '<2-LeftMouse>' },
		},
	},
})

-- Tests are discovered through rust-analyzer, and neotest doesn't retry if it asks
-- too early. So neotest is only started once rust-analyzer has loaded the project.
function M.on_rust_ready(client_id)
	local lsp = vim.lsp.get_client_by_id(client_id)
	local bufs = lsp and vim.tbl_keys(lsp.attached_buffers) or {}
	nio.run(function()
		client:get_adapters()  -- starts neotest and waits for discovery
		for _, buf in ipairs(bufs) do
			nio.scheduler()
			local path = vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_get_name(buf) or ''
			-- Second project opened later: its files were parsed too early, so reparse
			if path ~= '' and not client:get_position(path) then
				nio.scheduler()
				vim.api.nvim_exec_autocmds('BufWritePost', { group = 'neotest.Client', buffer = buf })
			end
		end
		nio.scheduler()
		ready = true
		local action = pending
		pending = nil
		if action then action() end
	end)
end

local function when_ready(action)
	return function()
		if ready then return action() end
		if #vim.lsp.get_clients({ name = 'rust-analyzer' }) == 0 then
			return vim.notify('Open a Rust file first', vim.log.levels.WARN)
		end
		pending = action
		vim.notify('Waiting for rust-analyzer to load the project...')
	end
end

-- Run tests and show the results panel without leaving the current window
local function run(args)
	neotest.summary.open()
	neotest.run.run(args)
end

local function tmap(lhs, action, desc)
	map('n', lhs, when_ready(action), { desc = desc })
end

tmap('<leader>tt', function() run() end, 'Run nearest test')
tmap('<leader>tf', function() run(vim.fn.expand('%:p')) end, 'Run tests in file')
tmap('<leader>ta', function() run({ suite = true }) end, 'Run all tests')
tmap('<leader>tl', function() neotest.run.run_last() end, 'Rerun last')
tmap('<leader>tx', function() neotest.run.stop() end, 'Stop run')
tmap('<leader>ts', function() neotest.summary.toggle() end, 'Toggle results panel')
tmap('<leader>to', function() neotest.output.open({ enter = true }) end, 'Show test output')
tmap(']t', function() neotest.jump.next() end, 'Next test')
tmap('[t', function() neotest.jump.prev() end, 'Previous test')

return M
