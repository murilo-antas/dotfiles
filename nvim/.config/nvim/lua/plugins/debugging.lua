return {
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			{
				"rcarriga/nvim-dap-ui",
				dependencies = { "nvim-neotest/nvim-nio" },
			},
			{ "theHamsta/nvim-dap-virtual-text", opts = {} },
		},
		config = function()
			local dap = require("dap")

			-- Breakpoint signs
			vim.fn.sign_define(
				"DapBreakpoint",
				{ text = "●", texthl = "DiagnosticSignError", linehl = "", numhl = "" }
			)
			vim.fn.sign_define(
				"DapBreakpointCondition",
				{ text = "◆", texthl = "DiagnosticSignWarn", linehl = "", numhl = "" }
			)
			vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DiagnosticSignInfo", linehl = "", numhl = "" })
			vim.fn.sign_define(
				"DapStopped",
				{ text = "▶", texthl = "DiagnosticSignInfo", linehl = "Visual", numhl = "" }
			)

			local dapui = require("dapui")
			dapui.setup({
				layouts = {
					{
						elements = { { id = "scopes", size = 0.25 }, "breakpoints", "stacks", "watches" },
						size = 40,
						position = "left",
					},
					{
						elements = { "console", "repl" },
						size = 10,
						position = "bottom",
					},
				},
			})
			dap.listeners.before.attach.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.launch.dapui_config = function()
				dapui.open()
			end
			dap.listeners.before.event_terminated.dapui_config = function()
				dapui.close()
			end
			dap.listeners.before.event_exited.dapui_config = function()
				dapui.close()
			end

			vim.keymap.set("n", "<F5>", function()
				dap.continue()
			end, { desc = "Debug: Continue" })
			vim.keymap.set("n", "<F10>", function()
				dap.step_over()
			end, { desc = "Debug: Step over" })
			vim.keymap.set("n", "<F11>", function()
				dap.step_into()
			end, { desc = "Debug: Step into" })
			vim.keymap.set("n", "<F12>", function()
				dap.step_out()
			end, { desc = "Debug: Step out" })
			vim.keymap.set("n", "<leader>db", function()
				dap.toggle_breakpoint()
			end, { desc = "Toggle breakpoint" })
			vim.keymap.set("n", "<leader>dB", function()
				dap.set_breakpoint()
			end, { desc = "Set breakpoint" })
			vim.keymap.set("n", "<leader>lp", function()
				dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
			end, { desc = "Log point" })
			vim.keymap.set("n", "<leader>dr", function()
				dap.repl.open()
			end, { desc = "Open REPL" })
			vim.keymap.set("n", "<leader>dl", function()
				dap.run_last()
			end, { desc = "Run last debug session" })
			vim.keymap.set({ "n", "v" }, "<leader>dh", function()
				require("dap.ui.widgets").hover()
			end, { desc = "Debug hover" })
			vim.keymap.set({ "n", "v" }, "<leader>dp", function()
				require("dap.ui.widgets").preview()
			end, { desc = "Debug preview" })
			vim.keymap.set("n", "<leader>df", function()
				local widgets = require("dap.ui.widgets")
				widgets.centered_float(widgets.frames)
			end, { desc = "Debug frames" })
			vim.keymap.set("n", "<leader>ds", function()
				local widgets = require("dap.ui.widgets")
				widgets.centered_float(widgets.scopes)
			end, { desc = "Debug scopes" })

			dap.configurations.cs = {
				{
					type = "coreclr",
					name = "launch - netcoredbg",
					request = "launch",
					program = function()
						return vim.fn.input("Path to dll: ", vim.fn.getcwd() .. "/bin/Debug/", "file")
					end,
				},
			}

			dap.configurations.rust = {
				{
					type = "codelldb",
					name = "launch - codelldb",
					request = "launch",
					program = function()
						return vim.fn.input("Path to binary: ", vim.fn.getcwd() .. "/target/debug/", "file")
					end,
					cwd = "${workspaceFolder}",
				},
			}

			dap.configurations.python = {
				{
					type = "debugpy",
					name = "launch - file",
					request = "launch",
					program = "${file}",
					python = function()
						local venv = os.getenv("VIRTUAL_ENV")
						if venv then
							return venv .. "/bin/python"
						end
						return vim.fn.exepath("python3")
					end,
					console = "integratedTerminal",
				},
			}
		end,
	},
	{
		"jay-babu/mason-nvim-dap.nvim",
		dependencies = {
			"mason-org/mason.nvim",
			"mfussenegger/nvim-dap",
		},
		config = function()
			local masondap = require("mason-nvim-dap")
			masondap.setup({
				ensure_installed = { "coreclr", "codelldb", "debugpy" },
				automatic_installation = true,
				handlers = {
					function(config)
						masondap.default_setup(config)
					end,
				},
			})
		end,
	},
}
