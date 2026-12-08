-- Reshape kotlin-lsp hover markdown for Neovim floats:
--   * move the trailing ```kotlin signature block to the top, like IntelliJ/gopls
--   * replace local [label](file:/jar:/jrt:...) links with `label`; they cannot be
--     followed from a float and their long, concealed URLs inflate the float width
-- Applied by wrapping client.request, the same hook kotlin.nvim uses, because
-- vim.lsp.buf.hover bypasses the handlers table.

local M = {}

local local_schemes = { file = true, jar = true, jrt = true }

local function strip_local_links(text)
	return (
		text:gsub("%[([^%]]-)%]%((%a+):[^%)]*%)", function(label, scheme)
			if not local_schemes[scheme] then
				return nil -- keep http(s) and other links unchanged
			end
			if label:match("^`.*`$") then
				return label
			end
			return "`" .. label .. "`"
		end)
	)
end

local function signature_first(text)
	-- Trailing fenced kotlin block; %1 reuses the opening fence (``` or ````)
	local body, fence, code = text:match("^(.-)\n?(```+)kotlin\n(.-)\n%2%s*$")
	if not body or vim.trim(body) == "" then
		return text
	end
	return fence .. "kotlin\n" .. code .. "\n" .. fence .. "\n\n---\n\n" .. vim.trim(body) .. "\n"
end

local function transform(text)
	return signature_first(strip_local_links(text))
end

---@param result lsp.Hover?
function M.patch(result)
	if type(result) ~= "table" or result.contents == nil then
		return
	end
	local contents = result.contents
	if type(contents) == "string" then
		result.contents = transform(contents)
	elseif type(contents.value) == "string" then
		contents.value = transform(contents.value)
	end
end

--- Idempotent.
---@param client vim.lsp.Client
function M.attach(client)
	if client._bt_hover_wrapped then
		return
	end
	client._bt_hover_wrapped = true

	local orig_request = client.request
	client.request = function(self, method, params, handler, bufnr)
		if handler and method == "textDocument/hover" then
			local inner = handler
			handler = function(err, result, ctx, config)
				if not err and result then
					M.patch(result)
				end
				return inner(err, result, ctx, config)
			end
		end
		return orig_request(self, method, params, handler, bufnr)
	end
end

return M
