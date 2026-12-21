return {
	{
		"mason-org/mason.nvim",
		opts = {},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			ensure_installed = { "lua_ls", "gopls", "ts_ls", "rust_analyzer", "pyright" },
			-- automatic_enable defaults to true for Mason-installed servers.
			-- OmniSharp is omitted from ensure_installed and enabled manually below:
			-- its Mason download is currently broken on macOS, so it is installed
			-- manually into Mason's layout (see nvim/README.md).
			automatic_enable = { exclude = { "omnisharp", "omnisharp_mono" } },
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

			local omnisharp_root_dir = function(bufnr, on_dir)
				local fname = vim.api.nvim_buf_get_name(bufnr)
				local root = vim.fs.root(fname, function(name)
					return name:match("%.sln$") ~= nil or name:match("%.csproj$") ~= nil
				end)

				on_dir(root or vim.fs.root(fname, ".git"))
			end

			vim.lsp.config("omnisharp", {
				cmd = {
					"omnisharp",
					"-z",
					"--hostPID",
					tostring(vim.fn.getpid()),
					"--languageserver",
				},
				root_dir = omnisharp_root_dir,
			})
			vim.lsp.enable("omnisharp")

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
}
