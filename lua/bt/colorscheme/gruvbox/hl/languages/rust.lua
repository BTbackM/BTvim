local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- LSP
	["@lsp.type.decorator.rust"] = { fg = colors.custom.purple, bold = false, italic = false },
	["@lsp.type.operator.rust"] = s.operator,
	["@lsp.type.attributeBracket.rust"] = { link = "@lsp.type.operator.rust" },
	["@lsp.type.struct.rust"] = { link = "@type.rust" },
	["@lsp.type.interface.rust"] = { link = "@type.rust" },
	["@lsp.type.number.rust"] = s.constant,

	-- Tree-sitter
	["@type.rust"] = s.type,

	-- Vim syntax
	rustFoldBraces = s.punctuation,
	rustKeyword = s.keyword,
	rustModPath = { link = "@lsp.type.namespace.rust" },
	rustModPathSep = { link = "@lsp.type.operator.rust" },
	rustFuncCall = s.call,
	rustMacro = s.call,
	rustTrait = { fg = colors.custom.purple, bold = false, italic = false },
}
