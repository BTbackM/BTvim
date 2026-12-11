local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	tomlTable = s.extend(s.namespace, { bold = true }),
	tomlKey = s.extend(s.key, { fg = colors.custom.dark_blue, bold = false }),
}
