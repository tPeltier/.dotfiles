return {
	"folke/todo-comments.nvim", -- Highlight todo, notes, etc in comments
	event = "VeryLazy",
	dependencies = { "nvim-lua/plenary.nvim" },
	keys = {
		-- every TODO/FIX/AI/SECURITY/REVIEW/... comment in the project, via fzf-lua
		-- (rg-backed, so it needs `rg` on PATH, like the other grep pickers)
		{ "<leader>st", "<cmd>TodoFzfLua<cr>", desc = "[S]earch [T]odo comments" },
	},
	opts = {
		signs = false,
		keywords = {
			-- TODO: fixup the colorscheme to be better
			AI = { icon = "󰚩 ", color = "error", alt = { "CLAUDE", "LLM", "BOT" } },
			SECURITY = { icon = "󰒃 ", color = "error", alt = { "SEC", "VULN" } },
			REVIEW = { icon = " ", color = "hint" },
		},
	},
}
