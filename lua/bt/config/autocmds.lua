local function map_csproj_picker(bufnr, root)
	vim.keymap.set("n", "<leader>fp", function()
		require("telescope.builtin").find_files({
			cwd = root,
			find_command = { "rg", "--files", "--glob", "*.csproj" },
			prompt_title = "C# Projects",
		})
	end, { buffer = bufnr, desc = "LSP: Find C# projects" })
end

local function_kinds = { [6] = true, [9] = true, [12] = true, [25] = true } -- Method, Constructor, Function, Operator

--- Closes the outermost fold that contains `lnum` and lies inside lines `first`..`last`.
--- Returns false when there is none.
local function close_fold_within(lnum, first, last)
	-- `:foldclose` only closes the innermost open fold at a line, so walk outwards one fold at a
	-- time until the next one would leave the symbol (class, region, ...).
	local start, finish, steps = nil, nil, 0
	local s, e = vim.fn.foldclosed(lnum), vim.fn.foldclosedend(lnum)
	while true do
		vim.cmd("silent! " .. lnum .. "foldclose")
		local new_s, new_e = vim.fn.foldclosed(lnum), vim.fn.foldclosedend(lnum)
		if new_s == s and new_e == e then
			break -- nothing left to close
		end
		s, e, steps = new_s, new_e, steps + 1
		if s < first or e > last then
			break
		end
		start, finish = s, e
	end
	-- Undo the walk, then close only the fold it found, from that fold's own first line.
	for _ = 1, steps do
		vim.cmd(lnum .. "foldopen")
	end
	if not start then
		return false
	end
	for _ = 1, vim.fn.foldlevel(start) do
		vim.cmd(start .. "foldclose")
		if vim.fn.foldclosedend(start) >= finish then
			break
		end
	end
	return true
end

local function fold_functions(bufnr)
	local win = vim.api.nvim_get_current_win()
	local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
	vim.lsp.buf_request_all(bufnr, "textDocument/documentSymbol", params, function(results)
		if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= bufnr then
			return
		end
		local ranges = {}
		local function walk(symbols)
			for _, sym in ipairs(symbols or {}) do
				local range = sym.range or (sym.location and sym.location.range)
				if function_kinds[sym.kind] and range and range.start.line < range["end"].line then
					table.insert(ranges, { range.start.line + 1, range["end"].line + 1 })
				end
				walk(sym.children)
			end
		end
		for _, res in pairs(results) do
			walk(res.result)
		end
		-- Innermost first: a nested function has to be closed while its parent is still open.
		table.sort(ranges, function(a, b)
			if a[1] ~= b[1] then
				return a[1] > b[1]
			end
			return a[2] < b[2]
		end)
		vim.api.nvim_win_call(win, function()
			-- Not `zR`: it changes 'foldlevel', which nvim-ufo needs to stay high.
			vim.cmd("silent! %foldopen!")
			for _, range in ipairs(ranges) do
				-- The body is the last fold inside the symbol, wherever the server starts it.
				for lnum = range[2], range[1], -1 do
					if close_fold_within(lnum, range[1], range[2]) then
						break
					end
				end
			end
		end)
	end)
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
	callback = function(event)
		local kmap = function(keys, func, desc, mode)
			mode = mode or "n"
			vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
		end

		local builtin = require("telescope.builtin")
		kmap("gl", vim.diagnostic.open_float, "Open float diagnostic")
		kmap("gO", builtin.lsp_document_symbols, "Document Symbols")
		kmap("gra", vim.lsp.buf.code_action, "Code Action", { "n", "x" })
		kmap("grd", vim.lsp.buf.definition, "Definition")
		kmap("grD", vim.lsp.buf.declaration, "Declaration")
		kmap("gri", builtin.lsp_implementations, "Implementations")
		kmap("grn", vim.lsp.buf.rename, "Rename")
		kmap("grt", vim.lsp.buf.type_definition, "Type Definition")
		kmap("grr", builtin.lsp_references, "References")
		kmap("gW", builtin.lsp_dynamic_workspace_symbols, "Workspace Symbols")

		local function client_supports_method(client, method, bufnr)
			if vim.fn.has("nvim-0.11") == 1 then
				return client:supports_method(method, bufnr)
			else
				return client.supports_method(method, { bufnr = bufnr })
			end
		end

		kmap("K", function()
			vim.lsp.buf.hover({
				max_width = math.floor(vim.o.columns * 0.6),
				max_height = math.floor(vim.o.lines * 0.5),
			})
		end, "Hover")

		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if client and client.name == "roslyn" then
			map_csproj_picker(event.buf, client.root_dir)
		end
		if client and client.name == "kotlin_lsp" then
			require("bt.core.kotlin-hover").attach(client)
		end

		if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_documentSymbol, event.buf) then
			kmap("<leader>zf", function()
				fold_functions(event.buf)
			end, "Fold functions/methods")
			kmap("<leader>zF", "<Cmd>silent! %foldopen!<CR>", "Unfold all")
		end

		if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
			kmap("<leader>th", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
			end, "Toggle inlay hints")
		end
	end,
})

vim.api.nvim_create_autocmd("BufEnter", {
	group = vim.api.nvim_create_augroup("roslyn-csproj", { clear = true }),
	pattern = "*.csproj",
	callback = function(event)
		local file = vim.fs.normalize(vim.api.nvim_buf_get_name(event.buf))
		for _, client in ipairs(vim.lsp.get_clients({ name = "roslyn" })) do
			local root = client.root_dir and vim.fs.normalize(client.root_dir)
			if root and file:sub(1, #root + 1) == root .. "/" then
				map_csproj_picker(event.buf, client.root_dir)
				return
			end
		end
	end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight yanked text",
	group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
	callback = function()
		vim.highlight.on_yank()
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "python",
	callback = function()
		vim.bo.tabstop = 2
		vim.bo.shiftwidth = 2
		vim.bo.expandtab = true
	end,
})

local languages = {
	"go",
	"kotlin",
}
vim.api.nvim_create_autocmd("FileType", {
	pattern = languages,
	callback = function(event)
		-- A parser/query mismatch must not abort FileType, or ft-lazy plugins (kotlin.nvim) never load
		local ok, err = pcall(vim.treesitter.start, event.buf)
		if not ok then
			vim.notify_once("Treesitter: " .. tostring(err):match("[^\n]*"), vim.log.levels.WARN)
		end
	end,
})
