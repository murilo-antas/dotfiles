return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		ts.setup({})

		local ensure_installed = {
			"bash",
			"c_sharp",
			"css",
			"go",
			"html",
			"javascript",
			"json",
			"latex",
			"lua",
			"markdown",
			"markdown_inline",
			"python",
			"query",
			"rust",
			"scss",
			"svelte",
			"toml",
			"tsx",
			"typescript",
			"typst",
			"vim",
			"vimdoc",
			"vue",
			"yaml",
		}

		local installed = {}
		for _, lang in ipairs(ts.get_installed()) do
			installed[lang] = true
		end
		local missing = {}
		for _, lang in ipairs(ensure_installed) do
			if not installed[lang] then
				table.insert(missing, lang)
			end
		end
		if #missing > 0 then
			pcall(ts.install, missing)
		end

		local ft_seen = {}
		local filetypes = {}
		for _, lang in ipairs(ensure_installed) do
			for _, ft in ipairs(vim.treesitter.language.get_filetypes(lang)) do
				if not ft_seen[ft] then
					ft_seen[ft] = true
					table.insert(filetypes, ft)
				end
			end
		end

		vim.api.nvim_create_autocmd("FileType", {
			pattern = filetypes,
			callback = function(ev)
				if pcall(vim.treesitter.start, ev.buf) then
					vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}
