local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- LSP
	["@lsp.type.method.dart"] = { link = "@function" },
	["@lsp.type.class.dart"] = s.type,
	["@lsp.type.enum.dart"] = s.type,
	["@lsp.mod.annotation.dart"] = s.accent,
	["@lsp.type.type.dart"] = s.type,

	-- Vim syntax
	dartFunction = { link = "Normal" },
}
