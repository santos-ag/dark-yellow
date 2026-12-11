local config = require("dark-yellow.config")
local highlights = require("dark-yellow.highlights")
local palette = require("dark-yellow.palette")

local M = {}

local command_registered = false

local function parse_bool(value)
  if value == "true" or value == "1" or value == "on" then
    return true
  end
  if value == "false" or value == "0" or value == "off" then
    return false
  end
  return nil
end

local function is_valid_bg(name)
  for _, bg in ipairs(config.valid_backgrounds) do
    if bg == name then
      return true
    end
  end
  return false
end

local function apply_command_args(fargs)
  if #fargs == 0 then
    local opts = M.active_opts()
    vim.notify(
      string.format(
        "[dark-yellow] scheme=%s background=%s intensity=%s floats=%s transparent=%s",
        tostring(vim.g.colors_name or "dark-yellow"),
        opts.background,
        opts.intensity,
        opts.floats,
        tostring(opts.transparent)
      ),
      vim.log.levels.INFO
    )
    return
  end

  local patch = {}
  for _, arg in ipairs(fargs) do
    local key, value = arg:match("^([%w_]+)=(.+)$")
    if key and value then
      if key == "bg" or key == "background" then
        patch.background = value
      elseif key == "intensity" then
        patch.intensity = value
      elseif key == "floats" then
        patch.floats = value
      elseif key == "transparent" then
        local parsed = parse_bool(value)
        if parsed ~= nil then
          patch.transparent = parsed
        else
          vim.notify("[dark-yellow] Invalid boolean for transparent: " .. value, vim.log.levels.WARN)
          return
        end
      else
        vim.notify("[dark-yellow] Unknown option: " .. key, vim.log.levels.WARN)
        return
      end
    elseif is_valid_bg(arg) then
      patch.background = arg
    elseif arg == "standard" or arg == "high" then
      patch.intensity = arg
    elseif arg == "integrated" or arg == "elevated" then
      patch.floats = arg
    else
      vim.notify("[dark-yellow] Unrecognized argument: " .. arg, vim.log.levels.WARN)
      return
    end
  end

  config.set(vim.tbl_deep_extend("force", vim.deepcopy(config.options), patch))
  vim.cmd.colorscheme("dark-yellow")
end

local function complete_command(arg_lead)
  local candidates = {}
  for _, bg in ipairs(config.valid_backgrounds) do
    table.insert(candidates, "background=" .. bg)
  end
  for _, intensity in ipairs({ "standard", "high" }) do
    table.insert(candidates, "intensity=" .. intensity)
  end
  for _, float_mode in ipairs({ "integrated", "elevated" }) do
    table.insert(candidates, "floats=" .. float_mode)
  end
  table.insert(candidates, "transparent=true")
  table.insert(candidates, "transparent=false")

  return vim.tbl_filter(function(item)
    return vim.startswith(item, arg_lead)
  end, candidates)
end

local function ensure_command()
  if command_registered then
    return
  end
  command_registered = true
  vim.api.nvim_create_user_command("DarkYellow", function(cmd)
    apply_command_args(cmd.fargs)
  end, {
    nargs = "*",
    complete = complete_command,
    desc = "Inspect or switch dark-yellow background, intensity, and float style",
  })
end

---Configure dark-yellow options.
---@param opts? DarkYellowConfig
function M.setup(opts)
  config.set(opts)
  ensure_command()

  local active = vim.g.colors_name
  if active == "dark-yellow" or active == "dark-yellow-hard" or active == "dark-yellow-soft" then
    vim.cmd.colorscheme(active)
  end
end

---Load and apply the colorscheme with optional per-variant overrides.
---@param overrides? table
function M.load(overrides)
  local colors_name = overrides and overrides._colors_name or "dark-yellow"
  local clean_overrides = overrides and vim.tbl_extend("force", {}, overrides) or nil
  if clean_overrides then
    clean_overrides._colors_name = nil
  end

  vim.cmd("highlight clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end

  vim.o.background = "dark"
  vim.g.colors_name = colors_name

  local opts = config.merged(clean_overrides)
  local colors = palette.build(opts)
  M._active = {
    opts = opts,
    colors = colors,
  }

  highlights.apply(colors, opts)
  ensure_command()
end

---Return the currently active palette (or the configured default palette).
---@return table
function M.colors()
  if M._active and M._active.colors then
    return M._active.colors
  end
  return palette.build(config.options)
end

---Return the currently active options (or the configured defaults).
---@return DarkYellowConfig
function M.active_opts()
  if M._active and M._active.opts then
    return M._active.opts
  end
  return config.options
end

return M
