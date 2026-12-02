if not vim.g.lualine then
	return {}
end

local function lualine_config(_, opts)
	require("lualine").setup(opts)
end

local function obsidian_component()
	local ws = rawget(_G, "Obsidian") and Obsidian.workspace
	if not ws then
		return ""
	end
	local ok, status = pcall(require, "obsidian.sync.status")
	return ("󰠮 %s %s"):format(ws.name, ok and status.icon() or "")
end

local opts = {
	options = {
		icons_enabled = true,
		theme = "auto",
		disabled_filetypes = { "NvimTree" },
		component_separators = {
			left = "",
			right = "",
		},
		section_separators = {
			left = "",
			right = "",
		},
	},
	sections = {
		lualine_x = { obsidian_component, "encoding", "fileformat", "filetype" },
	},
}

return {
	{
		"nvim-lualine/lualine.nvim",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},
		opts = opts,
		config = lualine_config,
	},
}
