vim.opt.background = "dark"
vim.cmd("highlight clear")
vim.g.colors_name = "utopia"

local read_palette = require("utopia")
local p = read_palette()

local function mix(base, tint, amount)
  local function channel(shift)
    local a = bit.band(bit.rshift(base, shift), 255)
    local b = bit.band(bit.rshift(tint, shift), 255)
    return math.floor(a + (b - a) * amount + 0.5)
  end
  return channel(16) * 65536 + channel(8) * 256 + channel(0)
end

local function hi(group, attrs)
  vim.api.nvim_set_hl(0, group, attrs)
end

-- Convert the sRGB accent to Oklab. Near-neutral colors have no stable hue.
local function hue(rgb)
  local function linear(shift)
    local c = bit.band(bit.rshift(rgb, shift), 255) / 255
    if c <= 0.04045 then return c / 12.92 end
    return ((c + 0.055) / 1.055) ^ 2.4
  end
  local r, g, b = linear(16), linear(8), linear(0)
  local l = (0.41222147 * r + 0.53633254 * g + 0.05144599 * b) ^ (1 / 3)
  local m = (0.21190350 * r + 0.68069955 * g + 0.10739696 * b) ^ (1 / 3)
  local s = (0.08830246 * r + 0.28171884 * g + 0.62997870 * b) ^ (1 / 3)
  local a = 1.97799850 * l - 2.42859221 * m + 0.45059371 * s
  local blue_yellow = 0.02590404 * l + 0.78277177 * m - 0.80867577 * s
  if math.sqrt(a * a + blue_yellow ^ 2) < 0.025 then return nil end
  return math.deg(math.atan2(blue_yellow, a))
end

local base = hue(p.primary) or hue(p.tertiary) or 85

-- OKLCH keeps lightness and chroma independent of the wallpaper's hue.
local function syntax(offset, lightness, chroma)
  local angle = math.rad(base + offset)
  local a, b = chroma * math.cos(angle), chroma * math.sin(angle)
  local l = (lightness + 0.39633778 * a + 0.21580376 * b) ^ 3
  local m = (lightness - 0.10556135 * a - 0.06385417 * b) ^ 3
  local s = (lightness - 0.08948418 * a - 1.29148555 * b) ^ 3
  local function channel(c)
    c = math.max(0, math.min(1, c))
    local srgb = c <= 0.0031308 and 12.92 * c or 1.055 * c ^ (1 / 2.4) - 0.055
    return math.floor(srgb * 255 + 0.5)
  end
  local r = channel(4.07674166 * l - 3.30771159 * m + 0.23096993 * s)
  local g = channel(-1.26843800 * l + 2.60975740 * m - 0.34131940 * s)
  local blue = channel(-0.00419609 * l - 0.70341861 * m + 1.70761470 * s)
  return r * 65536 + g * 256 + blue
end

local primary = syntax(0, 0.84, 0.098)

-- Raise surfaces above the editor without overpowering the text.
local line = mix(p.bg, p.fg, 0.06)
local panel = mix(p.bg, p.fg, 0.10)
local edge = mix(p.bg, p.muted, 0.48)
local text = syntax(105, 0.815, 0.092)
local selected = { fg = p.on_primary, bg = p.primary, bold = true }

hi("Normal", { fg = text, bg = p.bg })
hi("NormalFloat", { fg = text, bg = panel })
hi("FloatBorder", { fg = primary, bg = panel })
hi("FloatTitle", { fg = primary, bg = panel, bold = true })
hi("WinSeparator", { fg = edge })
hi("LineNr", { fg = mix(p.muted, primary, 0.32) })
hi("CursorLineNr", { fg = primary, bold = true })
hi("CursorLine", { bg = line })
hi("CursorColumn", { bg = line })
hi("ColorColumn", { bg = panel })
hi("SignColumn", { fg = p.muted })
hi("Folded", { fg = p.tertiary, bg = line })
hi("FoldColumn", { fg = p.muted })
hi("NonText", { fg = edge })
hi("Whitespace", { fg = edge })
hi("EndOfBuffer", { fg = p.bg })
hi("Visual", { fg = p.bg, bg = p.tertiary })
hi("Search", { fg = p.bg, bg = 0xedc45f })
hi("CurSearch", selected)
hi("IncSearch", selected)
hi("MatchParen", { fg = primary, bold = true, underline = true })
hi("StatusLine", { fg = primary, bg = panel, bold = true })
hi("StatusLineNC", { fg = p.muted, bg = line })
-- Keep the filename on a dark strip and tint the mode and position at both ends.
local function status_mode(name, accent)
  hi("MiniStatuslineMode" .. name, { fg = accent, bg = mix(p.bg, accent, 0.19), bold = true })
end
status_mode("Normal", primary)
status_mode("Insert", text)
status_mode("Visual", syntax(210, 0.82, 0.090))
status_mode("Replace", 0xff8998)
status_mode("Command", syntax(-35, 0.80, 0.095))
status_mode("Other", primary)
hi("MiniStatuslineDevinfo", { fg = primary, bg = panel })
hi("MiniStatuslineFileinfo", { fg = syntax(175, 0.80, 0.098), bg = panel })
hi("MiniStatuslineFilename", { fg = text, bg = line })
hi("MiniClueDescGroup", { fg = primary, bold = true })
hi("MiniClueNextKey", { fg = syntax(145, 0.81, 0.095), bold = true })
hi("MiniClueSeparator", { fg = edge })
hi("SnacksDashboardHeader", { fg = primary, bold = true })
hi("SnacksDashboardKey", { fg = primary, bold = true })
hi("SnacksDashboardFooter", { fg = p.muted })
hi("TabLine", { link = "StatusLineNC" })
hi("TabLineSel", { link = "StatusLine" })
hi("TabLineFill", { bg = line })
hi("SnacksPickerGitStatusUntracked", { link = "Added" })
hi("SnacksPickerListCursorLine", { bg = mix(panel, primary, 0.20), bold = true })
hi("SnacksPickerPreviewCursorLine", { bg = mix(panel, primary, 0.12) })
hi("Pmenu", { fg = text, bg = panel })
hi("PmenuSel", selected)
hi("PmenuSbar", { bg = line })
hi("PmenuThumb", { bg = p.muted })
hi("WildMenu", selected)
hi("Title", { fg = primary, bold = true })
hi("Directory", { fg = p.tertiary })
hi("ModeMsg", { fg = primary, bold = true })

-- Offsets are relative to the wallpaper, not absolute colors.
hi("Comment", { fg = p.muted, italic = true })
hi("Identifier", { fg = text })
hi("Function", { fg = syntax(145, 0.81, 0.095) })
hi("Statement", { fg = primary, bold = true })
hi("Keyword", { link = "Statement" })
hi("Operator", { fg = syntax(-75, 0.76, 0.075) })
hi("String", { fg = syntax(55, 0.77, 0.078) })
hi("Character", { link = "String" })
hi("Constant", { fg = syntax(-35, 0.80, 0.095) })
hi("Number", { link = "Constant" })
hi("Boolean", { link = "Constant" })
hi("Type", { fg = syntax(175, 0.80, 0.098) })
hi("PreProc", { fg = syntax(-105, 0.79, 0.088) })
hi("Special", { fg = syntax(-50, 0.79, 0.085) })
hi("Delimiter", { fg = syntax(105, 0.70, 0.048) })
hi("Todo", { fg = p.bg, bg = 0xedc45f, bold = true })
hi("@variable", { link = "Identifier" })
hi("@variable.parameter", { fg = syntax(80, 0.78, 0.085) })
hi("@variable.member", { fg = syntax(210, 0.78, 0.090) })
hi("@property", { link = "@variable.member" })
hi("@punctuation.bracket", { link = "Delimiter" })
hi("@punctuation.delimiter", { link = "Delimiter" })
hi("@markup.heading", { link = "Title" })

-- Severity and diff colors keep the same meaning across wallpapers.
local severity = {
  Error = 0xff8998, Warn = 0xedc45f, Info = 0x91b4ff,
  Hint = 0x80dacf, Ok = 0x79d69d,
}
for name, color in pairs(severity) do
  hi("Diagnostic" .. name, { fg = color })
  hi("DiagnosticUnderline" .. name, { sp = color, undercurl = true })
  hi("DiagnosticVirtualText" .. name, { fg = color, bg = mix(p.bg, color, 0.09) })
end
hi("ErrorMsg", { link = "DiagnosticError" })
hi("WarningMsg", { link = "DiagnosticWarn" })
hi("Error", { fg = severity.Error, bold = true })
hi("Added", { fg = severity.Ok })
hi("Changed", { fg = severity.Info })
hi("Removed", { fg = severity.Error })
hi("DiffAdd", { bg = mix(p.bg, severity.Ok, 0.16) })
hi("DiffChange", { bg = mix(p.bg, severity.Info, 0.13) })
hi("DiffText", { bg = mix(p.bg, severity.Info, 0.28) })
hi("DiffDelete", { fg = severity.Error, bg = mix(p.bg, severity.Error, 0.13) })
