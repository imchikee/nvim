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

## Plugins

The configuration currently uses no external plugins. Add plugins with
`vim.pack.add()` in `init.lua` and commit the generated `nvim-pack-lock.json`
alongside it. Use `:packupdate` to review updates, then `:write` to apply
or `:quit` to discard them. See `:help vim.pack`.
