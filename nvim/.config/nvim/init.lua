vim.loader.enable()

vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")

require("vim-options")
require("config.pack")
require("config.keymaps")
