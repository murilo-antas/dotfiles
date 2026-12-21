local deps = {
	"nvim-lua/plenary.nvim",
	"MunifTanjim/nui.nvim",
}

-- Image previews need ImageMagick and a graphics-capable terminal.
if vim.fn.executable("magick") == 1 then
	table.insert(deps, { "3rd/image.nvim", opts = {} })
end

return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = deps,
	lazy = false,
	config = function()
		require("neo-tree").setup({
			filesystem = { use_libuv_file_watcher = true },
			window = { position = "right" },
		})
		vim.keymap.set("n", "<leader>e", "<Cmd>Neotree toggle<CR>", { desc = "Toggle file tree" })
	end,
}
