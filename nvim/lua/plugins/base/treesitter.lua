-- nvim-treesitter `main` branch (the rewrite). Unlike the old `master` branch it:
--   * has no `ensure_installed` / `highlight` / `indent` / `auto_install` options
--   * compiles parsers locally, needing the `tree-sitter` CLI and a C compiler
--   * doesn't start highlighting for you; that's the FileType autocmd below
-- On machines without the toolchain (bare VMs) nothing is installed and we fall
-- back to the parsers bundled with nvim (c, lua, markdown, query, vim, vimdoc).
return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false, -- main branch does not support lazy-loading
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")
		local ensure_installed =
			{ "bash", "c", "diff", "html", "lua", "luadoc", "markdown", "python", "go", "vim", "vimdoc", "latex", "nix" }

		-- languages where we keep vim's regex highlighting/indent instead
		local no_ts_indent = { ruby = true }

		local can_build = vim.fn.executable("tree-sitter") == 1 and vim.fn.executable("cc") == 1

		local available = {}
		for _, lang in ipairs(ts.get_available()) do
			available[lang] = true
		end

		local function attach(buf, ft)
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			-- vim.treesitter.start errors when there's no parser; that's fine, just skip
			if pcall(vim.treesitter.start, buf) and not no_ts_indent[ft] then
				vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end
		end

		-- langs with an install in flight; shared by the startup install and the
		-- FileType auto-install so they never build the same parser concurrently
		-- (that races on the queries symlink and errors with EEXIST)
		local installing = {}

		local function install(langs)
			for _, lang in ipairs(langs) do
				installing[lang] = true
			end
			ts.install(langs):await(function()
				vim.schedule(function()
					for _, lang in ipairs(langs) do
						installing[lang] = nil
					end
					-- attach any open buffers that were waiting on these parsers
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						local ft = vim.bo[buf].filetype
						if vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains(langs, vim.treesitter.language.get_lang(ft) or ft) then
							attach(buf, ft)
						end
					end
				end)
			end)
		end

		if can_build then
			local installed = {}
			for _, lang in ipairs(ts.get_installed()) do
				installed[lang] = true
			end
			local missing = vim.tbl_filter(function(lang)
				return not installed[lang]
			end, ensure_installed)
			if #missing > 0 then
				install(missing)
			end
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
			callback = function(args)
				local buf, ft = args.buf, args.match
				local lang = vim.treesitter.language.get_lang(ft) or ft

				if vim.treesitter.language.add(lang) then
					return attach(buf, ft)
				end

				-- auto-install a missing parser, then attach once it's built
				-- (if it's already being installed, install() above attaches us when done)
				if can_build and available[lang] and not installing[lang] then
					install({ lang })
				end
			end,
		})
	end,
	-- There are additional nvim-treesitter modules that you can use to interact
	-- with nvim-treesitter. You should go explore a few and see what interests you:
	--
	--    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
	--    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects (use its `main` branch too)
}
