return {
	"loctvl842/monokai-pro.nvim",
	lazy = false,
	priority = 1000,
	opts = {
		filter = "spectrum", -- classic | octagon | pro | machine | ristretto | spectrum
		-- let the terminal paint the background (#222222, set in alacritty/foot/kitty)
		-- so nvim and the terminal can never drift apart
		transparent_background = true,
		terminal_colors = true, -- :terminal uses the Spectrum palette
		styles = {
			comment = { italic = true },
			keyword = { italic = true },
			type = { italic = true },
			storageclass = { italic = true },
			structure = { italic = true },
			parameter = { italic = true },
			annotation = { italic = true },
			tag_attribute = { italic = true },
		},
		override = function(scheme)
			return {
				-- NonText (eol ↵ in listchars, showbreak, etc.) has no colour in this
				-- theme, so it rendered as full-brightness text; dim it to match the
				-- space/trail dots (Whitespace)
				NonText = { fg = scheme.base.dimmed4 },
			}
		end,
	},
	config = function(_, opts)
		require("monokai-pro").setup(opts)
		-- the bare "monokai-pro" colorscheme forces the "pro" filter, ignoring
		-- `filter` above; each filter has its own colorscheme name
		vim.cmd.colorscheme("monokai-pro-" .. opts.filter)
	end,
}
