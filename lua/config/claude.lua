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

-- Pick up edits made outside nvim (Claude in another tmux pane, git, builds)
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold' }, {
	callback = function()
		if vim.fn.getcmdwintype() == '' then vim.cmd('checktime') end
	end,
})
