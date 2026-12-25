local s = require("bt.colorscheme.gruvbox.styles")

return {
	["@type.builtin.sql"] = s.keyword,
	["@number.sql"] = s.constant,
	["@number.float.sql"] = { link = "@number.sql" },
	["@type.sql"] = {},
}
