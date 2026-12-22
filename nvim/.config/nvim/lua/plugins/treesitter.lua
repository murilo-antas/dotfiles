local ts = require("nvim-treesitter")
ts.setup({})

-- Non-bundled parsers covering C#, JS/TS, Python, Go, Rust, HTML, CSS, and config formats.
local ensure_installed = {
	"bash",
	"c_sharp",
	"css",
	"go",
	"html",
	"javascript",
	"json",
	"python",
	"rust",
	"toml",
	"tsx",
	"typescript",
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

-- Attach treesitter highlighting and indentation for ensured + bundled languages.
local attach_langs = vim.list_extend(vim.deepcopy(ensure_installed), {
	"lua",
	"markdown",
	"query",
	"vim",
	"vimdoc",
})

local ft_seen = {}
local filetypes = {}
for _, lang in ipairs(attach_langs) do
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
