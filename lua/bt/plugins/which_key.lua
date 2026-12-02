if not vim.g.which_key then
	return {}
end

local opts = {
	delay = 0,
	icons = {
		mappings = vim.g.have_nerd_font,
		keys = vim.g.have_nerd_font and {} or {
			Up = "<Up> ",
			Down = "<Down> ",
			Left = "<Left> ",
			Right = "<Right> ",
			C = "<C-…> ",
			M = "<M-…> ",
			D = "<D-…> ",
			S = "<S-…> ",
			CR = "<CR> ",
			Esc = "<Esc> ",
			ScrollWheelDown = "<ScrollWheelDown> ",
			ScrollWheelUp = "<ScrollWheelUp> ",
			NL = "<NL> ",
			BS = "<BS> ",
			Space = "<Space> ",
			Tab = "<Tab> ",
			F1 = "<F1>",
			F2 = "<F2>",
			F3 = "<F3>",
			F4 = "<F4>",
			F5 = "<F5>",
			F6 = "<F6>",
			F7 = "<F7>",
			F8 = "<F8>",
			F9 = "<F9>",
			F10 = "<F10>",
			F11 = "<F11>",
			F12 = "<F12>",
		},
	},
	spec = {
		{
			mode = { "n", "v" },
			{ "<leader>f", group = "Find" },
			{ "<leader>g", group = "Git" },
			{ "<leader>l", group = "LSP" },
			{ "<leader>c", group = "Conform" },
			{ "<leader>R", group = "Request" },
			{ "<leader>d", group = "Diagnostics" },
			{ "<leader>z", group = "Fold" },
		},
	},
}

local kmaps = {
	-- LSP
	{ "<leader>ls", ":LspStatus<CR>", desc = "LSP Status" },
	{ "<leader>li", ":LspClientInfo<CR>", desc = "LSP Client Info" },

	-- Git
	{ "<leader>gt", ":Gitsigns toggle_current_line_blame<CR>", desc = "Toggle blame" },

	-- Conform
	{
		"<leader>cf",
		function()
			require("conform").format({
				timeout_ms = 5000,
				lsp_format = "fallback",
			})
		end,
		desc = "Conform format",
	},
	{
		"<leader>cf",
		function()
			local opts = {
				timeout_ms = 5000,
				lsp_format = "fallback",
			}
			if vim.api.nvim_get_mode().mode == "V" then
				local start_row, end_row = vim.fn.line("v"), vim.fn.line(".")
				if start_row > end_row then
					start_row, end_row = end_row, start_row
				end
				local last_line = vim.api.nvim_buf_get_lines(0, end_row - 1, end_row, true)[1]
				opts.range = { ["start"] = { start_row, 0 }, ["end"] = { end_row, #last_line } }
			end
			require("conform").format(opts, function(err)
				if not err then
					vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "n", false)
				end
			end)
		end,
		mode = "x",
		desc = "Conform format selection",
	},

	-- Diagnostics
	{
		"<leader>dn",
		function()
			vim.diagnostic.jump({
				count = 1,
				float = true,
			})
		end,
		desc = "Next diagnostic",
	},
	{
		"<leader>dp",
		function()
			vim.diagnostic.jump({
				count = -1,
				float = true,
			})
		end,
		desc = "Prev diagnostic",
	},
	{
		"<leader>dN",
		function()
			vim.diagnostic.jump({
				count = 1,
				float = true,
				severity = vim.diagnostic.severity.ERROR,
			})
		end,
		desc = "Next error",
	},
	{
		"<leader>dP",
		function()
			vim.diagnostic.jump({
				count = -1,
				float = true,
				severity = vim.diagnostic.severity.ERROR,
			})
		end,
		desc = "Prev error",
	},

	-- Rest
	-- { "<leader>rc", ":Rest cookies<CR>", desc = "Rest cookies" },
	-- { "<leader>rr", ":Rest run<CR>", desc = "Rest run" },
	-- { "<leader>rl", ":Rest last<CR>", desc = "Rest last request" },
}

return {
	{
		"folke/which-key.nvim",
		event = "VimEnter",
		opts = opts,
		keys = kmaps,
	},
}
