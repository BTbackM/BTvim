if not vim.g.rest then
	return {}
end

return {
	{
		"rest-nvim/rest.nvim",
		lazy = false,
		dependencies = {
			{
				"nvim-treesitter/nvim-treesitter",
				branch = "main",
				-- Rebuild parsers on update, or the bundled queries drift ahead of compiled parsers
				build = ":TSUpdate",
				opts = function(_, opts)
					opts.ensure_installed = opts.ensure_installed or {}
					table.insert(opts.ensure_installed, "http")
				end,
			},
		},
		init = function()
			vim.filetype.add({ extension = { rest = "http" } })

			-- Upstream `run_last` waits for the response outside an async task, so
			-- `:Rest last` always reports "request failed". Run it inside one.
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("BtRestLast", { clear = true }),
				pattern = "http",
				once = true,
				callback = function()
					local request = require("rest-nvim.request")
					local run_last = request.run_last
					request.run_last = function()
						require("nio").run(run_last)
					end
				end,
			})

			-- Response bodies are formatted with `gq`, which needs a JSON formatter
			if vim.fn.executable("jq") == 1 then
				vim.api.nvim_create_autocmd("FileType", {
					group = vim.api.nvim_create_augroup("BtRest", { clear = true }),
					pattern = "json",
					callback = function(args)
						vim.bo[args.buf].formatprg = "jq ."
					end,
				})
			end
		end,
		-- `<leader>rr` is left alone, it restarts Neovim
		keys = {
			{ "<leader>rs", "<Cmd>Rest run<CR>", ft = "http", desc = "Send request" },
			{ "<leader>rl", "<Cmd>Rest last<CR>", ft = "http", desc = "Repeat last request" },
			{ "<leader>ro", "<Cmd>vertical Rest open<CR>", ft = "http", desc = "Open response pane" },
			{ "<leader>re", "<Cmd>Rest env select<CR>", ft = "http", desc = "Select env file" },
			{ "<leader>rv", "<Cmd>Rest env show<CR>", ft = "http", desc = "Show env file" },
			{ "<leader>rc", "<Cmd>vertical Rest cookies<CR>", ft = "http", desc = "Open cookies" },
			{ "<leader>rg", "<Cmd>vertical Rest logs<CR>", ft = "http", desc = "Open logs" },
		},
	},
}
