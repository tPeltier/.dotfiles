-- blink.cmp: autocompletion (replaced nvim-cmp + cmp-nvim-lsp/cmp-path/cmp_luasnip)
-- https://cmp.saghen.dev
--
-- The fuzzy matcher is a prebuilt Rust library downloaded for the release tag
-- (`version` below), so no cargo is needed. If the download fails (offline VM,
-- odd platform) `prefer_rust` falls back to the pure-Lua matcher silently.
-- `:checkhealth blink.cmp` shows which one is in use.
return {
	"saghen/blink.cmp",
	version = "1.*",
	event = "InsertEnter",
	dependencies = {
		-- Snippet engine. Kept over blink's built-in vim.snippet engine for the
		-- region/delete-check fix below (tex snippets jumping lines on <Esc>).
		{
			"L3MON4D3/LuaSnip",
			version = "v2.*",
			build = (function()
				-- Build Step is needed for regex support in snippets.
				-- This step is not supported in many windows environments.
				-- Remove the below condition to re-enable on windows.
				if vim.fn.has("win32") == 1 or vim.fn.executable("make") == 0 then
					return
				end
				return "make install_jsregexp"
			end)(),
			dependencies = {
				-- `friendly-snippets` contains a variety of premade snippets.
				--    See the README about individual language/framework/plugin snippets:
				--    https://github.com/rafamadriz/friendly-snippets
				"rafamadriz/friendly-snippets",
			},
			config = function()
				require("luasnip").config.setup({
					-- By default a snippet stays "active" forever after expansion, and the
					-- InsertLeave update restores the cursor to stale node positions (Esc
					-- would jump lines in tex after accepting texlab \begin/\item snippets).
					-- leave the snippet once the cursor moves outside it
					region_check_events = "CursorMoved,CursorHold,InsertEnter",
					-- drop it from the jumplist once its text is deleted
					delete_check_events = "TextChanged,InsertLeave",
					-- refresh on text change, not on every Esc
					update_events = "TextChanged,TextChangedI",
				})
				require("luasnip.loaders.from_vscode").lazy_load()
			end,
		},
	},

	---@module 'blink.cmp'
	---@type blink.cmp.Config
	opts = {
		-- 'default' preset == the old nvim-cmp maps: <C-y> accept, <C-n>/<C-p> select,
		-- <C-space> open menu / toggle docs, <C-b>/<C-f> scroll docs, <C-e> cancel.
		-- See `:help ins-completion` for why <C-y>.
		keymap = {
			preset = "default",
			-- snippet jumps stay on <C-l>/<C-h> (like before), not the preset's <Tab>
			["<Tab>"] = false,
			["<S-Tab>"] = false,
			["<C-l>"] = { "snippet_forward", "fallback" },
			["<C-h>"] = { "snippet_backward", "fallback" },
		},

		snippets = { preset = "luasnip" },

		completion = {
			-- match the old completeopt=menu,menuone,noinsert: first item is
			-- highlighted, but nothing is typed into the buffer until <C-y>
			list = { selection = { preselect = true, auto_insert = false } },
			-- nvim-cmp showed the docs popup automatically; blink defaults to manual
			documentation = { auto_show = true, auto_show_delay_ms = 200 },
		},
		sources = {
			-- `buffer` only kicks in when the LSP returns nothing (blink's default
			-- fallback), handy for words in markdown/tex prose
			default = { "lsp", "path", "snippets", "buffer" },
			per_filetype = {
				lua = { inherit_defaults = true, "lazydev" },
			},
			providers = {
				lazydev = {
					name = "LazyDev",
					module = "lazydev.integrations.blink",
					-- rank above lua_ls so lazydev's library completions come first
					score_offset = 100,
				},
			},
		},

		-- `:` cmdline completion is new with blink and on by default; off to keep the
		-- old behaviour (flip to true to try it)
		cmdline = { enabled = false },

		fuzzy = { implementation = "prefer_rust" },
	},
	opts_extend = { "sources.default" },
}
