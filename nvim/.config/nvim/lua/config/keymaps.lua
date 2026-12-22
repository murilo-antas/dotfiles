-- Move to window using the <ctrl> hjkl keys
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Go to window below" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Go to window above" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Terminal
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
vim.keymap.set("t", "<C-h>", "<C-\\><C-w>h", { desc = "Go to left window" })
vim.keymap.set("t", "<C-j>", "<C-\\><C-w>j", { desc = "Go to window below" })
vim.keymap.set("t", "<C-k>", "<C-\\><C-w>k", { desc = "Go to window above" })
vim.keymap.set("t", "<C-l>", "<C-\\><C-w>l", { desc = "Go to right window" })

-- File / quit / directory browser
vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })
vim.keymap.set("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })
vim.keymap.set("n", "-", "<Plug>(nvim-dir-up)", { desc = "Open parent directory" })

-- Buffer deletion helper that preserves window layout
local function bufdelete(buf)
	buf = buf or vim.api.nvim_get_current_buf()
	if not vim.api.nvim_buf_is_valid(buf) then
		return
	end
	if vim.bo[buf].modified then
		vim.notify(("Buffer %d has unsaved changes"):format(buf), vim.log.levels.WARN)
		return
	end

	local wins = vim.fn.win_findbuf(buf)
	if #wins > 0 then
		local replacement
		local alt = vim.fn.bufnr("#")
		if alt > 0 and alt ~= buf and vim.api.nvim_buf_is_valid(alt) and vim.bo[alt].buflisted then
			replacement = alt
		else
			for _, b in ipairs(vim.api.nvim_list_bufs()) do
				if b ~= buf and vim.api.nvim_buf_is_valid(b) and vim.bo[b].buflisted then
					replacement = b
					break
				end
			end
		end
		if not replacement then
			replacement = vim.api.nvim_create_buf(true, false)
		end
		for _, win in ipairs(wins) do
			if vim.api.nvim_win_is_valid(win) then
				vim.api.nvim_win_set_buf(win, replacement)
			end
		end
	end

	local ok, err = pcall(vim.api.nvim_buf_delete, buf, {})
	if not ok then
		vim.notify(tostring(err), vim.log.levels.WARN)
	end
end

-- Buffers (alongside built-in [b, ]b, [B, ]B)
vim.keymap.set("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev buffer" })
vim.keymap.set("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to alternate buffer" })
vim.keymap.set("n", "<leader>bd", function()
	bufdelete()
end, { desc = "Delete buffer" })
vim.keymap.set("n", "<leader>bo", function()
	local current = vim.api.nvim_get_current_buf()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if buf ~= current and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
			bufdelete(buf)
		end
	end
end, { desc = "Delete other buffers" })
vim.keymap.set("n", "<leader>bD", function()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
			bufdelete(buf)
		end
	end
end, { desc = "Delete all buffers" })

-- Clear search highlight
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Quit special filetypes with q
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "qf", "help", "man", "nvim-pack" },
	callback = function()
		vim.keymap.set("n", "q", "<cmd>q<cr>", { buffer = true, silent = true })
	end,
})
