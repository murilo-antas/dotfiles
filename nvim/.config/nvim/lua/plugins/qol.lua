require("which-key").setup({
	spec = {
		{ "<leader>b", group = "Buffers" },
		{ "<leader>f", group = "Find" },
		{ "<leader>g", group = "Git / Format" },
		{ "<leader>d", group = "Debug" },
		{ "<leader>l", group = "Log" },
		{ "<leader>r", group = "Rename / Refactor" },
		{ "<leader>s", group = "Signature" },
		{ "<leader>u", group = "UI" },
	},
})

require("gitsigns").setup({
	signs = {
		add = { text = "+" },
		change = { text = "~" },
		delete = { text = "_" },
		topdelete = { text = "‾" },
		changedelete = { text = "~" },
		untracked = { text = "?" },
	},
})

require("mini.surround").setup({})
require("mini.ai").setup({})
