-- Enable Neovim's experimental non-blocking messages, cmdline, and pager UI.
require("vim._core.ui2").enable({})

-- icons (must run before plugins that expect nvim-web-devicons)
local mini_icons = require("mini.icons")
mini_icons.setup({
	file = {
		[".keep"] = { glyph = "󰊢", hl = "MiniIconsGrey" },
		["devcontainer.json"] = { glyph = "", hl = "MiniIconsAzure" },
	},
	filetype = {
		dotenv = { glyph = "", hl = "MiniIconsYellow" },
	},
})
mini_icons.mock_nvim_web_devicons()
