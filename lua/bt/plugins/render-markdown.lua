return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		dependencies = { "nvim-tree/nvim-web-devicons" },
		keys = {
			{ "<leader>om", "<cmd>RenderMarkdown toggle<cr>", desc = "Markdown: Toggle render" },
		},
		---@module 'render-markdown'
		---@type render.md.UserConfig
		opts = {
			file_types = { "markdown" },
		},
	},
}
