local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- LSP
	["@lsp.type.method.kotlin"] = { link = "@function" },
	["@lsp.type.type.kotlin"] = { link = "@type.kotlin" },

	-- Tree-sitter
	["@keyword.import.kotlin"] = { link = "@keyword" },
	["@_import.kotlin"] = { fg = colors.custom.purple, bold = false, italic = false },
	["@type.kotlin"] = s.type,
	["@variable.builtin.kotlin"] = { link = "@keyword" },
}
