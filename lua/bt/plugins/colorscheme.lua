if not vim.g.colorscheme then
	return {}
end

return {
	{
		"ellisonleao/gruvbox.nvim",
		priority = 1000,
		config = function()
			require("bt.colorscheme.gruvbox").setup()
		end,
	},
}
