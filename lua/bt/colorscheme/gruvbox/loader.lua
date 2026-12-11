local M = {}
local root = vim.fs.joinpath(vim.fn.stdpath("config"), "lua/bt/colorscheme/gruvbox/hl")

local function discover(directory)
	local modules = {}
	for file, kind in vim.fs.dir(vim.fs.joinpath(root, directory)) do
		local name = file:match("^([%w_-]+)%.lua$")
		if name and kind == "file" then
			table.insert(modules, directory .. "." .. name)
		end
	end
	table.sort(modules)
	return modules
end

function M.load()
	local highlights = {}
	local names = {}

	local function layer(modules)
		local owners = {}
		for _, module in ipairs(modules) do
			local groups = require("bt.colorscheme.gruvbox.hl." .. module)
			for name, definition in pairs(groups) do
				local key = name:lower()
				if owners[key] then
					error(("Duplicate highlight %s in %s and %s"):format(name, owners[key], module))
				end
				owners[key] = module
				-- Neovim group names are case-insensitive, Lua keys are not.
				if names[key] then
					highlights[names[key]] = nil
				end
				names[key] = name
				highlights[name] = definition
			end
		end
	end

	layer({ "editor" })
	layer({ "syntax" })
	layer({ "treesitter" })
	layer({ "lsp" })
	layer(discover("plugins"))
	layer(discover("languages"))
	layer({ "overrides" })
	return highlights
end

return M
