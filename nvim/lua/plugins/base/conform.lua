return {
	"stevearc/conform.nvim", -- Autoformat
	event = { "BufWritePre" },
	keys = {
		{
			"<leader>f",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			mode = "",
			desc = "[F]ormat buffer",
		},
	},
	opts = {
		notify_on_error = false,
		format_on_save = function(bufnr)
			-- Disable LSP-fallback format_on_save for languages that don't
			-- have a well standardized coding style. You can add additional
			-- languages here or re-enable it for the disabled ones.
			local disable_filetypes = { c = true, cpp = true }
			return {
				timeout_ms = 500,
				lsp_format = disable_filetypes[vim.bo[bufnr].filetype] and "never" or "fallback",
			}
		end,
		formatters_by_ft = {
			-- TODO: ADD FORMATTERS
			lua = { "stylua" },
			nix = { "nixfmt" },
			python = { "ruff_organize_imports", "ruff_format" },
			-- tex-fmt instead of texlab's latexindent: latexindent (perl) often blows
			-- the 500ms format_on_save timeout and silently does nothing.
			tex = { "tex-fmt" },
			bib = { "tex-fmt" },
			--
			-- You can use a sub-list to tell conform to run *until* a formatter
			-- is found.
			-- javascript = { { "prettierd", "prettier" } },
		},
		formatters = {
			-- Indents with 2 spaces (default). Per-repo overrides: tex-fmt.toml.
			--   --nowrap         don't reflow prose (keeps git diffs sane)
			--   --format-tables  align `&` columns in tabular-like envs (not align/math)
			["tex-fmt"] = { prepend_args = { "--nowrap", "--format-tables" } },
		},
	},
}
