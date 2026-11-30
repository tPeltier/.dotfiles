-- flash
-- https://github.com/folke/flash.nvim
--
return {
	"folke/flash.nvim",
	event = "VeryLazy",
	---@type Flash.Config
	opts = {},
	keys = {
		{
			"<CR>",
			mode = { "n", "x", "o" },
			function()
				-- keep plain <CR> where it means "open/execute this line"
				if vim.bo.buftype == "quickfix" or vim.fn.getcmdwintype() ~= "" then
					return vim.api.nvim_feedkeys(vim.keycode("<CR>"), "n", false)
				end
				require("flash").jump()
			end,
			desc = "Flash",
		},
		{
			"S",
			mode = { "n", "x", "o" },
			function()
				require("flash").treesitter()
			end,
			desc = "Flash Treesitter",
		},
		{
			"r",
			mode = "o",
			function()
				require("flash").remote()
			end,
			desc = "Remote Flash",
		},
		{
			"R",
			mode = { "o", "x" },
			function()
				require("flash").treesitter_search()
			end,
			desc = "Treesitter Search",
		},
		{
			"<c-s>",
			mode = { "c" },
			function()
				require("flash").toggle()
			end,
			desc = "Toggle Flash Search",
		},
	},
}
