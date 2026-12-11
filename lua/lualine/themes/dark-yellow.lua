local dark_yellow = require("dark-yellow")
local colors = dark_yellow.colors()
local opts = dark_yellow.active_opts()

local bar_bg = opts.transparent and "NONE" or colors.bg_dark

return {
  normal = {
    a = { bg = colors.yellow, fg = colors.contrast_fg, gui = "bold" },
    b = { bg = colors.bg_cursorline, fg = colors.fg },
    c = { bg = bar_bg, fg = colors.fg_dark },
  },
  insert = {
    a = { bg = colors.green, fg = colors.contrast_fg, gui = "bold" },
    b = { bg = colors.bg_cursorline, fg = colors.fg },
    c = { bg = bar_bg, fg = colors.fg_dark },
  },
  visual = {
    a = { bg = colors.purple, fg = colors.contrast_fg, gui = "bold" },
    b = { bg = colors.bg_cursorline, fg = colors.fg },
    c = { bg = bar_bg, fg = colors.fg_dark },
  },
  replace = {
    a = { bg = colors.red, fg = colors.contrast_fg, gui = "bold" },
    b = { bg = colors.bg_cursorline, fg = colors.fg },
    c = { bg = bar_bg, fg = colors.fg_dark },
  },
  command = {
    a = { bg = colors.orange, fg = colors.contrast_fg, gui = "bold" },
    b = { bg = colors.bg_cursorline, fg = colors.fg },
    c = { bg = bar_bg, fg = colors.fg_dark },
  },
  terminal = {
    a = { bg = colors.cyan, fg = colors.contrast_fg, gui = "bold" },
    b = { bg = colors.bg_cursorline, fg = colors.fg },
    c = { bg = bar_bg, fg = colors.fg_dark },
  },
  inactive = {
    a = { bg = bar_bg, fg = colors.muted },
    b = { bg = bar_bg, fg = colors.muted },
    c = { bg = bar_bg, fg = colors.subtle },
  },
}
