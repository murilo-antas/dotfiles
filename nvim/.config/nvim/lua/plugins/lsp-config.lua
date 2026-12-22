require("mason").setup({
	registries = {
		"github:mason-org/mason-registry",
		"github:Crashdummyy/mason-registry",
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			telemetry = { enable = false },
			workspace = { checkThirdParty = false },
		},
	},
})

vim.lsp.config("gopls", {
	filetypes = { "go", "gomod", "gowork" },
})

vim.lsp.config("roslyn", {
	settings = {
		["csharp|background_analysis"] = {
			dotnet_analyzer_diagnostics_scope = "fullSolution",
			dotnet_compiler_diagnostics_scope = "fullSolution",
		},
		["csharp|inlay_hints"] = {
			csharp_enable_inlay_hints_for_implicit_object_creation = true,
			csharp_enable_inlay_hints_for_implicit_variable_types = true,
		},
		["csharp|code_lens"] = {
			dotnet_enable_references_code_lens = true,
		},
	},
})

vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			cargo = { allFeatures = true },
			checkOnSave = { command = "clippy" },
		},
	},
})

vim.lsp.config("pyright", {
	settings = {
		python = {
			analysis = { typeCheckingMode = "basic" },
		},
	},
})

vim.lsp.enable({
	"lua_ls",
	"gopls",
	"ts_ls",
	"rust_analyzer",
	"pyright",
	"html",
	"cssls",
})

local doc_hl_group = vim.api.nvim_create_augroup("LspDocumentHighlight", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)

		-- Native LSP completion (pairs with 'autocomplete', 'completeopt', and 'pumborder').
		if client and client:supports_method("textDocument/completion") then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end

		-- Native LSP document highlights (replaces snacks.words).
		if client and client:supports_method("textDocument/documentHighlight") then
			vim.api.nvim_clear_autocmds({ group = doc_hl_group, buf = ev.buf })
			vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
				group = doc_hl_group,
				buf = ev.buf,
				callback = vim.lsp.buf.document_highlight,
			})
			vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
				group = doc_hl_group,
				buf = ev.buf,
				callback = vim.lsp.buf.clear_references,
			})
			vim.api.nvim_create_autocmd("LspDetach", {
				group = doc_hl_group,
				buf = ev.buf,
				callback = function(detach_ev)
					vim.lsp.buf.clear_references()
					vim.api.nvim_clear_autocmds({ group = doc_hl_group, buf = detach_ev.buf })
				end,
			})
		end

		-- Rely on built-in 0.11+ defaults for K, grr, gra, grn, gri, grt, grx, gO, <C-s>, [d, ]d, [D, ]D.
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, desc = "Go to definition" })
		vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get, { buffer = ev.buf, desc = "Trigger completion" })
	end,
})

---@module 'roslyn.config'
---@type RoslynNvimConfig
require("roslyn").setup({})
