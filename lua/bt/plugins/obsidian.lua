if not vim.g.obsidian then
	return {}
end

local os_key = vim.fn.has("win32") == 1 and "windows" or "linux"

local vaults = {
	{ name = "work", path = { linux = "~/Documents/BT", windows = "~/Documents/BT" } },
	{ name = "personal", path = { linux = "~/Notes/Personal", windows = "D:/Notes/Personal" } },
}

local workspaces = {}
for _, v in ipairs(vaults) do
	if v.path[os_key] then
		table.insert(workspaces, { name = v.name, path = v.path[os_key] })
	end
end

local opts = {
	legacy_commands = false,
	workspaces = workspaces,
	daily_notes = {
		folder = "Daily",
	},
	picker = {
		name = "telescope.nvim",
	},
	checkbox = {
		order = {
			[">"] = { char = "󰧚", hl_group = "ObsidianRightArrow" },
			["~"] = { char = "", hl_group = "ObsidianTilde" },
			["!"] = { char = "", hl_group = "ObsidianImportant" },
			["v"] = { char = "", hl_group = "ObsidianDone" },
		},
	},
}

return {
	{
		"obsidian-nvim/obsidian.nvim",
		version = "*",
		opts = opts,
		keys = {
			{ "<leader>on", "<cmd>Obsidian new<cr>", desc = "Obsidian: New note" },
			{ "<leader>oo", "<cmd>Obsidian quick_switch<cr>", desc = "Obsidian: Quick switch" },
			{ "<leader>os", "<cmd>Obsidian search<cr>", desc = "Obsidian: Search" },
			{ "<leader>od", "<cmd>Obsidian today<cr>", desc = "Obsidian: Daily note" },
			{ "<leader>of", "<cmd>Obsidian follow_link<cr>", desc = "Obsidian: Follow link" },
			{ "<leader>ob", "<cmd>Obsidian backlinks<cr>", desc = "Obsidian: Backlinks" },
			{ "<leader>ot", "<cmd>Obsidian tags<cr>", desc = "Obsidian: Tags" },
			{ "<leader>op", "<cmd>Obsidian paste_img<cr>", desc = "Obsidian: Paste image" },
			{ "<leader>or", "<cmd>Obsidian rename<cr>", desc = "Obsidian: Rename note" },
			{ "<leader>ol", "<cmd>Obsidian link<cr>", mode = "v", desc = "Obsidian: Link selection" },
			{ "<leader>oL", "<cmd>Obsidian link_new<cr>", mode = "v", desc = "Obsidian: Link to new note" },
			{ "<leader>ox", "<cmd>Obsidian toggle_checkbox<cr>", desc = "Obsidian: Toggle checkbox" },
			{ "<leader>ow", "<cmd>Obsidian workspace<cr>", desc = "Obsidian: Switch workspace" },
		},
	},
}
