return {
	"folke/twilight.nvim",
	cmd = "Twilight",
	opts = {
		dimming = {
			alpha = 0.25, -- amount of dimming
			-- we try to get the foreground from the highlight groups or fallback color
			color = { "Normal", "#ffffff" },
			term_bg = "#000000", -- if guibg=NONE, this will be used to calculate text color
			inactive = false, -- when true, other windows will be fully dimmed (unless they contain the same buffer)
		},
		context = 10, -- amount of lines we will try to show around the current line
		treesitter = true, -- use treesitter when available for the filetype
		-- treesitter is used to automatically expand the visible text,
		-- but you can further control the types of nodes that should always be fully expanded
		expand = { -- for treesitter, we we always try to expand to the top-most ancestor with these types
			"function",
			"method",
			"table",
			"if_statement",
		},
		exclude = {}, -- exclude these filetypes
	},
	config = function(_, opts)
		require("twilight").setup(opts)

		-- On nvim 0.12+, vim.treesitter.get_parser() returns nil instead of erroring
		-- when a buffer has no parser, so twilight's `pcall(get_parser)` check passes
		-- and it then indexes nil (and takes ZenMode, plus the tmux status bar, down
		-- with it). Use treesitter only when a parser really exists, and if anything
		-- still blows up, retry with plain indent-based context.
		local config = require("twilight.config")
		local view = require("twilight.view")
		local get_context = view.get_context

		local function without_ts(buf, line)
			local prev = config.options.treesitter
			config.options.treesitter = false
			local ok, from, to = pcall(get_context, buf, line)
			config.options.treesitter = prev
			if ok then
				return from, to
			end
			return line + 1, line + 2 -- last resort: just the current line
		end

		view.get_context = function(buf, line)
			if not vim.treesitter.get_parser(buf, nil, { error = false }) then
				return without_ts(buf, line)
			end
			local ok, from, to = pcall(get_context, buf, line)
			if ok then
				return from, to
			end
			return without_ts(buf, line)
		end
	end,
}
