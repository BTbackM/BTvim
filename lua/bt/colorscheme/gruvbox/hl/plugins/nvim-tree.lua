local colors = require("bt.colorscheme.gruvbox.colors")
local s = require("bt.colorscheme.gruvbox.styles")

return {
	NvimTreeFolderIcon = s.accent,
	NvimTreeFolderName = { link = "NvimTreeFolderIcon" },
	NvimTreeOpenedFolderName = { link = "NvimTreeFolderIcon" },
	NvimTreeEmptyFolderName = { link = "NvimTreeFolderIcon" },
	NvimTreeRootFolder = { link = "NvimTreeFolderIcon" },
	NvimTreeGitFileDirtyHL = { fg = colors.custom.red, bold = false, italic = false },
	NvimTreeGitDirty = { link = "NvimTreeGitFileDirtyHL" },
	NvimTreeGitFileStagedHL = { fg = colors.light.green, bold = true, italic = false },
	NvimTreeGitStaged = { link = "NvimTreeGitFileStagedHL" },
	NvimTreeGitStagedIcon = { link = "NvimTreeGitFileStagedHL" },
	NvimTreeGitFileNewHL = { fg = colors.light.aqua, bold = false, italic = false },
	NvimTreeSpecialFile = { fg = colors.custom.red, bold = true, italic = false },
	NvimTreeExecFile = { fg = colors.custom.dark_pink, bold = false, italic = false },
}
