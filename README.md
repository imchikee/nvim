# nvim

Personal Neovim configuration.

To run alongside AstroNvim, link this checkout once from the repository root.

```sh
ln -s "$PWD" ~/.config/nvim-dev
```

Start with `NVIM_APPNAME=nvim-dev nvim`. Plain `nvim` keeps using the default
configuration.

## Normal mode

Press Space followed by a key below. Use Ctrl+h/j/k/l to move between windows.

| Key | Action |
| --- | --- |
| n | Open a new empty buffer |
| w | Save the current file |
| c | Delete the current buffer, closing any splits that show it |
| q | Quit the current window |
| Q | Quit all windows |
| ? | List Space mappings |

## Editing code

Tested on Neovim 0.13. Tree-sitter highlighting uses parsers and highlight
queries on the runtime path. Filetypes without a parser keep their usual
syntax highlighting.

Neovim starts `clangd` for C/C++ and `lua-language-server` for Lua when the
corresponding executable is on `PATH`. Use `:checkhealth vim.lsp` to inspect
clients. The standalone configuration does not load AstroNvim's Mason tools.

Word suggestions appear as you type. Attached servers also provide completion
on trigger characters such as `.`. Use Ctrl+x Ctrl+o for manual omni completion,
Ctrl+n/Ctrl+p to navigate, Ctrl+y to accept and Ctrl+e to cancel.

## Plugins

The configuration currently uses no external plugins. Add plugins with
`vim.pack.add()` in `init.lua` and commit the generated `nvim-pack-lock.json`
alongside it. Use `:packupdate` to review updates, then `:write` to apply
or `:quit` to discard them. See `:help vim.pack`.

## Wallpaper colors

The `utopia` colorscheme reads [Utopia's shared palette](https://github.com/imchikee/utopia/blob/main/schemas/palette.schema.json)
at `$XDG_CACHE_HOME/utopia/palette.json` (default `~/.cache/utopia/palette.json`).
It uses six `#RRGGBB` roles from version 1 of the JSON format in `colors`:
`bg`, `fg`, `muted`, `primary`, `on_primary`, and `tertiary`. Extra fields
are ignored. No terminal-specific configuration is required.

Neovim checks the file once per second. The editor surfaces and accents
follow the wallpaper. The primary accent sets the hue for the whole syntax
palette. Functions, variables, strings, and other groups rotate together
around the color wheel as that hue changes. Each group keeps its own OKLCH
lightness and chroma so a new hue does not make it unusually vivid.
A nearly neutral primary uses
the tertiary hue, then gold if both accents are neutral. The active status
line uses the keyword color on a dark background. Diagnostic and diff
foregrounds stay fixed. The same theme works with Vim
syntax, Tree-sitter captures, and Neovim's linked LSP semantic tokens.

Missing, malformed, unsupported, light, or low-contrast palettes select Utopia's built-in
dark palette. The theme resumes automatically when a usable palette returns.
Palette loading lives in `lua/utopia.lua`; highlight groups live in
`colors/utopia.lua`.

Use `:colorscheme default` to stop following the wallpaper for this session
and `:colorscheme utopia` to resume.
