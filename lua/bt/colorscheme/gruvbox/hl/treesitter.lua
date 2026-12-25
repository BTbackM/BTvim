local s = require("bt.colorscheme.gruvbox.styles")

return {
	["@markup.strong"] = s.accent,
	["@function"] = s.func,
	["@function.builtin"] = { link = "@function" },
	["@function.method"] = { link = "@function" },
	["@function.call"] = s.call,
	["@function.method.call"] = { link = "@function.call" },
	["@keyword"] = s.keyword,
	["@keyword.conditional"] = { link = "@keyword" },
	["@keyword.function"] = { link = "@keyword" },
	["@keyword.operator"] = { link = "@keyword" },
	["@keyword.repeat"] = { link = "@keyword" },
	["@keyword.return"] = { link = "@keyword" },
	["@punctuation.bracket"] = s.punctuation,
	["@constructor"] = { link = "@punctuation.bracket" },
	["@string"] = s.string,
	["@constant"] = s.constant,
	["@boolean"] = { link = "@constant" },
	["@type"] = s.extend(s.type, { bold = false }),
}
