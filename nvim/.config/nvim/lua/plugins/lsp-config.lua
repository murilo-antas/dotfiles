return {
	{
		"mason-org/mason.nvim",
		opts = {
			registries = {
				"github:mason-org/mason-registry",
				"github:Crashdummyy/mason-registry",
			},
		},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			ensure_installed = { "lua_ls", "gopls", "ts_ls", "rust_analyzer", "pyright" },
			-- roslyn.nvim manages the `roslyn` LSP client itself; exclude
			-- nvim-lspconfig's `roslyn_ls` to prevent duplicate C# servers.
			automatic_enable = { exclude = { "roslyn_ls" } },
		},
	},
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"mason-org/mason-lspconfig.nvim",
		},
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()
			vim.lsp.config("*", { capabilities = capabilities })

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

			-- Buffer-local LSP keymaps, only active when a server attaches.
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(ev)
					local buf_opts = { buffer = ev.buf }
					local function map(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", buf_opts, { desc = desc }))
					end

					map("n", "gd", vim.lsp.buf.definition, "Go to definition")
					map("n", "grr", vim.lsp.buf.references, "Go to references")
					map("n", "K", vim.lsp.buf.hover, "Hover")
					map("n", "<leader>ca", vim.lsp.buf.code_action, "Code action")
					map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
					map("n", "<leader>si", vim.lsp.buf.signature_help, "Signature help")
					map("n", "[d", function()
						vim.diagnostic.jump({ count = -1, float = true })
					end, "Previous diagnostic")
					map("n", "]d", function()
						vim.diagnostic.jump({ count = 1, float = true })
					end, "Next diagnostic")
				end,
			})
		end,
	},
	{
		"seblyng/roslyn.nvim",
		ft = { "cs", "razor" },
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
		},
		---@module 'roslyn.config'
		---@type RoslynNvimConfig
		opts = {},
	},
}
