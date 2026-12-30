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

-- Raise surfaces above the editor without overpowering the text.
local line = mix(p.bg, p.fg, 0.06)
local panel = mix(p.bg, p.fg, 0.10)
local edge = mix(p.bg, p.muted, 0.48)
local selected = { fg = p.on_primary, bg = p.primary, bold = true }

hi("Normal", { fg = p.fg, bg = p.bg })
hi("NormalFloat", { fg = p.fg, bg = panel })
hi("FloatBorder", { fg = p.primary, bg = panel })
hi("FloatTitle", { fg = p.primary, bg = panel, bold = true })
hi("WinSeparator", { fg = edge })
hi("LineNr", { fg = p.muted })
hi("CursorLineNr", { fg = p.primary, bold = true })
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
hi("MatchParen", { fg = p.primary, bold = true, underline = true })
hi("StatusLine", selected)
hi("StatusLineNC", { fg = p.fg, bg = panel })
hi("TabLine", { link = "StatusLineNC" })
hi("TabLineSel", { link = "StatusLine" })
hi("TabLineFill", { bg = line })
hi("Pmenu", { fg = p.fg, bg = panel })
hi("PmenuSel", selected)
hi("PmenuSbar", { bg = line })
hi("PmenuThumb", { bg = p.muted })
hi("WildMenu", selected)
hi("Title", { fg = p.primary, bold = true })
hi("Directory", { fg = p.tertiary })
hi("ModeMsg", { fg = p.primary, bold = true })

-- Tint stable syntax families so similar wallpaper accents stay distinct.
hi("Comment", { fg = p.muted, italic = true })
hi("Identifier", { fg = p.fg })
hi("Function", { fg = mix(0x87bcff, p.primary, 0.24) })
hi("Statement", { fg = mix(0xd6a4ff, p.tertiary, 0.22), bold = true })
hi("Keyword", { link = "Statement" })
hi("Operator", { fg = 0x99d7e8 })
hi("String", { fg = mix(0xa3dea5, p.primary, 0.18) })
hi("Character", { link = "String" })
hi("Constant", { fg = 0xffb583 })
hi("Number", { link = "Constant" })
hi("Boolean", { link = "Constant" })
hi("Type", { fg = 0x80dacf })
hi("PreProc", { fg = 0xf2a7bf })
hi("Special", { fg = 0xf2ce85 })
hi("Delimiter", { fg = mix(p.fg, p.muted, 0.4) })
hi("Todo", { fg = p.bg, bg = 0xedc45f, bold = true })
hi("@variable", { link = "Identifier" })
hi("@variable.parameter", { fg = 0xf2c49e })
hi("@variable.member", { fg = 0xa6cbec })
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
