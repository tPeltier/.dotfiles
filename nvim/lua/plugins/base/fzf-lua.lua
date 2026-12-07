return {
	"ibhagwan/fzf-lua",
	cmd = "FzfLua",
	-- fzf-lua shells out to the fzf binary; on a VM without it, warn instead of erroring per keypress
	cond = function()
		if vim.fn.executable("fzf") == 1 then
			return true
		end
		vim.schedule(function()
			vim.notify("fzf-lua disabled: `fzf` not found on PATH", vim.log.levels.WARN)
		end)
		return false
	end,
	dependencies = {
		{ "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
	},
	keys = {
		{ "<leader>sh", "<cmd>FzfLua helptags<cr>", desc = "[S]earch [H]elp" },
		{ "<leader>sk", "<cmd>FzfLua keymaps<cr>", desc = "[S]earch [K]eymaps" },
		{ "<leader>sf", "<cmd>FzfLua files<cr>", desc = "[S]earch [F]iles" },
		{ "<leader>ss", "<cmd>FzfLua builtin<cr>", desc = "[S]earch [S]elect picker" },
		{ "<leader>sw", "<cmd>FzfLua grep_cword<cr>", desc = "[S]earch current [W]ord" },
		-- rg regex search; <C-g> toggles to fuzzy-filtering the current results
		{ "<leader>sg", "<cmd>FzfLua live_grep<cr>", desc = "[S]earch by [G]rep" },
		-- loads every line in the project, then fzf fuzzy-matches them (e.g. "semetho")
		{ "<leader>sG", "<cmd>FzfLua grep_project<cr>", desc = "[S]earch by fuzzy [G]rep (project)" },
		{ "<leader>sd", "<cmd>FzfLua diagnostics_workspace<cr>", desc = "[S]earch [D]iagnostics" },
		{ "<leader>sr", "<cmd>FzfLua resume<cr>", desc = "[S]earch [R]esume" },
		{ "<leader>s.", "<cmd>FzfLua oldfiles<cr>", desc = '[S]earch Recent Files ("." for repeat)' },
		{ "<leader><leader>", "<cmd>FzfLua buffers<cr>", desc = "[ ] Find existing buffers" },
		{ "<leader>/", "<cmd>FzfLua blines<cr>", desc = "[/] Fuzzily search in current buffer" },
		{ "<leader>s/", "<cmd>FzfLua lines<cr>", desc = "[S]earch [/] in Open Files" },
		{
			"<leader>sn",
			function()
				require("fzf-lua").files({ cwd = vim.fn.stdpath("config") })
			end,
			desc = "[S]earch [N]eovim files",
		},
	},
	opts = {},
	config = function(_, opts)
		local fzf = require("fzf-lua")
		fzf.setup(opts)
		-- replaces telescope-ui-select: vim.ui.select (code actions etc.) goes through fzf
		fzf.register_ui_select()
	end,
}
