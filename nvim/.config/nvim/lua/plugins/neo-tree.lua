require("neo-tree").setup({
	filesystem = { use_libuv_file_watcher = true },
	window = { position = "right" },
})

vim.keymap.set("n", "<leader>e", "<Cmd>Neotree toggle<CR>", { desc = "Toggle file tree" })
