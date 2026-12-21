return {
	{
		"stevearc/conform.nvim",
		config = function()
			require("conform").setup({
				formatters_by_ft = {
					lua = { "stylua" },
					csharp = { "csharpier" },
					go = { "gofmt" },
					javascript = { "prettier" },
					typescript = { "prettier" },
					javascriptreact = { "prettier" },
					typescriptreact = { "prettier" },
					json = { "prettier" },
					yaml = { "prettier" },
					markdown = { "prettier" },
					python = { "ruff_format" },
					rust = { "rustfmt" },
				},
			})

			-- Format on save.
			vim.api.nvim_create_autocmd("BufWritePre", {
				pattern = "*",
				callback = function(args)
					require("conform").format({
						bufnr = args.buf,
						timeout_ms = 2000,
						lsp_format = "fallback",
					})
				end,
			})

			vim.keymap.set("n", "<leader>gf", function()
				require("conform").format({ lsp_format = "fallback" })
			end, { desc = "Format buffer" })
		end,
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			ensure_installed = {
				"stylua",
				"csharpier",
				"prettier",
				"golangci-lint",
				"ruff",
			},
			auto_update = false,
			run_on_start = true,
		},
	},
	{
		"mfussenegger/nvim-lint",
		config = function()
			local lint = require("lint")

			lint.linters_by_ft = {
				go = { "golangci_lint" },
				python = { "ruff" },
			}

			local lint_augroup = vim.api.nvim_create_augroup("Lint", { clear = true })
			vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
				group = lint_augroup,
				callback = function()
					lint.try_lint()
				end,
			})
		end,
	},
}
