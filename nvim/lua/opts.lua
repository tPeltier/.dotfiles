-- [[ Setting options ]]
-- See `:help vim.opt`
-- See `:help option-list`

-- Make line numbers default
-- Having both on gives hybrid line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = "a"

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.opt.clipboard = "unnamedplus"

-- Enable break indent
vim.opt.breakindent = true

vim.opt.undofile = false

-- dont write priv to disk
if vim.env.SUDO_USER then
	vim.opt.shada = ""
	vim.opt.swapfile = false
end

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = "yes"

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time
-- Displays which-key popup sooner
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣", eol = "↵", space = "·" }

-- Preview substitutions live, as you type!
vim.opt.inccommand = "split"

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10 -- Playing with; had 10. 18 gives 'line is always centered'

-- Enable spellcheck
vim.opt.spell = true

-- Enable wrapping and linebreaking
vim.opt.wrap = true
vim.opt.linebreak = true

-- Set text width to 90
-- vim.opt.textwidth = 90

-- Disable raw tabs
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true

-- -- incline diagnostic feedback
-- vim.diagnostic.config({ virtual_text = true })
-- enable diagnostic under error
vim.diagnostic.config({
	virtual_lines = { current_line = true },
	-- open the diagnostic float after [d / ]d (replaces the deprecated `float = true`)
	jump = {
		on_jump = function(_, bufnr)
			vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
		end,
	},
})
