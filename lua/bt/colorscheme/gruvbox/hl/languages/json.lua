local s = require("bt.colorscheme.gruvbox.styles")

return {
	jsonKeyword = s.extend(s.key, { bold = false }),
	jsonBoolean = s.constant,
	jsonString = { link = "@string" },
}
