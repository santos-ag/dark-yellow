local M = {}

---@class DarkYellowStyles
---@field comments? { italic?: boolean }
---@field keywords? { bold?: boolean }
---@field bold_yellow? boolean

---@class DarkYellowConfig
---@field background? "hard"|"obsidian"|"medium"|"slate"|"espresso"|"soft"|"warm"
---@field intensity? "standard"|"high"|"soft"|"hard"
---@field floats? "integrated"|"elevated"
---@field transparent? boolean
---@field terminal_colors? boolean
---@field styles? DarkYellowStyles
---@field on_colors? fun(colors: table)
---@field on_highlights? fun(highlights: table, colors: table)

M.defaults = {
  background = "medium",
  intensity = "standard",
  floats = "integrated",
  transparent = false,
  terminal_colors = true,
  styles = {
    comments = { italic = true },
    keywords = { bold = true },
    bold_yellow = true,
  },
  on_colors = nil,
  on_highlights = nil,
}

M.valid_backgrounds = {
  "hard",
  "obsidian",
  "medium",
  "slate",
  "espresso",
  "soft",
  "warm",
}

local background_aliases = {
  default = "medium",
}

local intensity_aliases = {
  standard = "standard",
  soft = "standard",
  high = "high",
  hard = "high",
}

local float_aliases = {
  integrated = "integrated",
  flat = "integrated",
  transparent = "integrated",
  elevated = "elevated",
  surface = "elevated",
}

local function warn(message)
  vim.notify("[dark-yellow] " .. message, vim.log.levels.WARN)
end

local function normalize_choice(value, valid_map, fallback, label, valid_list)
  if value == nil then
    return fallback
  end
  local resolved = valid_map[value]
  if resolved then
    return resolved
  end
  warn(string.format("Invalid %s '%s'. Expected one of: %s. Falling back to '%s'.", label, tostring(value), valid_list, fallback))
  return fallback
end

---Normalize and validate a user configuration table.
---@param opts? DarkYellowConfig
---@return DarkYellowConfig
function M.normalize(opts)
  local merged = vim.tbl_deep_extend("force", vim.deepcopy(M.defaults), opts or {})

  local bg_map = {}
  for _, name in ipairs(M.valid_backgrounds) do
    bg_map[name] = name
  end
  for alias, target in pairs(background_aliases) do
    bg_map[alias] = target
  end

  merged.background = normalize_choice(
    merged.background,
    bg_map,
    M.defaults.background,
    "background",
    table.concat(M.valid_backgrounds, ", ")
  )
  merged.intensity = normalize_choice(
    merged.intensity,
    intensity_aliases,
    M.defaults.intensity,
    "intensity",
    "standard, high (aliases: soft, hard)"
  )
  merged.floats = normalize_choice(
    merged.floats,
    float_aliases,
    M.defaults.floats,
    "floats",
    "integrated, elevated"
  )

  return merged
end

M.options = M.normalize()

---Store user configuration merged onto defaults.
---@param opts? DarkYellowConfig
---@return DarkYellowConfig
function M.set(opts)
  M.options = M.normalize(opts)
  return M.options
end

---Return a transient configuration with `overrides` layered over stored options.
---@param overrides? DarkYellowConfig
---@return DarkYellowConfig
function M.merged(overrides)
  if not overrides or vim.tbl_isempty(overrides) then
    return vim.deepcopy(M.options)
  end
  return M.normalize(vim.tbl_deep_extend("force", vim.deepcopy(M.options), overrides))
end

return M
