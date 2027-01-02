# nvim

Personal Neovim configuration.

To run alongside AstroNvim, link this checkout once from the repository root.

```sh
ln -s "$PWD" ~/.config/nvim-dev
```

Start with `NVIM_APPNAME=nvim-dev nvim`. Plain `nvim` keeps using the default
configuration.

## Start screen

With no arguments, the Utopia start screen offers file search (f), live
grep (w), recent files (o), the explorer (e), a new file (n), and quit (q).
Pass a directory to open its tree or a file to edit it directly.

The top bar lists open buffers. A + marks unsaved changes. The status line
shows the mode, file, and position, with Git, diagnostics, and LSP information
when available and space permits.

## Normal mode

Press Space and pause for the shortcut menu. Press f for search, b for buffers,
g for Git, or l for language tools. Backspace goes back one level and Esc cancels. Known sequences
can be typed directly.
Use Ctrl+h/j/k/l to move between windows.

| Key | Action |
| --- | --- |
| n | Open a new empty buffer |
| w | Save the current file |
| c | Delete the current buffer, closing any splits that show it |
| q | Quit the current window |
| Q | Quit all windows |
| ? | Search and run normal-mode mappings |
| e | Toggle the file tree |
| f f or Space | Find a file recursively by name |
| f w or / | Search for literal text with ripgrep (`rg`) |
| f b | Switch between open buffers |
| f r | Choose a recent file |
| b n / b p | Next / previous buffer |
| b b | Return to the last edited buffer |
| g s | Show Git status and preview changes by file |
| g d | View Git changes by hunk |

Start Neovim in the project directory to search the whole project. Use
`:pwd` to check the search directory. In the tree, press Enter to expand
a directory or open a file, h to collapse, H to toggle hidden files, and
? to see all actions. Use a to create, r to rename, and d to delete.
Git markers show modified and untracked paths.

Type to fuzzy-filter files, buffers, recent files, or keymaps. The preview
follows the selection below the results, or beside them at 120 columns
and wider. Use ↑/↓ to move, Tab to hide or show the preview, Ctrl+b/Ctrl+f
to scroll it, Enter to choose, and Esc to cancel.

Live text search requires ripgrep (`rg`). The query is literal by default.
An uppercase letter makes it case-sensitive.

## Editing code

Tested on Neovim 0.13. Tree-sitter highlighting uses parsers and highlight
queries on the runtime path. Filetypes without a parser keep their usual
syntax highlighting. For C++ punctuation highlighting, install a compatible
`parser/cpp.so` and `queries/cpp/highlights.scm` under the `nvim-dev` site
directory (normally `~/.local/share/nvim-dev/site` on Linux). The parser
and queries are local dependencies and are not in the plugin lockfile.

Neovim starts `clangd` for C/C++ and `lua-language-server` for Lua when the
corresponding executable is on `PATH`. Use `:checkhealth vim.lsp` to inspect
clients. The standalone configuration does not load AstroNvim's Mason tools.

Press Space then lowercase l to see the language menu. Commands depend on
the attached server's capabilities. Ctrl+o returns after a jump.

| Key after Space l | Action |
| --- | --- |
| d | Go to definition |
| r | Find references with preview |
| s | Browse symbols in this file |
| h | Show documentation |
| n | Rename the symbol under the cursor |
| a | Show code actions |
| x | Browse diagnostics for this file |
| f | Format the current buffer |
| t | Toggle format on save for this buffer (off by default) |

Diagnostics appear inline on other lines and expand as virtual lines below
the current line. Use `[d` and `]d` to visit the previous and next diagnostic,
or Ctrl+w d to open them in a float.

Word suggestions appear as you type. Attached servers also provide completion
on trigger characters such as `.`. Use Ctrl+x Ctrl+o for manual omni completion,
Ctrl+n/Ctrl+p to navigate, Ctrl+y to accept and Ctrl+e to cancel. Completion
uses fuzzy matching and shows documentation when available. Ctrl+s requests
signature help in Insert mode.

When this checkout is the active configuration, LuaLS uses Neovim's runtime
definitions and LuaJIT unless the project has its own .luarc.json or
.luarc.jsonc. Other Lua projects keep their own settings.

## Plugins

Neovim's `vim.pack` manages two packages. Mini provides shortcut hints,
icons, Git information, the buffer bar, and the status line. Snacks provides
the dashboard, explorer, and pickers. See `lua/interface.lua` for setup and
`lua/navigation.lua` for mappings. Use a Nerd Font for the icons.

Keep `nvim-pack-lock.json` in Git. Use `:packupdate` to review updates,
then `:write` to apply or `:quit` to discard them. See `:help vim.pack`.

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
the tertiary hue, then gold if both accents are neutral. The status line
keeps the filename on a dark strip while tinting the mode and position ends
by mode. Diagnostic and diff
foregrounds stay fixed. The same theme works with Vim
syntax, Tree-sitter captures, and Neovim's linked LSP semantic tokens.

Missing, malformed, unsupported, light, or low-contrast palettes select Utopia's built-in
dark palette. The theme resumes automatically when a usable palette returns.
Palette loading lives in `lua/utopia.lua`; highlight groups live in
`colors/utopia.lua`.

Use `:colorscheme default` to stop following the wallpaper for this session
and `:colorscheme utopia` to resume.
