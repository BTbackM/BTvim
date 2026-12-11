local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	["@constant.macro.razor"] = s.directive,
	["@type.razor"] = { fg = colors.custom.gray, bold = false, italic = false },
}
