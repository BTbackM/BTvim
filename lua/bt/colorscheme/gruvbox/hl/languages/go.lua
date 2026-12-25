local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- LSP
	["@lsp.type.method.go"] = s.func,
	["@lsp.type.type.go"] = s.extend(s.type, { fg = colors.custom.yellow }),
	["@lsp.mod.readonly.go"] = { fg = colors.custom.neutral_blue, bold = false, italic = false },
	["@lsp.mod.defaultLibrary.go"] = { link = "@keyword" },
	["@lsp.mod.signature.go"] = s.property,
	["@lsp.typemod.function.definition.go"] = { link = "@function" },
	["@lsp.typemod.method.definition.go"] = { link = "@function" },
	["@lsp.typemod.type.struct.go"] = s.extend(s.type, { fg = colors.custom.yellow }),
	["@lsp.typemod.variable.definition.go"] = { link = "@variable.go" },
	["@lsp.typemod.variable.struct.go"] = { link = "@variable.go" },
	["@lsp.type.namespace.go"] = s.namespace,
	["@lsp.type.number.go"] = { fg = colors.light.aqua, bold = false, italic = false },
	["@lsp.type.property.go"] = s.extend(s.property, { fg = colors.custom.dark_blue }),
	["@lsp.type.parameter.go"] = { link = "GruvboxFg1" },
	["@lsp.mod.definition.go"] = {},
	["@lsp.mod.struct.go"] = s.variable,

	-- Tree-sitter
	["@type.go"] = { link = "@type" },
	["@type.builtin.go"] = { link = "@type" },
}
