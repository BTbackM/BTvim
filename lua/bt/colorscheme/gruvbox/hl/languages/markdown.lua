local colors = require("bt.colorscheme.gruvbox.colors")

return {
	["@keyword.directive.markdown"] = { link = "@string" },
	["@markup.link.label.markdown_inline"] = { fg = colors.custom.orange, bold = true, italic = false },
}
