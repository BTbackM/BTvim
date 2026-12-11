local s = require("bt.colorscheme.gruvbox.styles")

return {
	-- Tree-sitter
	["@type.css"] = s.keyword,
	["@property.css"] = s.property,
	["@tag.css"] = s.tag,
	["@keyword.directive.css"] = s.directive,
	["@number.css"] = s.constant,
	["@number.float.css"] = { link = "@number.css" },

	-- Vim syntax
	cssClassName = s.accent,
	cssIdentifier = s.keyword,
	cssColorProp = s.property,
	cssFontProp = { link = "cssColorProp" },
	cssBorderProp = { link = "cssColorProp" },
	cssBoxProp = { link = "cssColorProp" },
	cssBackgroundProp = { link = "cssColorProp" },
	cssTransitionProp = { link = "cssColorProp" },
	cssTextProp = { link = "cssColorProp" },
	cssValueNumber = s.constant,
	cssFontAttr = s.constant,
	cssValueLength = s.constant,
	cssTagName = s.tag,
	cssUnitDecorators = s.punctuation,
	cssCustomProp = s.property,
	cssMediaAttr = s.constant,
	cssMediaProp = s.operator,
	cssPseudoClassId = s.keyword,
	cssBraces = s.punctuation,
	cssAtRule = s.directive,
	cssFunctionName = s.func,
	cssUIProp = s.property,
	cssPageProp = s.extend(s.property, { italic = true }),
}
