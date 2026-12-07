-- harpoon2 (the `harpoon2` branch is the maintained one; `master` is the frozen v1)
-- https://github.com/ThePrimeagen/harpoon/tree/harpoon2
return {
	"ThePrimeagen/harpoon",
	branch = "harpoon2",
	dependencies = { "nvim-lua/plenary.nvim" },
	opts = {},
	keys = {
		{
			"<leader>m",
			function()
				require("harpoon"):list():add()
			end,
			desc = "Harpoon: add file",
		},
		{
			"<C-e>",
			function()
				local harpoon = require("harpoon")
				harpoon.ui:toggle_quick_menu(harpoon:list())
			end,
			desc = "Harpoon: menu",
		},
		{
			"<leader>j",
			function()
				require("harpoon"):list():select(1)
			end,
			desc = "Harpoon: file 1",
		},
		{
			"<leader>k",
			function()
				require("harpoon"):list():select(2)
			end,
			desc = "Harpoon: file 2",
		},
		{
			"<leader>l",
			function()
				require("harpoon"):list():select(3)
			end,
			desc = "Harpoon: file 3",
		},
		{
			"<leader>;",
			function()
				require("harpoon"):list():select(4)
			end,
			desc = "Harpoon: file 4",
		},
	},
}
