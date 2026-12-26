local map = vim.keymap.set

-- Claude Code IDE integration. `claude` started inside nvim (<leader>ac) connects
-- automatically; one running in another tmux pane can connect with `/ide`.
require('claudecode').setup()

map('n', '<leader>ac', '<cmd>ClaudeCode<CR>', { desc = 'Toggle Claude' })
map('n', '<leader>af', '<cmd>ClaudeCodeFocus<CR>', { desc = 'Focus Claude' })
map('n', '<leader>ar', '<cmd>ClaudeCode --resume<CR>', { desc = 'Resume Claude session' })
map('n', '<leader>aC', '<cmd>ClaudeCode --continue<CR>', { desc = 'Continue last Claude session' })
map('n', '<leader>am', '<cmd>ClaudeCodeSelectModel<CR>', { desc = 'Select Claude model' })
map('n', '<leader>ab', '<cmd>ClaudeCodeAdd %<CR>', { desc = 'Add buffer to Claude' })
map('x', '<leader>as', '<cmd>ClaudeCodeSend<CR>', { desc = 'Send selection to Claude' })
map('n', '<leader>aa', '<cmd>ClaudeCodeDiffAccept<CR>', { desc = 'Accept Claude diff' })
map('n', '<leader>ad', '<cmd>ClaudeCodeDiffDeny<CR>', { desc = 'Reject Claude diff' })

-- Add the file under the cursor in mini.files
vim.api.nvim_create_autocmd('FileType', {
	pattern = 'minifiles',
	callback = function(ev)
		map('n', '<leader>as', '<cmd>ClaudeCodeTreeAdd<CR>', { buffer = ev.buf, desc = 'Add file to Claude' })
	end,
})

-- Floating chat + inline diffs, for asking about code while writing it. Talks to
-- Claude Code through `claude-agent-acp` (npm i -g @agentclientprotocol/claude-agent-acp).
-- Separate from the claudecode.nvim session above.
require('codecompanion').setup({
	adapters = {
		acp = {
			-- Haiku at low effort: faster and cheaper for small inline edits
			claude_haiku = function()
				return require('codecompanion.adapters').extend('claude_code', {
					name = 'claude_haiku',
					formatted_name = 'Claude Haiku',
					defaults = {
						session_config_options = { model = 'haiku', thought_level = 'low' },
					},
				})
			end,
		},
	},
	interactions = {
		chat = { adapter = 'claude_code' },
		inline = { adapter = 'claude_haiku' },
	},
	display = {
		chat = { window = { layout = 'float', width = 0.7, height = 0.8, border = 'rounded' } },
	},
})

map('n', '<leader>aq', '<cmd>CodeCompanionChat Toggle<CR>', { desc = 'Toggle Claude chat' })
map('x', '<leader>aq', '<cmd>CodeCompanionChat Add<CR>', { desc = 'Add selection to Claude chat' })
-- `:` rather than <cmd> so visual mode passes the selected range
map({ 'n', 'x' }, '<leader>ae', ':CodeCompanion<CR>', { silent = true, desc = 'Ask Claude to edit (inline diff)' })

-- Pick up edits made outside nvim (Claude in another tmux pane, git, builds)
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold' }, {
	callback = function()
		if vim.fn.getcmdwintype() == '' then vim.cmd('checktime') end
	end,
})
