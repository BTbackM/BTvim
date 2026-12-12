local capabilities = vim.lsp.protocol.make_client_capabilities()

vim.lsp.config("lua_ls", {
	filetypes = { "lua" },
	root_markers = {
		".luarc.json",
		".luarc.jsonc",
		".luacheckrc",
		".stylua.toml",
		"stylua.toml",
		"selene.toml",
		"selene.yml",
		".git",
	},
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			completion = { callSnippet = "Replace" },
			workspace = {
				checkThirdParty = false,
			},
		},
	},
})

vim.lsp.config("gopls", {
	capabilities = vim.tbl_deep_extend("force", capabilities, {
		workspace = {
			didChangeWatchedFiles = {
				dynamicRegistration = true,
			},
		},
	}),
	init_options = {
		semanticTokens = true,
	},
})

vim.lsp.config("basedpyright", {
	settings = {
		basedpyright = {
			analysis = {
				typeCheckingMode = "standard",
			},
		},
	},
})

vim.lsp.config("html", {
	filetypes = { "html", "cshtml" },
	capabilities = capabilities,
})

vim.lsp.config("cssls", {
	settings = {
		css = { lint = { unknownAtRules = "ignore" } },
		scss = { lint = { unknownAtRules = "ignore" } },
		less = { lint = { unknownAtRules = "ignore" } },
	},
})

vim.lsp.config("lemminx", {
	settings = {
		xml = {
			format = {
				enabled = true,
				splitAttributes = "preserve",
				maxLineWidth = 120,
			},
		},
	},
})

vim.lsp.enable({
	"angularls",
	"astro",
	"basedpyright",
	"bashls",
	"cssls",
	-- "csharp_ls",
	"gopls",
	"html",
	-- "kotlin_language_server",
	-- "kotlin_lsp", -- started by kotlin.nvim, enabling it here breaks its settings and inlay hints
	"lemminx",
	"lua_ls",
	-- "omnisharp",
	"roslyn",
	"ruff",
	"tailwindcss",
	"taplo",
	"ts_ls",
})

vim.diagnostic.config({
	virtual_text = false,
	update_in_insert = false,
	underline = true,
	severity_sort = true,
	float = {
		border = "rounded",
		source = "if_many",
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "",
			[vim.diagnostic.severity.WARN] = "",
			[vim.diagnostic.severity.INFO] = "󰋼",
			[vim.diagnostic.severity.HINT] = "󰛨",
		},
	},
})

vim.api.nvim_create_user_command("LspStatus", function()
	require("bt.core.lsp-status").status()
end, { desc = "Show LSP status and capabilities" })

vim.api.nvim_create_user_command("LspClientInfo", function(args)
	require("bt.core.lsp-status").client_info(args.fargs[1])
end, {
	nargs = "?",
	complete = function(arg_lead)
		return require("bt.core.lsp-status").complete_clients(arg_lead)
	end,
	desc = "Show raw LSP client capabilities and settings",
})

-- Workaround: Neovim drops all but the first semantic token on closed fold lines, remove once fixed upstream
local highlighter = vim.lsp.semantic_tokens.__STHighlighter
if highlighter and highlighter.on_win then
	for i = 1, math.huge do
		local name = debug.getupvalue(highlighter.on_win, i)
		if not name then
			break
		end
		if name == "check_fold" then
			debug.setupvalue(highlighter.on_win, i, function(lnum, foldend)
				if foldend and lnum <= foldend then
					return true, foldend
				end
				local start = vim.fn.foldclosed(lnum)
				if start == -1 or start == lnum then
					return false, nil
				end
				return true, vim.fn.foldclosedend(lnum)
			end)
			break
		end
	end
end
