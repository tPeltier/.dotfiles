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
		-- completion menu: the theme's dimmed2-on-dimmed5 is too low-contrast.
		-- Done at the scheme level because plugin groups (CmpItem*) are applied
		-- lazily when cmp loads, after `override`, and would clobber it there.
		override_scheme = function(scheme)
			return {
				editorSuggestWidget = {
					foreground = scheme.base.dimmed1,
					highlightForeground = scheme.base.yellow,
				},
			}
		end,
		override = function(scheme)
			local p = scheme.base
			return {
				-- NonText (eol ↵ in listchars, showbreak, etc.) has no colour in this
				-- theme, so it rendered as full-brightness text; dim it to match the
				-- space/trail dots (Whitespace)
				NonText = { fg = p.dimmed4 },

				-- selected completion row: theme gives dimmed3 bg with the inherited
				-- dimmed2 fg, which is nearly unreadable (core group, so safe here;
				-- selectedBackground itself is left alone since telescope blends it)
				PmenuSel = { bg = p.dimmed4, fg = p.white, bold = true },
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
