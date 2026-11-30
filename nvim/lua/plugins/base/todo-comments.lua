return {
	"folke/todo-comments.nvim", -- Highlight todo, notes, etc in comments
	event = "VeryLazy",
	dependencies = { "nvim-lua/plenary.nvim" },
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
