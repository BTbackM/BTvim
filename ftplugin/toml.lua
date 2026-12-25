if not vim.g.rust or not vim.fs.root(0, "Cargo.toml") then
	return
end

local crates = require("crates")

-- Buffer-local, otherwise these replace global keymaps such as <leader>rr (restart)
local function kmap(keys, func, desc)
	vim.keymap.set("n", keys, func, { buffer = 0, desc = desc })
end

kmap("<leader>rd", crates.open_documentation, "Open documentation")
kmap("<leader>ro", crates.open_crates_io, "Open crates.io")
kmap("<leader>rr", crates.reload, "Reload crates")
kmap("<leader>rs", crates.show_popup, "Show popup")
kmap("<leader>rt", crates.toggle, "Toggle UI")
kmap("<leader>ru", crates.upgrade_crate, "Upgrade crate")
kmap("<leader>rU", crates.upgrade_all_crates, "Upgrade all crates")
