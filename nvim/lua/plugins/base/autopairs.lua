-- autopairs
-- https://github.com/windwp/nvim-autopairs
--
-- Only pairs typed brackets/quotes. Adding `(` after accepting a function
-- completion is handled by blink.cmp's auto_brackets (on by default).

return {
	"windwp/nvim-autopairs",
	event = "InsertEnter",
	opts = {},
}
