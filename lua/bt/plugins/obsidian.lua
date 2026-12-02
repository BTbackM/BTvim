if not vim.g.obsidian then
	return {}
end

local os_key = vim.fn.has("win32") == 1 and "windows" or "linux"

local vaults = {
	{ name = "General", path = { linux = "/home/bt/Documents/BT", windows = "~/Documents/BT" } },
	{ name = "Personal", path = { linux = "/mnt/d/Personal", windows = "~/Documents/BT" } },
	{ name = "Work", path = { linux = "/mnt/d/OB/ICC", windows = "~/Documents/BT" } },
}

local workspaces = {}
for _, v in ipairs(vaults) do
	if v.path[os_key] then
		table.insert(workspaces, { name = v.name, path = v.path[os_key] })
	end
end

local function sync_kind()
	local ok, status = pcall(require, "obsidian.sync.status")
	return ok and status.state.kind or "unknown"
end

local function vault_info()
	local ws = Obsidian and Obsidian.workspace
	if not ws then
		return vim.notify("Obsidian: no active workspace", vim.log.levels.WARN)
	end
	vim.notify(("Vault: %s (%s)\nSync: %s"):format(ws.name, tostring(ws.path), sync_kind()), vim.log.levels.INFO)
end

local function toggle_sync()
	local sync = require("obsidian.sync")
	if sync_kind() == "paused" then
		sync.start()
	else
		sync.pause()
	end
end

local opts = {
	legacy_commands = false,
	workspaces = workspaces,
	-- Use the typed name as the filename (like the Obsidian app); random id only when empty.
	note_id_func = function(title)
		if title and title ~= "" then
			return title
		end
		return require("obsidian.builtin").zettel_id()
	end,
	daily_notes = {
		folder = "Daily",
	},
	picker = {
		name = "telescope.nvim",
	},
	checkbox = {
		order = { " ", ">", "~", "!", "v" },
	},
	sync = {
		enabled = true,
		trigger = "continuous",
	},
	ui = {
		enable = false, -- checkbox/UI rendering handled by render-markdown.nvim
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
			{ "<leader>oS", "<cmd>Obsidian sync<cr>", desc = "Obsidian: Sync menu" },
			{ "<leader>oi", vault_info, desc = "Obsidian: Vault and sync info" },
			{ "<leader>oy", toggle_sync, desc = "Obsidian: Start/pause sync" },
			{ "<leader>ow", "<cmd>Obsidian workspace<cr>", desc = "Obsidian: Switch workspace" },
		},
	},
}
