return {
	"folke/snacks.nvim",
	opts = {
		scroll = {
			enabled = false, -- Disable scrolling animations
		},
		terminal = {
			win = {
				keys = {
					hide_slash = { "<C-/>", function() Snacks.terminal() end, desc = "Terminal (cwd)", mode = "t" },
					hide_underscore = { "<C-_>", function() Snacks.terminal() end, desc = "Terminal (cwd)", mode = "t" },
				},
			},
		},
	},
}
