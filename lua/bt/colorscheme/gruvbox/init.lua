local M = {}

function M.apply()
	local highlights = require("bt.colorscheme.gruvbox.loader").load()
	for name, definition in pairs(highlights) do
		vim.api.nvim_set_hl(0, name, definition)
	end
end

function M.reload()
	for name in pairs(package.loaded) do
		if name:match("^bt%.colorscheme%.gruvbox%.") then
			package.loaded[name] = nil
		end
	end
	vim.cmd.colorscheme("gruvbox")
end

function M.setup()
	vim.o.background = "light"
	require("gruvbox").setup({
		bold = true,
		contrast = "soft",
		terminal_colors = true,
		transparent_mode = false,
	})

	-- Replace groups after Gruvbox loads; its overrides merge in unwanted defaults.
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("BtGruvbox", { clear = true }),
		pattern = "gruvbox",
		callback = M.apply,
	})
	vim.api.nvim_create_user_command("GruvboxReload", M.reload, {
		desc = "Reload the Gruvbox palette, styles and highlight modules",
	})
end

return M
