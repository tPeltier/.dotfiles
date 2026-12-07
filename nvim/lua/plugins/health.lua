-- :checkhealth plugins
--
-- What this config expects from the machine, and what degrades without it.
-- Most of the config already copes with a bare VM (fzf-lua turns itself off,
-- linters/LSPs are skipped if missing, treesitter only builds with a toolchain),
-- so most findings are warnings that say which feature is off, not errors.
--
-- For more detail: `:checkhealth vim.lsp` (enabled servers), `:checkhealth
-- blink.cmp` (Rust vs Lua fuzzy matcher), `:checkhealth mason`, `:ConformInfo`.

local h = vim.health

local mason_bin = vim.fn.stdpath("data") .. "/mason/bin/"

-- Mason's bin dir is only on PATH once mason has loaded (with lspconfig, on the
-- first buffer), so look there too instead of reporting Mason tools as missing.
local function find(exe)
	local path = vim.fn.exepath(exe)
	if path ~= "" then
		return path
	end
	if vim.fn.executable(mason_bin .. exe) == 1 then
		return mason_bin .. exe
	end
end

-- report one executable; `level` is the health function used when it's missing
local function tool(exe, purpose, level)
	local path = find(exe)
	if path then
		h.ok(("`%s`: %s"):format(exe, path))
	else
		level(("`%s` not found: %s"):format(exe, purpose))
	end
	return path ~= nil
end

local function check_nvim()
	h.start("Neovim")
	local v = vim.version()
	local verstr = tostring(v)
	-- 0.11: vim.lsp.config/enable, virtual_lines; 0.12: diagnostic jump.on_jump
	if vim.version.ge(v, { 0, 12, 0 }) then
		h.ok("version " .. verstr)
	else
		h.error("version " .. verstr .. ": this config needs 0.12+ (vim.lsp.config, diagnostic on_jump)")
	end
	if vim.g.have_nerd_font then
		h.info("vim.g.have_nerd_font = true (icons on); set it false in init.lua if glyphs render as boxes")
	end
end

local function check_core()
	h.start("Core tools")
	tool("git", "lazy.nvim can't install or update plugins", h.error)
	tool("curl", "blink.cmp can't download its prebuilt fuzzy matcher (falls back to Lua); Mason downloads fail", h.warn)
	tool("unzip", "Mason can't unpack most packages", h.warn)
	tool("tar", "Mason can't unpack some packages", h.warn)
end

local function check_pickers()
	h.start("Pickers (fzf-lua)")
	tool("fzf", "fzf-lua is disabled; <leader>s* pickers are gone and LSP gd/gr/... use the builtin lists", h.warn)
	tool("rg", "grep pickers (<leader>sg, sG, sw), <leader>st todo search and fzf-lua's file list fallback", h.warn)
	if not find("fd") then
		h.info("`fd` not found: optional; fzf-lua lists files with rg instead (fine, slightly slower)")
	else
		h.ok("`fd`: " .. find("fd"))
	end
end

local function check_treesitter()
	h.start("Treesitter parsers")
	local has_ts = find("tree-sitter")
	local has_cc = find("cc")
	if has_ts and has_cc then
		h.ok("`tree-sitter` + `cc` found: missing parsers are built on demand")
	else
		local missing = {}
		if not has_ts then
			table.insert(missing, "`tree-sitter`")
		end
		if not has_cc then
			table.insert(missing, "`cc`")
		end
		h.warn(
			table.concat(missing, " and ")
				.. " not found: no parser builds; only nvim's bundled parsers"
				.. " (c, lua, markdown, query, vim, vimdoc) highlight"
		)
	end
end

local function check_snippets()
	h.start("Snippets (LuaSnip)")
	-- `make install_jsregexp` is skipped at build time when make is missing
	-- the wrapper returns false when the compiled library can't be loaded
	-- (requiring it through lazy also loads LuaSnip if it isn't yet)
	local ok, jsregexp = pcall(require, "luasnip.util.jsregexp")
	if not pcall(require, "luasnip") then
		h.error("LuaSnip failed to load")
	elseif ok and jsregexp then
		h.ok("jsregexp is built: regex transformations in snippets work")
	elseif not find("make") then
		h.warn(
			"jsregexp not built and `make` not found: snippets with regex transforms expand without them."
				.. " With make on PATH, run `:Lazy build LuaSnip`"
		)
	else
		h.warn("jsregexp not built: run `:Lazy build LuaSnip`")
	end
end

local function check_lsp()
	h.start("LSP (Mason core tier)")
	-- auto-installed on every machine by lspconfig.lua; optional servers are
	-- PATH-gated, see `:checkhealth vim.lsp` for which ones were enabled
	tool("lua-language-server", "lua_ls: Mason hasn't installed it yet (open a buffer, then `:Mason`)", h.warn)
	tool("marksman", "markdown LSP: Mason hasn't installed it yet", h.warn)
end

local function check_formatters()
	h.start("Formatters (conform)")
	local ok, conform = pcall(require, "conform")
	if not ok then
		h.error("conform.nvim failed to load")
		return
	end
	local seen = {}
	for ft, names in pairs(conform.formatters_by_ft) do
		if type(names) == "table" then
			for _, name in ipairs(names) do
				if type(name) == "string" then
					seen[name] = seen[name] or {}
					table.insert(seen[name], ft)
				end
			end
		end
	end
	for name, fts in vim.spairs(seen) do
		local info = conform.get_formatter_info(name)
		local where = table.concat(fts, ", ")
		if info.available or find(info.command or name) then
			h.ok(("%s (%s)"):format(name, where))
		else
			h.warn(("%s (%s): %s; format on save falls back to the LSP"):format(name, where, info.available_msg))
		end
	end
end

local function check_linters()
	h.start("Linters (nvim-lint)")
	local ok, lint = pcall(require, "lint")
	if not ok then
		h.error("nvim-lint failed to load")
		return
	end
	-- same resolution as the lint autocmd in lint.lua: missing linters are skipped silently
	for ft, names in vim.spairs(lint.linters_by_ft) do
		for _, name in ipairs(names) do
			local linter = lint.linters[name]
			if type(linter) == "function" then
				linter = linter()
			end
			local cmd = linter and (type(linter.cmd) == "function" and linter.cmd() or linter.cmd)
			if cmd and find(cmd) then
				h.ok(("%s (%s)"):format(name, ft))
			else
				h.warn(("%s (%s): `%s` not found, so it's skipped"):format(name, ft, tostring(cmd)))
			end
		end
	end
end

return {
	check = function()
		check_nvim()
		check_core()
		check_pickers()
		check_treesitter()
		check_snippets()
		check_lsp()
		check_formatters()
		check_linters()
	end,
}
