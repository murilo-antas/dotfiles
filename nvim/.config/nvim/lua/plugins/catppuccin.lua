require("catppuccin").setup({
	flavour = "mocha",
	integrations = {
		dap = true,
		dap_ui = true,
		gitsigns = true,
		mason = true,
		mini = true,
		telescope = true,
		treesitter = true,
		which_key = true,
	},
})

vim.cmd.colorscheme("catppuccin")
