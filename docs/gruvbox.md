# Customizing Gruvbox

The theme lives in `lua/bt/colorscheme/gruvbox/`. Paths below are relative to
that directory. To add a language or plugin, create **one Lua file**. Save it
and run `:GruvboxReload` in Neovim.

## Choose where to edit

| Change | File |
| --- | --- |
| Adjust a color everywhere it is used | `colors.lua` |
| Change a shared role such as functions or keys | `styles.lua` |
| Customize an editor group such as `CursorLineNr` | `hl/editor.lua` |
| Change global Vim syntax, Tree-sitter or semantic tokens | `hl/syntax.lua`, `hl/treesitter.lua`, `hl/lsp.lua` |
| Customize one language, across all highlighting engines | `hl/languages/<language>.lua` |
| Customize one plugin | `hl/plugins/<plugin>.lua` |
| Give a personal exception final priority | `hl/overrides.lua` |
| Change Gruvbox options (light background, soft contrast, opaque) | `init.lua` |

## Add a language or plugin

1. Put the cursor on a token and run `:Inspect`. Copy the exact group names,
   including `@` and the filetype suffix. For plugin UI, check its documentation
   or `:highlight` for the group name.
2. Edit the existing module or create a direct child of `hl/languages/` or
   `hl/plugins/`. Use letters, digits, `_` or `-` in the filename and end it
   with `.lua`. No registration or plugin-spec changes are needed.
3. Return a table of Neovim highlight definitions. For example, `hl/languages/yaml.lua`
   covers both Tree-sitter and Vim syntax:

```lua
local s = require("bt.colorscheme.gruvbox.styles")

return {
	["@property.yaml"] = s.key,
	yamlBlockMappingKey = s.key,
}
```

All modules load globally. A file named `yaml.lua` does **not** scope a group
to YAML. Put generic groups like `String` or `@keyword` in the global layers.
Keep modules free of plugin imports so highlights work even with lazy plugins.

## Pick a style

- Reuse a role by meaning, not just color. `s.func` and `s.key` can evolve
  independently even when they look identical.
- For a variation, use `s.extend(s.func, { italic = true })`. This creates a
  copy. Never mutate `s.func` or another shared table.
- To follow a live Neovim group, use `{ link = "@function" }` on its own.
  A link follows later overrides of the target. A style copies its appearance
  when the theme is applied.
- For a one-off color, use `local colors = require("bt.colorscheme.gruvbox.colors")`
  and a definition such as `{ fg = colors.custom.dark_blue, bold = true }`.
  Define new colors with `oklch(lightness, chroma, hue)` in `colors.lua`.
  The shared converter in `../oklch.lua` produces hex values for Neovim and
  supports the editor's OKLCH previews. The dev-icons plugin also uses this palette.

## Loading and precedence

`lua/bt/plugins/colorscheme.lua` calls the theme's `setup()`. The repository's
root `init.lua` selects Gruvbox after lazy setup. The `BtGruvbox` `ColorScheme`
autocmd calls `loader.load()` and applies the result with `nvim_set_hl`.
Keep this single application path: Gruvbox's own `overrides` merge defaults,
which can retain an unwanted background or underline.

`loader.lua` processes these layers in order:

1. `editor.lua`
2. `syntax.lua`
3. `treesitter.lua`
4. `lsp.lua`
5. `plugins/*.lua` (sorted)
6. `languages/*.lua` (sorted)
7. `overrides.lua`

Each later layer replaces the **whole** earlier definition. `{}` clears a
group. Two files in the same layer defining the same group cause an error
naming both modules. Move shared definitions to a global layer or put a
deliberate final exception in `hl/overrides.lua`.

## Verify changes

Run `:GruvboxReload` after saving. It invalidates the theme's cached child
modules, discovers files again and reapplies Gruvbox. `:colorscheme gruvbox`
alone reuses cached Lua definitions. Restart Neovim for changes to setup,
the shared OKLCH converter or plugins that read the palette at startup.

Check the affected group with `:verbose highlight yamlBlockMappingKey` or
`:Inspect`. From the repository, check startup and both reload paths:

```sh
nvim --headless -i NONE -c 'colorscheme gruvbox' -c 'GruvboxReload' -c 'qa!'
```

For a refactor, compare `vim.api.nvim_get_hl(0, { name = group })` before and
after at startup and on reload. Use `link = false` to inspect the resolved
appearance as well as the link itself.
