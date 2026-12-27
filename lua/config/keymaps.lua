-- Set our leader keybinding to space
-- Anywhere you see <leader> in a keymapping specifies the space key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Remove search highlights after searching
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Remove search highlights" })

-- Exit Vim's terminal mode
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- OPTIONAL: Disable arrow keys in normal mode
-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- Better window navigation
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- Easily split windows
vim.keymap.set("n", "<leader>wv", ":vsplit<cr>", { desc = "[W]indow Split [V]ertical" })
vim.keymap.set("n", "<leader>wh", ":split<cr>", { desc = "[W]indow Split [H]orizontal" })

-- Stay in indent mode
vim.keymap.set("v", "<", "<gv", { desc = "Indent left in visual mode" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right in visual mode" })

-- windows
vim.keymap.set("n", "<leader><left>", ":vertical resize +20<cr>")
vim.keymap.set("n", "<leader><right>", ":vertical resize -20<cr>")
vim.keymap.set("n", "<leader><up>", ":resize +10<cr>")
vim.keymap.set("n", "<leader><down>", ":resize -10<cr>")

-- Make pasting ignore delete and cut command's and paste most recent yank,
-- while still pasting text copied from other apps and honouring explicit registers ("ap)
local function paste(key)
	return function()
		local clip = vim.fn.getreg("+")
		-- registers 1 and - hold the last delete: if the clipboard matches, it came from a delete
		if vim.v.register == "+" and (clip == vim.fn.getreg("1") or clip == vim.fn.getreg("-")) then
			return '"0' .. key
		end
		return key
	end
end
vim.keymap.set("n", "p", paste("p"), { expr = true, desc = "Paste (ignores deletes)" })
vim.keymap.set("n", "P", paste("P"), { expr = true, desc = "Paste before (ignores deletes)" })

-- Copy the path of the current file with the line number
local function yank_path(format)
	return function()
		local path = vim.fn.expand(format) .. "#L" .. vim.fn.line(".")
		vim.fn.setreg("+", path)
		vim.notify("Copied " .. path)
	end
end
vim.keymap.set("n", "<leader>yf", yank_path("%:."), { desc = "[Y]ank Relative [F]ile Path" })
vim.keymap.set("n", "<leader>yp", yank_path("%:p"), { desc = "[Y]ank Absolute [P]ath" })

-- Git UI
vim.keymap.set("n", "<leader>gg", function()
	require("config.lazygit").open()
end, { desc = "[G]it Lazy[G]it" })
