if not vim.g.rest then
	return {}
end

local GROUP = "rest_nvim_result"

local function is_float(win)
	return vim.api.nvim_win_get_config(win).relative ~= ""
end

-- Open the response pane in a centered floating window (or focus it if open)
local function open_float()
	for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
		if vim.b[vim.api.nvim_win_get_buf(win)].__pane_group == GROUP then
			vim.api.nvim_set_current_win(win)
			return
		end
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)
	local scratch = vim.api.nvim_create_buf(false, true)
	vim.bo[scratch].bufhidden = "wipe"
	local win = vim.api.nvim_open_win(scratch, true, {
		relative = "editor",
		width = width,
		height = height,
		col = math.floor((vim.o.columns - width) / 2),
		row = math.floor((vim.o.lines - height) / 2) - 1,
		border = "rounded",
		title = " rest.nvim ",
		title_pos = "center",
	})
	require("rest-nvim.ui.result").enter(win)
	-- Same winbar rest.nvim sets lazily, which a float may miss
	vim.wo[win].winbar = "%#Normal# %{%v:lua.require('rest-nvim.ui.panes').winbar()%}"
		.. "%=%<%{%v:lua.require('rest-nvim.ui.result').stat_winbar()%}"
		.. " %#RestText#|%#Normal# %#RestText#Press %#Keyword#?%#RestText# for help%#Normal# "
	vim.wo[win].wrap = true
	vim.wo[win].cursorline = true

	-- Close the float when focus leaves it
	vim.api.nvim_create_autocmd("WinLeave", {
		group = vim.api.nvim_create_augroup("BtRestFloat", { clear = true }),
		callback = function()
			local cur = vim.api.nvim_get_current_win()
			if cur == win then
				vim.schedule(function()
					-- Keep it when focus moved to help or another float
					local now = vim.api.nvim_get_current_win()
					if vim.api.nvim_win_is_valid(win) and now ~= win and not is_float(now) then
						vim.api.nvim_win_close(win, true)
					end
				end)
			end
		end,
	})
end

-- Add a "Body" pane, shown first, holding only the (formatted) response body.
-- rest.nvim has no API for extra panes, so this wraps its pane group constructor.
local function add_body_pane()
	local lines, ft
	local paneui = require("rest-nvim.ui.panes")
	local create = paneui.create_pane_group

	---@diagnostic disable-next-line: duplicate-set-field
	paneui.create_pane_group = function(name, panes, opts)
		if name == GROUP then
			table.insert(panes, 1, {
				name = "Body",
				render = function(self)
					if lines and vim.bo[self.bufnr].filetype ~= ft then
						vim.bo[self.bufnr].filetype = ft
					end
					vim.api.nvim_buf_set_lines(self.bufnr, 0, -1, false, lines or { "Loading..." })
				end,
			})
		end
		return create(name, panes, opts)
	end

	local group = vim.api.nvim_create_augroup("BtRestBody", { clear = true })
	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "RestRequest",
		callback = function()
			lines = nil
		end,
	})
	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "RestResponse",
		callback = function()
			local body = _G.rest_response.body or ""
			ft = "text"
			if vim.fn.executable("jq") == 1 then
				local out = vim.system({ "jq", "." }, { stdin = body, text = true }):wait()
				local json = vim.trim(out.stdout or "")
				if out.code == 0 and json ~= "" then
					body, ft = json, "json"
				end
			end
			if body:find("%z") then
				body = "Binary answer"
			end
			lines = vim.split(body, "\r?\n")
		end,
	})
end

return {
	{
		"rest-nvim/rest.nvim",
		lazy = false,
		config = add_body_pane,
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

			-- Close the response float with q / <Esc> (splits from `:Rest open` are untouched)
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("BtRestFloatClose", { clear = true }),
				pattern = "rest_nvim_result",
				callback = function(args)
					for _, lhs in ipairs({ "q", "<Esc>" }) do
						vim.keymap.set("n", lhs, function()
							local win = vim.api.nvim_get_current_win()
							if is_float(win) then
								vim.api.nvim_win_close(win, true)
							else
								vim.api.nvim_feedkeys(vim.keycode(lhs), "n", false)
							end
						end, { buffer = args.buf, desc = "Close response float" })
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
			{
				"<leader>rs",
				function()
					require("rest-nvim.ui.result").clear()
					-- Parses the request under the cursor, so run it before the float takes focus
					require("rest-nvim.request").run()
					open_float()
				end,
				ft = "http",
				desc = "Send request",
			},
			{
				"<leader>rl",
				function()
					local request = require("rest-nvim.request")
					if not request.last_request() then
						vim.notify("No last request found", vim.log.levels.WARN, { title = "rest.nvim" })
						return
					end
					require("rest-nvim.ui.result").clear()
					open_float()
					request.run_last()
				end,
				ft = "http",
				desc = "Repeat last request",
			},
			{ "<leader>ro", open_float, ft = "http", desc = "Open response float" },
			{ "<leader>re", "<Cmd>Rest env select<CR>", ft = "http", desc = "Select env file" },
			{ "<leader>rv", "<Cmd>Rest env show<CR>", ft = "http", desc = "Show env file" },
			{ "<leader>rc", "<Cmd>vertical Rest cookies<CR>", ft = "http", desc = "Open cookies" },
			{ "<leader>rg", "<Cmd>vertical Rest logs<CR>", ft = "http", desc = "Open logs" },
		},
	},
}
