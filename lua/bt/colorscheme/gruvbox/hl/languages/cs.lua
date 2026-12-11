local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- LSP
	["@lsp.type.struct.cs"] = { link = "class.cs" },
	["@lsp.type.interface.cs"] = { fg = colors.custom.dark_pink, bold = false, italic = false, nocombine = true },
	["@lsp.type.recordClass.cs"] = { link = "@lsp.type.struct.cs" },
	["@lsp.type.class.cs"] = { link = "@lsp.type.struct.cs" },
	["@lsp.typemod.class.static.cs"] = { fg = colors.custom.dark_pink, bold = false, italic = false, nocombine = true },
	["@lsp.type.method.cs"] = { link = "@function" },
	["@lsp.type.extensionMethodName.cs"] = { link = "@function" },
	["@lsp.type.extensionMethod.cs"] = { link = "@function" },
	["@lsp.typemod.method.static.cs"] = s.extend(s.func, { bold = false, nocombine = true }),
	["@lsp.type.number.cs"] = s.constant,
	["@lsp.type.identifier.cs"] = { link = "@function" },
	["@lsp.type.parameter.cs"] = { link = "GruvboxFg1" },
	["@lsp.type.controlKeyword.cs"] = { link = "@keyword" },
	["@lsp.type.property.cs"] = { link = "GruvboxFg1" },
	["@lsp.type.preprocessorText.cs"] = { link = "@string" },
	["@lsp.type.macro.cs"] = s.accent,
	["@lsp.type.label.cs"] = { fg = colors.custom.dark_pink, bold = true, italic = false },
	["@lsp.type.enumMember.cs"] = { fg = colors.custom.dark_pink, bold = false, italic = false },
	["@lsp.type.enum.cs"] = { link = "class.cs" },

	-- Vim syntax
	["class.cs"] = s.extend(s.type, { fg = colors.custom.yellow }),
}
