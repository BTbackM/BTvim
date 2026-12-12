-- :LspStatus and :LspClientInfo, registered in bt.core.lsp

local M = {}

local ns = vim.api.nvim_create_namespace("bt-lsp-status")

-- Label, method, static server capability. A method that is supported without its
-- static capability was registered dynamically after startup.
local features = {
	{ "Completion", "textDocument/completion", "completionProvider" },
	{ "Signature help", "textDocument/signatureHelp", "signatureHelpProvider" },
	{ "Hover", "textDocument/hover", "hoverProvider" },
	{ "Definition", "textDocument/definition", "definitionProvider" },
	{ "Declaration", "textDocument/declaration", "declarationProvider" },
	{ "Type definition", "textDocument/typeDefinition", "typeDefinitionProvider" },
	{ "Implementation", "textDocument/implementation", "implementationProvider" },
	{ "References", "textDocument/references", "referencesProvider" },
	{ "Call hierarchy", "textDocument/prepareCallHierarchy", "callHierarchyProvider" },
	{ "Document symbols", "textDocument/documentSymbol", "documentSymbolProvider" },
	{ "Workspace symbols", "workspace/symbol", "workspaceSymbolProvider" },
	{ "Document highlight", "textDocument/documentHighlight", "documentHighlightProvider" },
	{ "Rename", "textDocument/rename", "renameProvider" },
	{ "Code actions", "textDocument/codeAction", "codeActionProvider" },
	{ "Code lens", "textDocument/codeLens", "codeLensProvider" },
	{ "Formatting", "textDocument/formatting", "documentFormattingProvider" },
	{ "Range formatting", "textDocument/rangeFormatting", "documentRangeFormattingProvider" },
	{ "Pull diagnostics", "textDocument/diagnostic", "diagnosticProvider" },
	{ "Inlay hints", "textDocument/inlayHint", "inlayHintProvider" },
	{ "Semantic tokens", "textDocument/semanticTokens/full", "semanticTokensProvider" },
	{ "Folding", "textDocument/foldingRange", "foldingRangeProvider" },
}

local severities = {
	{ vim.diagnostic.severity.ERROR, "error", "errors" },
	{ vim.diagnostic.severity.WARN, "warning", "warnings" },
	{ vim.diagnostic.severity.INFO, "info", "info" },
	{ vim.diagnostic.severity.HINT, "hint", "hints" },
}

---@param lines string[]
---@param opts { width: integer, height: integer, filetype: string }
---@return integer bufnr
local function open_float(lines, opts)
	local width = math.max(1, math.min(opts.width, vim.o.columns - 4))
	local height = math.max(1, math.min(opts.height, vim.o.lines - 6))

	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].filetype = opts.filetype
	vim.bo[buf].modifiable = false

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = math.floor((vim.o.columns - width) / 2),
		row = math.floor((vim.o.lines - height) / 3),
		style = "minimal",
		border = "rounded",
	})
	vim.wo[win].winhl = "Normal:NormalFloat"
	vim.wo[win].wrap = false

	for _, key in ipairs({ "q", "<Esc>" }) do
		vim.keymap.set("n", key, "<Cmd>close<CR>", { buffer = buf, nowait = true })
	end

	return buf
end

---@param client vim.lsp.Client
---@return string
local function client_state(client)
	-- vim.lsp.get_clients() only returns initialized clients
	local state = client:is_stopped() and "stopping" or "ready"
	local version = vim.tbl_get(client, "server_info", "version")
	if type(version) ~= "string" then
		return state
	end
	-- gopls reports its whole build info as JSON
	local ok, info = pcall(vim.json.decode, version)
	if ok and type(info) == "table" then
		version = info.Version
	end
	return version and ("%s, version %s"):format(state, version) or state
end

---@param cmd any
---@return string
local function format_cmd(cmd)
	if type(cmd) == "table" then
		return table.concat(cmd, " ")
	end
	return type(cmd) == "function" and "(started by a Lua function)" or "(none)"
end

---@param client vim.lsp.Client
---@param bufnr integer
---@return string
local function format_diagnostics(client, bufnr)
	-- Push and pull diagnostics use separate namespaces: nvim.lsp.<name>.<id>[.<pull id>]
	local prefix = ("nvim.lsp.%s.%d"):format(client.name, client.id)
	local counts = {}
	local namespaces = vim.diagnostic.get_namespaces()
	for _, diagnostic in ipairs(vim.diagnostic.get(bufnr)) do
		local namespace = namespaces[diagnostic.namespace]
		local name = namespace and namespace.name or ""
		if name == prefix or vim.startswith(name, prefix .. ".") then
			counts[diagnostic.severity] = (counts[diagnostic.severity] or 0) + 1
		end
	end

	local parts = {}
	for _, severity in ipairs(severities) do
		local count = counts[severity[1]]
		if count then
			table.insert(parts, ("%d %s"):format(count, count == 1 and severity[2] or severity[3]))
		end
	end
	return #parts > 0 and table.concat(parts, ", ") or "none"
end

--- Best guess, Neovim does not record why a config was skipped.
---@param config vim.lsp.Config
---@param bufnr integer
---@return string
local function skip_reason(config, bufnr)
	if type(config.cmd) == "table" and vim.fn.executable(config.cmd[1]) == 0 then
		return config.cmd[1] .. " is not executable"
	end
	if #vim.lsp.get_clients({ name = config.name }) > 0 then
		return "running, but not for this buffer"
	end
	if type(config.root_dir) == "function" then
		return "still starting, no project root for this buffer, or failed to start"
	end
	if config.workspace_required and not vim.fs.root(bufnr, config.root_markers or {}) then
		return "no project root for this buffer"
	end
	return "still starting or failed to start, see " .. vim.fn.fnamemodify(vim.lsp.log.get_filename(), ":~")
end

---@param bufnr integer
---@return string[] lines
---@return { [1]: integer, [2]: integer, [3]: integer, [4]: string }[] marks Row, start column, end column, highlight
local function build_status(bufnr)
	local clients = vim.lsp.get_clients({ bufnr = bufnr })
	local filetype = vim.bo[bufnr].filetype
	local lines, marks = {}, {}

	local function add(text, hl)
		table.insert(lines, text)
		if hl then
			table.insert(marks, { #lines - 1, 0, #text, hl })
		end
	end

	local function add_field(label, value)
		-- A newline in a server-provided value would break nvim_buf_set_lines
		add(("   • %s: %s"):format(label, (value:gsub("%s*\n%s*", " "))))
	end

	-- Header
	local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
	add(
		("  LSP Status for buffer %d: %s (%s)"):format(
			bufnr,
			name ~= "" and name or "[No Name]",
			filetype ~= "" and filetype or "no filetype"
		),
		"Title"
	)
	add("")
	if #clients == 0 then
		add("  No active LSP clients", "DiagnosticWarn")
	end

	-- Clients
	local attached = {}
	for i, client in ipairs(clients) do
		attached[client.name] = true
		if i > 1 then
			add("")
		end
		add(("%d. %s (ID: %d)"):format(i, client.name, client.id), "Function")
		add_field("Status", client_state(client))
		add_field("Root", client.root_dir and vim.fn.fnamemodify(client.root_dir, ":~") or "(none, single file)")
		add_field("Filetypes", table.concat(client.config.filetypes or { filetype }, ", "))
		add_field("Cmd", format_cmd(client.config.cmd))
		add_field("Encoding", client.offset_encoding)
		add_field("Attached buffers", tostring(vim.tbl_count(client.attached_buffers)))
		add_field("Diagnostics", format_diagnostics(client, bufnr))
	end

	-- Enabled for this filetype, but not attached
	local skipped = vim.tbl_filter(function(config)
		return not attached[config.name]
	end, vim.lsp.get_configs({ enabled = true, filetype = filetype }))
	if #skipped > 0 then
		table.sort(skipped, function(a, b)
			return a.name < b.name
		end)
		add("")
		add("  Enabled, but not attached", "Title")
		for _, config in ipairs(skipped) do
			add_field(config.name, skip_reason(config, bufnr))
		end
	end

	if #clients == 0 then
		return lines, marks
	end

	-- Capability table, one column per client
	local label_width = 22
	local widths = {}
	local header = (" "):rep(label_width)
	for i, client in ipairs(clients) do
		widths[i] = math.max(#client.name, #"yes (dyn)") + 2
		header = header .. client.name .. (" "):rep(widths[i] - #client.name)
	end

	add("")
	add("  Capabilities", "Title")
	add((header:gsub("%s+$", "")), "Function")

	local has_dynamic = false
	for _, feature in ipairs(features) do
		local label, method, capability = unpack(feature)
		local row = "  " .. label .. (" "):rep(label_width - #label - 2)
		local row_marks = {}
		for i, client in ipairs(clients) do
			local cell, hl = "-", "Comment"
			if client:supports_method(method, bufnr) then
				local static = vim.tbl_get(client, "server_capabilities", capability)
				cell, hl = static and "yes" or "yes (dyn)", "DiagnosticOk"
				has_dynamic = has_dynamic or not static
			end
			table.insert(row_marks, { #lines, #row, #row + #cell, hl })
			row = row .. cell .. (" "):rep(widths[i] - #cell)
		end
		add((row:gsub("%s+$", "")))
		vim.list_extend(marks, row_marks)
	end

	if has_dynamic then
		add("")
		add("  dyn: registered by the server after startup", "Comment")
	end

	return lines, marks
end

function M.status()
	local lines, marks = build_status(vim.api.nvim_get_current_buf())

	local width = 0
	for _, line in ipairs(lines) do
		width = math.max(width, vim.fn.strdisplaywidth(line))
	end

	local buf = open_float(lines, { width = width + 2, height = #lines, filetype = "lspstatus" })
	for _, mark in ipairs(marks) do
		vim.api.nvim_buf_set_extmark(buf, ns, mark[1], mark[2], { end_col = mark[3], hl_group = mark[4] })
	end
end

--- Raw capabilities and settings, for one client or for all clients of the current buffer.
---@param name string?
function M.client_info(name)
	local filter = name and { name = name } or { bufnr = vim.api.nvim_get_current_buf() }
	local clients = vim.lsp.get_clients(filter)
	if #clients == 0 then
		vim.notify(name and ("No active LSP client named " .. name) or "No active LSP clients", vim.log.levels.WARN)
		return
	end

	local lines = {}
	for _, client in ipairs(clients) do
		local info = {
			server_info = client.server_info,
			root_dir = client.root_dir,
			settings = client.settings,
			init_options = client.config.init_options,
			server_capabilities = client.server_capabilities,
			dynamic_capabilities = client.dynamic_capabilities.capabilities,
		}
		table.insert(lines, ("-- %s (ID: %d)"):format(client.name, client.id))
		vim.list_extend(lines, vim.split(vim.inspect(info), "\n"))
		table.insert(lines, "")
	end

	open_float(lines, {
		width = math.floor(vim.o.columns * 0.8),
		height = math.floor(vim.o.lines * 0.8),
		filetype = "lua",
	})
end

---@param arg_lead string
---@return string[]
function M.complete_clients(arg_lead)
	local names = {}
	for _, client in ipairs(vim.lsp.get_clients()) do
		if vim.startswith(client.name, arg_lead) then
			names[client.name] = true
		end
	end
	names = vim.tbl_keys(names)
	table.sort(names)
	return names
end

return M
