local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	ObsidianImportant = { fg = colors.custom.dark_yellow, bold = true, italic = false },
	ObsidianDone = { fg = colors.custom.red, bold = true, italic = false },
	ObsidianTilde = s.accent,
	ObsidianTodo = { fg = colors.custom.gray, bold = true, italic = false },
	ObsidianRightArrow = { fg = colors.light.purple, bold = false, italic = false },
	ObsidianRefText = { fg = colors.custom.red, bold = true, italic = false },
}
