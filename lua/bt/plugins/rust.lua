if not vim.g.rust then
	return {}
end

local opts = {
	completion = { crates = { enabled = true } },
	lsp = {
		enabled = true,
		actions = true,
		completion = true,
		hover = true,
	},
}

return {
	{
		-- Starts rust-analyzer itself, do not enable rust_analyzer in bt.core.lsp
		"mrcjkb/rustaceanvim",
		version = "^9",
		lazy = false,
	},
	{
		"saecki/crates.nvim",
		tag = "stable",
		event = { "BufRead Cargo.toml" },
		opts = opts,
	},
}
