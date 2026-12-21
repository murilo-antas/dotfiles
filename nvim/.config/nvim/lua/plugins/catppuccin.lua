return {
	"catppuccin/nvim",
	name = "catppuccin",
	priority = 1000,
	opts = {
		flavour = "mocha",
		integrations = {
			cmp = true,
			dap = true,
			dap_ui = true,
			gitsigns = true,
			lualine = true,
			mason = true,
			mini = true,
			neo_tree = true,
			snacks = true,
			telescope = true,
			treesitter = true,
			which_key = true,
		},
	},
	config = function(_, opts)
		require("catppuccin").setup(opts)
		vim.cmd.colorscheme("catppuccin")
	end,
}
