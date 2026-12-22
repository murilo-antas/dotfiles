require("which-key").setup({
	spec = {
		{ "<leader>b", group = "Buffers" },
		{ "<leader>f", group = "Find" },
		{ "<leader>g", group = "Git / Format" },
		{ "<leader>d", group = "Debug" },
		{ "<leader>l", group = "Log" },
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

require("mini.surround").setup({
	mappings = {
		suffix_last = "",
		suffix_next = "",
	},
})
