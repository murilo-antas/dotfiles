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
	-- Theme & UI
	{ src = gh("catppuccin/nvim"), name = "catppuccin" },
	gh("nvim-mini/mini.icons"),
	gh("folke/snacks.nvim"),
	gh("akinsho/bufferline.nvim"),
	gh("nvim-lualine/lualine.nvim"),

	-- Shared libraries
	gh("nvim-lua/plenary.nvim"),
	gh("MunifTanjim/nui.nvim"),
	gh("nvim-neotest/nvim-nio"),

	-- File tree
	{ src = gh("nvim-neo-tree/neo-tree.nvim"), version = "v3.x" },

	-- Search
	gh("nvim-telescope/telescope.nvim"),
	gh("nvim-telescope/telescope-fzf-native.nvim"),
	gh("nvim-telescope/telescope-ui-select.nvim"),

	-- Treesitter
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },

	-- Completion & snippets
	gh("hrsh7th/cmp-nvim-lsp"),
	gh("hrsh7th/cmp-buffer"),
	gh("L3MON4D3/LuaSnip"),
	gh("saadparwaiz1/cmp_luasnip"),
	gh("rafamadriz/friendly-snippets"),
	gh("hrsh7th/nvim-cmp"),

	-- LSP & tooling
	gh("mason-org/mason.nvim"),
	gh("mason-org/mason-lspconfig.nvim"),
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
	gh("nvim-mini/mini.ai"),
}

if is_mac_arm64 then
	table.insert(specs, gh("Cliffback/netcoredbg-macOS-arm64.nvim"))
end

vim.pack.add(specs)

-- Configure plugins in explicit dependency order.
require("plugins.catppuccin")
require("plugins.ui")
require("plugins.lualine")
require("plugins.neo-tree")
require("plugins.telescope")
require("plugins.treesitter")
require("plugins.completions")
require("plugins.lsp-config")
require("plugins.formatting")
require("plugins.debugging")
require("plugins.qol")
