-- Run: nvim --headless -u NONE -i NONE -l tests/run.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.rtp:prepend(root)

local checks = 0
local function check(condition, label)
  assert(condition, label)
  checks = checks + 1
end

local function hex(num)
  if not num then
    return nil
  end
  return string.format("#%06x", num):lower()
end

local dark_yellow = require("dark-yellow")
local palette = require("dark-yellow.palette")

-- 1. Default :colorscheme dark-yellow
vim.cmd.colorscheme("dark-yellow")
check(vim.g.colors_name == "dark-yellow", "default colors_name is dark-yellow")
local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
local kw = vim.api.nvim_get_hl(0, { name = "Keyword", link = false })
local nfloat = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
check(hex(normal.bg) == "#181818", "default background is medium (#181818)")
check(hex(normal.fg) == "#dcdcdc", "default intensity is standard fg (#dcdcdc)")
check(hex(kw.fg) == "#fff785", "default intensity is standard yellow (#fff785)")
check(hex(nfloat.bg) == hex(normal.bg), "default float mode is integrated with Normal.bg")

-- 2. Built-in variants dark-yellow-hard and dark-yellow-soft + bold yellow Syntax guard
for _, spec in ipairs({
  { name = "dark-yellow-hard", bg = "#0a0a0a", fg = "#e8e8e8", yellow = "#ffeb80" },
  { name = "dark-yellow-soft", bg = "#262626", fg = "#dcdcdc", yellow = "#fff785" },
}) do
  vim.cmd.colorscheme(spec.name)
  check(vim.g.colors_name == spec.name, spec.name .. ": colors_name matches")
  local n = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  local k = vim.api.nvim_get_hl(0, { name = "Keyword", link = false })
  local g = vim.api.nvim_get_hl(0, { name = "GitSignsChange", link = false })
  local scope = vim.api.nvim_get_hl(0, { name = "SnacksIndentScope", link = false })
  check(hex(n.bg) == spec.bg, spec.name .. ": bg matches")
  check(hex(n.fg) == spec.fg, spec.name .. ": fg matches")
  check(hex(k.fg) == spec.yellow, spec.name .. ": yellow matches")
  check(scope.fg == k.fg, spec.name .. ": SnacksIndentScope uses theme yellow")

  local function is_yellow(hl)
    return hl.fg and (hl.fg == k.fg or hl.fg == g.fg)
  end

  local count = 0
  for group, hl in pairs(vim.api.nvim_get_hl(0, {})) do
    if is_yellow(hl) then
      check(hl.bold, spec.name .. ": yellow text must be bold: " .. group)
      count = count + 1
      hl.bold = nil
      hl.cterm = nil
      vim.api.nvim_set_hl(0, group, hl)
    end
  end
  check(count > 20, spec.name .. ": yellow groups covered")

  local before = vim.api.nvim_get_hl(0, {})
  vim.api.nvim_exec_autocmds("Syntax", { pattern = "cpp" })
  for group, hl in pairs(before) do
    local expected = vim.deepcopy(hl)
    if is_yellow(expected) then
      expected.bold = true
      expected.cterm = vim.tbl_extend("force", expected.cterm or {}, { bold = true })
    end
    local actual = vim.api.nvim_get_hl(0, { name = group, link = true })
    check(vim.deep_equal(actual, expected), spec.name .. ": Syntax autocmd preserves styles: " .. group)
  end
end

-- 3. Unrelated themes stay untouched after switching away
vim.cmd.colorscheme("default")
local before_default = vim.api.nvim_get_hl(0, {})
vim.api.nvim_exec_autocmds("Syntax", { pattern = "cpp" })
check(vim.deep_equal(vim.api.nvim_get_hl(0, {}), before_default), "unrelated themes stay unchanged")

-- 4. All background palettes x both intensities
for bg_name, bg_spec in pairs(palette.backgrounds) do
  for intensity_name, fg_spec in pairs(palette.intensities) do
    dark_yellow.setup({ background = bg_name, intensity = intensity_name })
    vim.cmd.colorscheme("dark-yellow")
    local n = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    local k = vim.api.nvim_get_hl(0, { name = "Keyword", link = false })
    check(hex(n.bg) == bg_spec.bg:lower(), bg_name .. "/" .. intensity_name .. ": bg matches")
    check(hex(n.fg) == fg_spec.fg:lower(), bg_name .. "/" .. intensity_name .. ": fg matches")
    check(hex(k.fg) == fg_spec.yellow:lower(), bg_name .. "/" .. intensity_name .. ": yellow matches")
  end
end

-- 5. Intensity aliases (soft/hard) and live setup() after colorscheme
vim.cmd.colorscheme("dark-yellow")
dark_yellow.setup({ background = "espresso", intensity = "hard" })
check(hex(vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg) == "#1e1a16", "live setup updates background")
check(hex(vim.api.nvim_get_hl(0, { name = "Keyword", link = false }).fg) == "#ffeb80", "intensity='hard' alias maps to high")

dark_yellow.setup({ background = "warm", intensity = "soft" })
check(hex(vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg) == "#2a2520", "warm background applies")
check(hex(vim.api.nvim_get_hl(0, { name = "Keyword", link = false }).fg) == "#fff785", "intensity='soft' alias maps to standard")

-- 6. Elevated float mode & transparent mode
dark_yellow.setup({ background = "soft", intensity = "standard", floats = "elevated" })
check(hex(vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false }).bg) == "#383838", "elevated NormalFloat uses bg_float")
check(hex(vim.api.nvim_get_hl(0, { name = "PmenuSel", link = false }).bg) == "#fff785", "elevated PmenuSel uses yellow")

dark_yellow.setup({ background = "medium", intensity = "standard", floats = "integrated", transparent = true })
check(vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg == nil, "transparent Normal removes bg")
check(vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false }).bg == nil, "transparent integrated NormalFloat removes bg")

-- 7. :DarkYellow user command
vim.cmd("DarkYellow background=slate intensity=high floats=integrated transparent=false")
check(hex(vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg) == "#16191e", ":DarkYellow switches background")
check(hex(vim.api.nvim_get_hl(0, { name = "Keyword", link = false }).fg) == "#ffeb80", ":DarkYellow switches intensity")

-- 8. Hooks: on_colors & on_highlights, plus terminal colors and lualine
dark_yellow.setup({
  background = "medium",
  intensity = "standard",
  on_colors = function(c)
    c.yellow = "#FFE066"
  end,
  on_highlights = function(hl, c)
    hl.Statement = { fg = c.orange, italic = true }
  end,
})
check(hex(vim.api.nvim_get_hl(0, { name = "Keyword", link = false }).fg) == "#ffe066", "on_colors overrides palette")
local stmt = vim.api.nvim_get_hl(0, { name = "Statement", link = false })
check(hex(stmt.fg) == "#e8a06a" and stmt.italic, "on_highlights overrides highlight group")
check(vim.g.terminal_color_3 == "#FFE066", "terminal_color_3 reflects resolved yellow")

package.loaded["lualine.themes.dark-yellow"] = nil
local lualine_theme = require("lualine.themes.dark-yellow")
check(lualine_theme.normal.a.bg == "#FFE066", "lualine theme reads active palette")

-- 9. Invalid options warn cleanly and fall back without crashing
local notified = false
local orig_notify = vim.notify
vim.notify = function(msg, level)
  if level == vim.log.levels.WARN and msg:find("Invalid") then
    notified = true
  end
end
dark_yellow.setup({ background = "nonexistent", intensity = "invalid" })
vim.notify = orig_notify
check(notified, "invalid options trigger warning")
check(hex(vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg) == "#181818", "invalid background falls back to medium")

-- 10. Every defined highlight link resolves to a real highlight group
local highlights_mod = require("dark-yellow.highlights")
for _, float_mode in ipairs({ "integrated", "elevated" }) do
  dark_yellow.setup({ background = "medium", intensity = "standard", floats = float_mode })
  vim.cmd.colorscheme("dark-yellow")
  local built = highlights_mod.build(dark_yellow.colors(), dark_yellow.active_opts())
  for group, spec in pairs(built) do
    if spec.link then
      local target = vim.api.nvim_get_hl(0, { name = spec.link, link = false })
      check(next(target) ~= nil, float_mode .. ": link target exists for " .. group .. " -> " .. spec.link)
    end
  end
end

print("PASS: " .. checks .. " checks passed")
