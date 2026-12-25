local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- LSP
	["@lsp.type.class.python"] = s.type,
	["@lsp.type.method.python"] = s.func,
	["@lsp.type.namespace.python"] = s.extend(s.namespace, { fg = colors.custom.purple }),

	-- Tree-sitter
	["@keyword.import.python"] = { link = "@keyword" },

	-- Vim syntax
	pythonInclude = { link = "@keyword" },
	pythonStatement = { link = "@keyword" },
	pythonNumber = s.constant,
	pythonRepeat = { link = "@keyword" },
	pythonConditional = { link = "@keyword" },
	pythonOperator = { link = "@keyword" },
	pythonEscape = { fg = colors.light.aqua, bold = false, italic = false },
	pythonBoolean = s.constant,
}
