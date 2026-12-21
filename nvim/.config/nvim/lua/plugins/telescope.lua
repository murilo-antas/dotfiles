return {
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
			},
			{
				"nvim-telescope/telescope-ui-select.nvim",
			},
		},
		config = function()
			local find_cmd
			if vim.fn.executable("fd") == 1 then
				find_cmd = { "fd", "--type", "f", "--hidden", "--exclude", ".git" }
			elseif vim.fn.executable("fdfind") == 1 then
				find_cmd = { "fdfind", "--type", "f", "--hidden", "--exclude", ".git" }
			end

			require("telescope").setup({
				pickers = {
					find_files = find_cmd and { find_command = find_cmd } or {},
				},
				extensions = {
					["ui-select"] = {
						require("telescope.themes").get_dropdown({}),
					},
				},
			})
			pcall(require("telescope").load_extension, "fzf")
			pcall(require("telescope").load_extension, "ui-select")

			local builtin = require("telescope.builtin")
			vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
			vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
			vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
			vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
			vim.keymap.set("n", "<leader>fr", builtin.oldfiles, { desc = "Recent files" })
			vim.keymap.set("n", "<leader>gs", builtin.git_status, { desc = "Git status" })
			vim.keymap.set("n", "<leader>gc", builtin.git_commits, { desc = "Git commits" })
		end,
	},
}
