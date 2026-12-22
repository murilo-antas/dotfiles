local gh = function(repo)
	return "https://github.com/" .. repo
end

local is_mac_arm64 = vim.fn.has("mac") == 1 and vim.uv.os_uname().machine == "arm64"

-- Register PackChanged hooks BEFORE the first vim.pack.add() call so they
-- also fire on initial installs (including lockfile-driven installs).
vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind

		if name == "telescope-fzf-native.nvim" and (kind == "install" or kind == "update") then
			local res = vim.system({ "make" }, { cwd = ev.data.path }):wait()
			if res.code ~= 0 then
				vim.notify(
					"Failed to build telescope-fzf-native.nvim:\n" .. (res.stderr or ""),
					vim.log.levels.ERROR
				)
			end
		end

		if name == "nvim-treesitter" and (kind == "install" or kind == "update") then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

local specs = {
	-- Theme & icons
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },
	gh("nvim-mini/mini.icons"),

	-- Shared libraries
	gh("nvim-lua/plenary.nvim"),
	gh("nvim-neotest/nvim-nio"),

	-- Search
	gh("nvim-telescope/telescope.nvim"),
	gh("nvim-telescope/telescope-fzf-native.nvim"),
	gh("nvim-telescope/telescope-ui-select.nvim"),

	-- Treesitter
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },

	-- LSP & tooling
	gh("mason-org/mason.nvim"),
	gh("neovim/nvim-lspconfig"),
	gh("seblyng/roslyn.nvim"),

	-- Formatting & linting
	gh("stevearc/conform.nvim"),
	gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
	gh("mfussenegger/nvim-lint"),

	-- Debugging
	gh("mfussenegger/nvim-dap"),
	gh("rcarriga/nvim-dap-ui"),
	gh("theHamsta/nvim-dap-virtual-text"),
	gh("jay-babu/mason-nvim-dap.nvim"),

	-- QoL
	gh("folke/which-key.nvim"),
	gh("lewis6991/gitsigns.nvim"),
	gh("nvim-mini/mini.surround"),
}

if is_mac_arm64 then
	table.insert(specs, gh("Cliffback/netcoredbg-macOS-arm64.nvim"))
end

vim.pack.add(specs)

-- Configure plugins in explicit dependency order.
require("plugins.catppuccin")
require("plugins.ui")
require("plugins.telescope")
require("plugins.treesitter")
require("plugins.lsp-config")
require("plugins.formatting")
require("plugins.debugging")
require("plugins.qol")
