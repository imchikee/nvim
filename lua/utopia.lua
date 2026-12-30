local cache = vim.env.XDG_CACHE_HOME
if not cache or cache == "" then cache = vim.fn.expand("~/.cache") end
local path = vim.fs.joinpath(cache, "utopia/palette.json")

-- Poll the path so an atomic replacement or a missing file can recover.
local watcher = vim.uv.new_fs_poll()
watcher:start(path, 1000, vim.schedule_wrap(function()
  if vim.g.colors_name == "utopia" then
    vim.cmd.colorscheme("utopia")
  end
end))

-- Static dark palette, also used when the desktop palette is unreadable.
local fallback = {
  bg = 0x171922, fg = 0xe7e9f2, muted = 0x989eb4,
  primary = 0x91b4ff, on_primary = 0x14213a, tertiary = 0xd9a4ff,
}

local function luminance(rgb)
  local function linear(shift)
    local c = bit.band(bit.rshift(rgb, shift), 255) / 255
    if c <= 0.04045 then return c / 12.92 end
    return ((c + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * linear(16) + 0.7152 * linear(8) + 0.0722 * linear(0)
end

local function readable(fg, bg)
  return luminance(fg) + 0.05 >= 4.5 * (luminance(bg) + 0.05)
end

return function()
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok then return fallback end

  local decoded, palette = pcall(vim.json.decode, table.concat(lines, "\n"))
  if not decoded or type(palette) ~= "table" or palette.schema_version ~= 1
      or type(palette.colors) ~= "table" then
    return fallback
  end

  local p = {}
  for role in pairs(fallback) do
    local hex = palette.colors[role]
    if type(hex) ~= "string" or not hex:match("^#%x%x%x%x%x%x$") then
      return fallback
    end
    p[role] = tonumber(hex:sub(2), 16)
  end

  -- This theme uses light syntax colors on dark surfaces.
  if luminance(p.bg) > 0.04 or not readable(p.primary, p.on_primary) then
    return fallback
  end
  for _, color in ipairs({ p.fg, p.muted, p.primary, p.tertiary }) do
    if not readable(color, p.bg) then return fallback end
  end
  return p
end
