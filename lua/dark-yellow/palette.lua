local M = {}

-- All dark background surfaces stay neutral or subtly warm/cool so yellow
-- remains the clear visual anchor across every variant.
M.backgrounds = {
  hard = {
    bg = "#0A0A0A",
    bg_dark = "#141414",
    bg_cursorline = "#1C1C1C",
    bg_float = "#202020",
    bg_menu = "#202020",
    bg_visual = "#323232",
    border = "#4A4A4A",
    guide = "#333333",
    scope = "#555555",
    diff_add_bg = "#1E2C1E",
    diff_change_bg = "#2C2718",
    diff_delete_bg = "#2C191C",
    diff_text_bg = "#453B20",
  },
  obsidian = {
    bg = "#121214",
    bg_dark = "#1A1A1D",
    bg_cursorline = "#212125",
    bg_float = "#25252A",
    bg_menu = "#25252A",
    bg_visual = "#35353C",
    border = "#4D4D56",
    guide = "#37373E",
    scope = "#585862",
    diff_add_bg = "#233125",
    diff_change_bg = "#312C1F",
    diff_delete_bg = "#311E23",
    diff_text_bg = "#493F26",
  },
  medium = {
    bg = "#181818",
    bg_dark = "#222222",
    bg_cursorline = "#262626",
    bg_float = "#2A2A2A",
    bg_menu = "#2A2A2A",
    bg_visual = "#3A3A3A",
    border = "#505050",
    guide = "#3B3B3B",
    scope = "#5C5C5C",
    diff_add_bg = "#283528",
    diff_change_bg = "#353122",
    diff_delete_bg = "#352226",
    diff_text_bg = "#4D4328",
  },
  slate = {
    bg = "#16191E",
    bg_dark = "#1E2229",
    bg_cursorline = "#232830",
    bg_float = "#272C35",
    bg_menu = "#272C35",
    bg_visual = "#353C48",
    border = "#4B5463",
    guide = "#38404D",
    scope = "#596374",
    diff_add_bg = "#26362C",
    diff_change_bg = "#343126",
    diff_delete_bg = "#34232A",
    diff_text_bg = "#4C432B",
  },
  espresso = {
    bg = "#1E1A16",
    bg_dark = "#26211C",
    bg_cursorline = "#2C2620",
    bg_float = "#302A23",
    bg_menu = "#302A23",
    bg_visual = "#403830",
    border = "#574D43",
    guide = "#423A32",
    scope = "#63584D",
    diff_add_bg = "#2C3726",
    diff_change_bg = "#3A3220",
    diff_delete_bg = "#3A2424",
    diff_text_bg = "#504427",
  },
  soft = {
    bg = "#262626",
    bg_dark = "#303030",
    bg_cursorline = "#353535",
    bg_float = "#383838",
    bg_menu = "#383838",
    bg_visual = "#4A4A4A",
    border = "#555555",
    guide = "#474747",
    scope = "#646464",
    diff_add_bg = "#313F31",
    diff_change_bg = "#3F3A2B",
    diff_delete_bg = "#3F2C2F",
    diff_text_bg = "#554B30",
  },
  warm = {
    bg = "#2A2520",
    bg_dark = "#342E28",
    bg_cursorline = "#39322B",
    bg_float = "#3D362F",
    bg_menu = "#3D362F",
    bg_visual = "#4E453C",
    border = "#5E544A",
    guide = "#4B433B",
    scope = "#6A5F54",
    diff_add_bg = "#343E2D",
    diff_change_bg = "#423A27",
    diff_delete_bg = "#422C2B",
    diff_text_bg = "#574A2D",
  },
}

-- Foreground and syntax intensities:
-- "standard" uses balanced soft tones; "high" increases contrast and vibrancy.
M.intensities = {
  standard = {
    fg = "#dcdcdc",
    fg_dark = "#b0b0b0",
    muted = "#9a9a9a",
    subtle = "#7a7a7a",
    contrast_fg = "#121212",

    yellow = "#FFF785",
    blue = "#5EAFFF",
    cyan = "#73C7D4",
    green = "#9AB77D",
    orange = "#E8A06A",
    purple = "#C6A0D8",
    red = "#FF6188",

    aqua = "#78DCE8",
    cyan_soft = "#8FBBC2",
    red_soft = "#D98B98",

    git_add = "#8EAD72",
    git_change = "#EED075",
    git_delete = "#E05F78",

    cursor = "#C8D8E8",
  },
  high = {
    fg = "#e8e8e8",
    fg_dark = "#c0c0c0",
    muted = "#a0a0a0",
    subtle = "#808080",
    contrast_fg = "#090909",

    yellow = "#FFEB80",
    blue = "#4EA1FF",
    cyan = "#55D6E6",
    green = "#A8C97F",
    orange = "#FF9E64",
    purple = "#C792EA",
    red = "#FF5F7A",

    aqua = "#5FE7E7",
    cyan_soft = "#8BD5CA",
    red_soft = "#E06C75",

    git_add = "#9EC07C",
    git_change = "#FFEB80",
    git_delete = "#FF5F7A",

    cursor = "#DDEBFF",
  },
}

---Build the complete resolved palette for the given configuration.
---@param opts DarkYellowConfig
---@return table
function M.build(opts)
  local bg_palette = M.backgrounds[opts.background] or M.backgrounds.medium
  local fg_palette = M.intensities[opts.intensity] or M.intensities.standard

  local colors = vim.tbl_extend("force", {}, bg_palette, fg_palette)
  colors.none = "NONE"

  if type(opts.on_colors) == "function" then
    opts.on_colors(colors)
  end

  colors.surface_bg = opts.transparent and colors.none or colors.bg
  colors.float_bg = opts.floats == "elevated" and colors.bg_float or colors.surface_bg
  colors.menu_bg = opts.floats == "elevated" and colors.bg_menu or colors.surface_bg

  return colors
end

return M
