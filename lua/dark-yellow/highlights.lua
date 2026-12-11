local M = {}

local AUGROUP_NAME = "dark_yellow_theme"

local function is_dark_yellow_scheme(name)
  return name == "dark-yellow" or name == "dark-yellow-hard" or name == "dark-yellow-soft"
end

local function with_bold(spec, enabled)
  if not enabled then
    return spec
  end
  local out = vim.tbl_extend("force", {}, spec)
  out.bold = true
  out.cterm = vim.tbl_extend("force", out.cterm or {}, { bold = true })
  return out
end

local function force_bold(group, seen)
  seen = seen or {}
  if seen[group] then
    return
  end
  seen[group] = true

  local hl = vim.api.nvim_get_hl(0, { name = group, link = true })
  if next(hl) == nil then
    return
  end
  if hl.link then
    force_bold(hl.link, seen)
    return
  end
  if hl.bold then
    return
  end

  hl.bold = true
  hl.cterm = vim.tbl_extend("force", hl.cterm or {}, { bold = true })
  vim.api.nvim_set_hl(0, group, hl)
end

local function enforce_bold_yellow()
  local kw = vim.api.nvim_get_hl(0, { name = "Keyword", link = false })
  local git_change = vim.api.nvim_get_hl(0, { name = "GitSignsChange", link = false })
  if not kw.fg then
    return
  end

  for group, hl in pairs(vim.api.nvim_get_hl(0, {})) do
    if hl.fg and (hl.fg == kw.fg or (git_change.fg and hl.fg == git_change.fg)) then
      force_bold(group)
    end
  end
end

local function link_many(groups, target, specs)
  for _, group in ipairs(specs) do
    groups[group] = { link = target }
  end
end

local function add_float_and_menu_groups(groups, colors, opts, bold_yellow)
  if opts.floats == "elevated" then
    groups.NormalFloat = { fg = colors.fg, bg = colors.float_bg }
    groups.FloatBorder = { fg = colors.subtle, bg = colors.float_bg }
    groups.FloatTitle = with_bold({ fg = colors.yellow, bg = colors.float_bg }, bold_yellow)
    groups.FloatFooter = { link = "FloatBorder" }

    groups.Pmenu = { fg = colors.fg, bg = colors.menu_bg }
    groups.PmenuSel = with_bold({ fg = colors.contrast_fg, bg = colors.yellow }, true)
    groups.PmenuSbar = { bg = colors.bg_cursorline }
    groups.PmenuThumb = { bg = colors.subtle }
    groups.PmenuBorder = { fg = colors.subtle, bg = colors.menu_bg }
    groups.PmenuKind = { fg = colors.cyan, bg = colors.menu_bg }
    groups.PmenuKindSel = { link = "PmenuSel" }
    groups.PmenuExtra = { fg = colors.muted, bg = colors.menu_bg }
    groups.PmenuExtraSel = { link = "PmenuSel" }
    groups.PmenuMatch = with_bold({ fg = colors.blue }, true)
    groups.PmenuMatchSel = with_bold({ fg = colors.contrast_fg, bg = colors.yellow }, true)

    groups.TelescopeNormal = { fg = colors.fg, bg = colors.float_bg }
    groups.TelescopeBorder = { fg = colors.subtle, bg = colors.float_bg }
    groups.TelescopePromptBorder = with_bold({ fg = colors.yellow, bg = colors.float_bg }, bold_yellow)
    groups.TelescopePromptTitle = with_bold({ fg = colors.contrast_fg, bg = colors.yellow }, true)
    groups.TelescopeResultsTitle = with_bold({ fg = colors.yellow, bg = colors.float_bg }, bold_yellow)
    groups.TelescopePreviewTitle = { fg = colors.blue, bg = colors.float_bg }
    groups.TelescopeSelection = { fg = colors.fg, bg = colors.bg_cursorline }
    groups.TelescopeMultiSelection = { link = "TelescopeSelection" }
    groups.TelescopeMatching = with_bold({ fg = colors.yellow }, true)

    link_many(groups, "NormalFloat", {
      "BlinkCmpMenu",
      "BlinkCmpDoc",
      "BlinkCmpSignatureHelp",
      "CmpDocumentation",
      "WhichKeyNormal",
      "LazyNormal",
      "MasonNormal",
      "TroubleNormal",
      "TroubleNormalNC",
      "NoiceCmdlinePopup",
      "NoiceConfirm",
      "NoicePopup",
      "NoicePopupmenu",
      "NoiceSplit",
    })
    link_many(groups, "FloatBorder", {
      "BlinkCmpMenuBorder",
      "BlinkCmpDocBorder",
      "BlinkCmpDocSeparator",
      "BlinkCmpSignatureHelpBorder",
      "CmpDocumentationBorder",
      "WhichKeyBorder",
      "NoiceCmdlinePopupBorder",
      "NoiceCmdlinePopupBorderSearch",
      "NoiceConfirmBorder",
      "NoicePopupBorder",
      "NoicePopupmenuBorder",
      "NoiceSplitBorder",
    })
    link_many(groups, "FloatTitle", {
      "WhichKeyTitle",
      "NoiceCmdlinePopupTitle",
    })
    link_many(groups, "PmenuSel", {
      "BlinkCmpMenuSelection",
      "NoicePopupmenuSelected",
    })
    link_many(groups, "TelescopeMatching", {
      "BlinkCmpLabelMatch",
      "BlinkCmpLabelMatchFuzzy",
      "CmpItemAbbrMatch",
      "CmpItemAbbrMatchFuzzy",
      "SnacksPickerMatch",
      "SnacksPickerInputSearch",
      "NoicePopupmenuMatch",
    })

    for _, prefix in ipairs({
      "SnacksPicker",
      "SnacksPickerInput",
      "SnacksPickerList",
      "SnacksPickerPreview",
      "SnacksPickerBox",
    }) do
      groups[prefix] = { link = "NormalFloat" }
      groups[prefix .. "Border"] = { link = "FloatBorder" }
      groups[prefix .. "Footer"] = { link = "FloatBorder" }
      groups[prefix .. "Title"] = { link = "FloatTitle" }
      groups[prefix .. "CursorLine"] = { link = "TelescopeSelection" }
    end
    return
  end

  -- Integrated float mode: popups and pickers share the editor background cleanly.
  groups.NormalFloat = { fg = colors.fg, bg = colors.float_bg }
  groups.FloatBorder = { fg = colors.border, bg = colors.float_bg }
  groups.FloatTitle = with_bold({ fg = colors.yellow, bg = colors.float_bg }, bold_yellow)
  groups.FloatFooter = { link = "FloatBorder" }

  groups.Pmenu = { fg = colors.fg, bg = colors.menu_bg }
  groups.PmenuSel = { link = "Visual" }
  groups.PmenuSbar = { link = "Normal" }
  groups.PmenuThumb = { bg = colors.subtle }
  groups.PmenuBorder = { link = "FloatBorder" }
  groups.PmenuKind = { fg = colors.cyan, bg = colors.menu_bg }
  groups.PmenuKindSel = { link = "Visual" }
  groups.PmenuExtra = { fg = colors.muted, bg = colors.menu_bg }
  groups.PmenuExtraSel = { link = "Visual" }
  groups.PmenuMatch = { link = "Keyword" }
  groups.PmenuMatchSel = with_bold({ fg = colors.yellow, bg = colors.bg_visual }, true)

  link_many(groups, "Normal", {
    "BlinkCmpMenu",
    "BlinkCmpDoc",
    "BlinkCmpSignatureHelp",
    "CmpDocumentation",
    "TelescopeNormal",
    "TelescopePromptNormal",
    "TelescopeResultsNormal",
    "TelescopePreviewNormal",
    "WhichKeyNormal",
    "LazyNormal",
    "MasonNormal",
    "TroubleNormal",
    "NoiceCmdline",
    "NoiceCmdlinePopup",
    "NoiceCmdlinePrompt",
    "NoiceConfirm",
    "NoicePopup",
    "NoicePopupmenu",
    "NoiceSplit",
    "NoiceMini",
  })
  groups.TroubleNormalNC = { link = "NormalNC" }

  link_many(groups, "FloatBorder", {
    "BlinkCmpMenuBorder",
    "BlinkCmpDocBorder",
    "BlinkCmpDocSeparator",
    "BlinkCmpSignatureHelpBorder",
    "CmpDocumentationBorder",
    "TelescopeBorder",
    "TelescopePromptBorder",
    "TelescopeResultsBorder",
    "TelescopePreviewBorder",
    "WhichKeyBorder",
    "LspInfoBorder",
    "NoiceCmdlinePopupBorder",
    "NoiceCmdlinePopupBorderSearch",
    "NoiceConfirmBorder",
    "NoicePopupBorder",
    "NoicePopupmenuBorder",
    "NoiceSplitBorder",
  })
  link_many(groups, "FloatTitle", {
    "TelescopePromptTitle",
    "TelescopeResultsTitle",
    "TelescopePreviewTitle",
    "WhichKeyTitle",
    "NoiceCmdlinePopupTitle",
  })
  link_many(groups, "Visual", {
    "BlinkCmpMenuSelection",
    "TelescopeSelection",
    "TelescopeMultiSelection",
    "NoicePopupmenuSelected",
  })
  link_many(groups, "Keyword", {
    "BlinkCmpLabelMatch",
    "BlinkCmpLabelMatchFuzzy",
    "CmpItemAbbrMatch",
    "CmpItemAbbrMatchFuzzy",
    "TelescopeMatching",
    "TelescopeSelectionCaret",
    "TelescopeMultiIcon",
    "SnacksPickerMatch",
    "SnacksPickerPrompt",
    "SnacksPickerInputSearch",
    "SnacksPickerSelected",
    "NoicePopupmenuMatch",
  })

  for _, prefix in ipairs({
    "SnacksPicker",
    "SnacksPickerInput",
    "SnacksPickerList",
    "SnacksPickerPreview",
    "SnacksPickerBox",
  }) do
    groups[prefix] = { link = "Normal" }
    groups[prefix .. "Border"] = { link = "FloatBorder" }
    groups[prefix .. "Footer"] = { link = "FloatBorder" }
    groups[prefix .. "Title"] = { link = "FloatTitle" }
    groups[prefix .. "CursorLine"] = { link = "Visual" }
  end
end

---Build all highlight group specs for the resolved palette and config.
---@param colors table
---@param opts DarkYellowConfig
---@return table<string, vim.api.keyset.highlight>
function M.build(colors, opts)
  local comment_style = opts.styles and opts.styles.comments or { italic = true }
  local keyword_bold = not (opts.styles and opts.styles.keywords and opts.styles.keywords.bold == false)
  local bold_yellow = not (opts.styles and opts.styles.bold_yellow == false)

  local function yellow_accent(extra)
    local spec = vim.tbl_extend("force", { fg = colors.yellow }, extra or {})
    return with_bold(spec, bold_yellow)
  end

  local function yellow_keyword()
    return with_bold({ fg = colors.yellow }, keyword_bold)
  end

  local function comment_spec()
    return vim.tbl_extend("force", { fg = colors.muted }, comment_style)
  end

  local bg = colors.surface_bg
  local bar_bg = opts.floats == "elevated" and colors.menu_bg or bg
  local bar_nc_bg = opts.transparent and colors.none or (opts.floats == "elevated" and colors.bg_dark or bg)
  local tab_bg = opts.transparent and colors.none or colors.bg_dark

  local groups = {
    -- Base UI
    Normal = { fg = colors.fg, bg = bg },
    NormalNC = { fg = colors.fg, bg = bg },
    SnacksNormal = { link = "Normal" },
    SnacksNormalNC = { link = "NormalNC" },
    StatusLineTerm = { link = "Normal" },
    StatusLineTermNC = { link = "NormalNC" },

    CursorLine = { bg = colors.bg_cursorline },
    CursorColumn = { bg = colors.bg_cursorline },
    ColorColumn = { bg = colors.bg_cursorline },

    -- Gutter / line numbers
    LineNr = { fg = colors.subtle, bg = bg },
    LineNrAbove = { fg = colors.subtle, bg = bg },
    LineNrBelow = { fg = colors.subtle, bg = bg },
    CursorLineNr = yellow_accent({ bg = bg }),
    SignColumn = { bg = bg },
    FoldColumn = { fg = colors.subtle, bg = bg },
    Folded = { fg = colors.muted, bg = colors.bg_cursorline },

    -- Classic syntax
    Comment = comment_spec(),
    SpecialComment = comment_spec(),
    Keyword = yellow_keyword(),
    Conditional = yellow_keyword(),
    Repeat = yellow_keyword(),
    Exception = with_bold({ fg = colors.orange }, keyword_bold),
    Statement = yellow_accent(),
    Label = yellow_accent(),

    Type = { fg = colors.cyan },
    StorageClass = { fg = colors.orange },
    Structure = { fg = colors.cyan },
    Typedef = { fg = colors.cyan },

    Function = { fg = colors.blue },
    Identifier = { fg = colors.fg },

    String = { fg = colors.green },
    Character = { fg = colors.green },

    Number = { fg = colors.orange },
    Float = { fg = colors.orange },
    Boolean = { fg = colors.orange },
    Constant = { fg = colors.purple },

    PreProc = { fg = colors.red_soft },
    Include = { fg = colors.red_soft },
    Define = { fg = colors.red_soft },
    Macro = { fg = colors.red_soft },
    PreCondit = { fg = colors.red_soft },

    Special = { fg = colors.aqua },
    SpecialChar = { fg = colors.aqua },
    Tag = { fg = colors.blue },
    Debug = { fg = colors.orange },

    Operator = { fg = colors.fg },
    Delimiter = { fg = colors.fg_dark },

    Title = with_bold({ fg = colors.yellow }, bold_yellow),
    Directory = { fg = colors.blue },
    Error = { fg = colors.red },
    Todo = with_bold({ fg = colors.contrast_fg, bg = colors.yellow }, true),
    Underlined = { underline = true },
    Bold = { bold = true },
    Italic = { italic = true },

    -- Tree-sitter
    ["@comment"] = comment_spec(),
    ["@comment.documentation"] = comment_spec(),
    ["@comment.todo"] = { link = "Todo" },
    ["@comment.note"] = { fg = colors.blue, bold = true },
    ["@comment.warning"] = yellow_accent(),
    ["@comment.error"] = { fg = colors.red, bold = true },

    ["@keyword"] = yellow_keyword(),
    ["@keyword.conditional"] = yellow_keyword(),
    ["@keyword.conditional.ternary"] = yellow_keyword(),
    ["@keyword.repeat"] = yellow_keyword(),
    ["@keyword.return"] = yellow_keyword(),
    ["@keyword.function"] = yellow_keyword(),
    ["@keyword.exception"] = with_bold({ fg = colors.orange }, keyword_bold),
    ["@keyword.operator"] = yellow_accent(),
    ["@keyword.import"] = { fg = colors.red_soft },
    ["@keyword.directive"] = { fg = colors.red_soft },
    ["@keyword.modifier"] = yellow_accent(),

    ["@type"] = { fg = colors.cyan },
    ["@type.builtin"] = { fg = colors.cyan },
    ["@type.definition"] = { fg = colors.cyan },
    ["@constructor"] = { fg = colors.blue },

    ["@function"] = { fg = colors.blue },
    ["@function.call"] = { fg = colors.blue },
    ["@function.builtin"] = { fg = colors.blue },
    ["@function.method"] = { fg = colors.blue },
    ["@function.method.call"] = { fg = colors.blue },
    ["@function.macro"] = { fg = colors.red_soft },

    -- Keep common variables neutral to prevent visual noise.
    ["@variable"] = { fg = colors.fg },
    ["@variable.builtin"] = { fg = colors.cyan },
    ["@variable.parameter"] = { fg = colors.cyan_soft },
    ["@variable.member"] = { fg = colors.cyan_soft },
    ["@property"] = { fg = colors.cyan_soft },
    ["@field"] = { fg = colors.cyan_soft },

    ["@constant"] = { fg = colors.purple },
    ["@constant.builtin"] = { fg = colors.purple },
    ["@constant.macro"] = { fg = colors.purple },

    ["@string"] = { fg = colors.green },
    ["@string.documentation"] = { fg = colors.green },
    ["@string.escape"] = { fg = colors.aqua },
    ["@string.special"] = { fg = colors.aqua },
    ["@string.regexp"] = { fg = colors.aqua },
    ["@character"] = { fg = colors.green },
    ["@character.special"] = { fg = colors.aqua },

    ["@number"] = { fg = colors.orange },
    ["@number.float"] = { fg = colors.orange },
    ["@boolean"] = { fg = colors.orange },

    ["@operator"] = { fg = colors.fg },
    ["@punctuation.delimiter"] = { fg = colors.fg_dark },
    ["@punctuation.bracket"] = { fg = colors.fg_dark },
    ["@punctuation.special"] = { fg = colors.aqua },

    ["@attribute"] = { fg = colors.red_soft },
    ["@label"] = yellow_accent(),
    ["@module"] = { fg = colors.purple },
    ["@namespace"] = { fg = colors.purple },
    ["@tag"] = { fg = colors.blue },
    ["@tag.attribute"] = { fg = colors.cyan_soft },
    ["@tag.delimiter"] = { fg = colors.fg_dark },

    -- LSP semantic tokens
    ["@lsp.type.class"] = { fg = colors.cyan },
    ["@lsp.type.struct"] = { fg = colors.cyan },
    ["@lsp.type.interface"] = { fg = colors.cyan },
    ["@lsp.type.enum"] = { fg = colors.cyan },
    ["@lsp.type.type"] = { fg = colors.cyan },
    ["@lsp.type.typeParameter"] = { fg = colors.purple },
    ["@lsp.type.function"] = { fg = colors.blue },
    ["@lsp.type.method"] = { fg = colors.blue },
    ["@lsp.type.macro"] = { fg = colors.red_soft },
    ["@lsp.type.enumMember"] = { fg = colors.orange },
    ["@lsp.type.parameter"] = { fg = colors.cyan_soft },
    ["@lsp.type.property"] = { fg = colors.cyan_soft },
    ["@lsp.type.variable"] = { fg = colors.fg },
    ["@lsp.type.namespace"] = { fg = colors.purple },
    ["@lsp.type.decorator"] = { fg = colors.red_soft },
    ["@lsp.mod.deprecated"] = { link = "DiagnosticDeprecated" },

    -- Visual & Search
    Visual = { bg = colors.bg_visual },
    VisualNOS = { bg = colors.bg_visual },
    Search = { fg = colors.contrast_fg, bg = colors.yellow },
    IncSearch = with_bold({ fg = colors.contrast_fg, bg = colors.orange }, true),
    CurSearch = with_bold({ fg = colors.contrast_fg, bg = colors.orange }, true),
    Substitute = { fg = colors.contrast_fg, bg = colors.red },
    QuickFixLine = { bg = colors.bg_visual, bold = true },
    qfLineNr = { fg = colors.subtle },
    qfFileName = { fg = colors.blue },

    -- Statusline / Tabs / Separators
    StatusLine = { fg = colors.fg, bg = bar_bg },
    StatusLineNC = { fg = colors.muted, bg = bar_nc_bg },
    WinSeparator = { fg = colors.border, bg = bg },
    VertSplit = { fg = colors.border, bg = bg },
    WinBar = { fg = colors.fg_dark, bg = bg },
    WinBarNC = { fg = colors.muted, bg = bg },

    TabLine = { fg = colors.muted, bg = tab_bg },
    TabLineFill = { bg = tab_bg },
    TabLineSel = with_bold({ fg = colors.yellow, bg = bar_bg }, bold_yellow),

    -- Messages
    ErrorMsg = { fg = colors.red },
    WarningMsg = yellow_accent(),
    ModeMsg = yellow_accent(),
    MoreMsg = { fg = colors.green },
    Question = yellow_accent(),
    OkMsg = { fg = colors.green },

    -- Diagnostics
    DiagnosticError = { fg = colors.red },
    DiagnosticWarn = yellow_accent(),
    DiagnosticInfo = { fg = colors.blue },
    DiagnosticHint = { fg = colors.cyan },
    DiagnosticOk = { fg = colors.green },

    DiagnosticVirtualTextError = { fg = colors.red },
    DiagnosticVirtualTextWarn = yellow_accent(),
    DiagnosticVirtualTextInfo = { fg = colors.blue },
    DiagnosticVirtualTextHint = { fg = colors.cyan },
    DiagnosticVirtualTextOk = { fg = colors.green },

    DiagnosticUnderlineError = { undercurl = true, sp = colors.red },
    DiagnosticUnderlineWarn = { undercurl = true, sp = colors.yellow },
    DiagnosticUnderlineInfo = { undercurl = true, sp = colors.blue },
    DiagnosticUnderlineHint = { undercurl = true, sp = colors.cyan },
    DiagnosticUnderlineOk = { undercurl = true, sp = colors.green },

    DiagnosticSignError = { link = "DiagnosticError" },
    DiagnosticSignWarn = { link = "DiagnosticWarn" },
    DiagnosticSignInfo = { link = "DiagnosticInfo" },
    DiagnosticSignHint = { link = "DiagnosticHint" },
    DiagnosticSignOk = { link = "DiagnosticOk" },

    DiagnosticFloatingError = { link = "DiagnosticError" },
    DiagnosticFloatingWarn = { link = "DiagnosticWarn" },
    DiagnosticFloatingInfo = { link = "DiagnosticInfo" },
    DiagnosticFloatingHint = { link = "DiagnosticHint" },
    DiagnosticFloatingOk = { link = "DiagnosticOk" },

    DiagnosticUnnecessary = { fg = colors.muted },
    DiagnosticDeprecated = { fg = colors.muted, strikethrough = true },

    -- LSP references & hints
    LspReferenceText = { bg = colors.bg_cursorline },
    LspReferenceRead = { bg = colors.bg_cursorline },
    LspReferenceWrite = { bg = colors.bg_cursorline },
    LspSignatureActiveParameter = yellow_accent(),
    LspInlayHint = { fg = colors.subtle, italic = true },

    -- Diff
    DiffAdd = { fg = colors.green, bg = colors.diff_add_bg },
    DiffChange = yellow_accent({ bg = colors.diff_change_bg }),
    DiffDelete = { fg = colors.red, bg = colors.diff_delete_bg },
    DiffText = { fg = colors.fg, bg = colors.diff_text_bg, bold = true },
    Added = { fg = colors.git_add },
    Changed = with_bold({ fg = colors.git_change }, bold_yellow),
    Removed = { fg = colors.git_delete },

    -- GitSigns
    GitSignsAdd = { fg = colors.git_add, bg = bg },
    GitSignsChange = with_bold({ fg = colors.git_change, bg = bg }, bold_yellow),
    GitSignsDelete = { fg = colors.git_delete, bg = bg },
    GitSignsCurrentLineBlame = { fg = colors.subtle, italic = true },

    -- Neo-tree
    NeoTreeNormal = { fg = colors.fg, bg = bg },
    NeoTreeNormalNC = { fg = colors.fg, bg = bg },
    NeoTreeSignColumn = { bg = bg },
    NeoTreeWinSeparator = { fg = colors.border, bg = bg },
    NeoTreeEndOfBuffer = { fg = colors.bg_dark, bg = bg },
    NeoTreeCursorLine = { bg = colors.bg_cursorline },
    NeoTreeDirectoryName = { fg = colors.fg },
    NeoTreeDirectoryIcon = yellow_accent(),
    NeoTreeRootName = yellow_accent(),
    NeoTreeFileNameOpened = { fg = colors.blue, bold = true },
    NeoTreeGitAdded = { fg = colors.green },
    NeoTreeGitModified = yellow_accent(),
    NeoTreeGitDeleted = { fg = colors.red },

    -- Indent Blankline / Snacks indent
    IblIndent = { fg = colors.guide, bg = bg, nocombine = true },
    IblScope = { fg = colors.scope, bg = bg, nocombine = true },
    IblScopeChar = { fg = colors.scope, bg = bg, nocombine = true },
    IblContext = { fg = colors.scope, bg = bg, nocombine = true },
    IndentBlanklineChar = { link = "IblIndent" },
    IndentBlanklineContextChar = { link = "IblScope" },
    SnacksIndent = { link = "IblIndent" },
    SnacksIndentScope = yellow_accent(),
    QuietIndent = { link = "IblIndent" },

    -- WhichKey
    WhichKey = yellow_accent(),
    WhichKeyGroup = { fg = colors.blue },
    WhichKeyDesc = { fg = colors.fg },
    WhichKeySeparator = { fg = colors.subtle },

    -- Blink.cmp / nvim-cmp metadata
    BlinkCmpLabel = { fg = colors.fg },
    BlinkCmpLabelDeprecated = { fg = colors.muted, strikethrough = true },
    BlinkCmpLabelDetail = { fg = colors.muted },
    BlinkCmpLabelDescription = { fg = colors.muted },
    BlinkCmpSource = { fg = colors.subtle },
    BlinkCmpGhostText = { fg = colors.subtle },
    BlinkCmpKind = { fg = colors.cyan },
    CmpItemAbbr = { fg = colors.fg },
    CmpItemAbbrDeprecated = { fg = colors.muted, strikethrough = true },
    CmpItemMenu = { fg = colors.subtle },
    CmpItemKind = { fg = colors.cyan },

    -- Snacks Dashboard & Notifier
    SnacksDashboardHeader = yellow_accent(),
    SnacksDashboardIcon = yellow_accent(),
    SnacksDashboardKey = { fg = colors.orange, bold = true },
    SnacksDashboardDesc = { fg = colors.fg },
    SnacksDashboardFooter = { fg = colors.muted, italic = true },
    SnacksNotifierInfo = { fg = colors.fg, bg = colors.float_bg },
    SnacksNotifierBorderInfo = { fg = colors.blue, bg = colors.float_bg },
    SnacksNotifierTitleInfo = { fg = colors.blue, bg = colors.float_bg, bold = true },
    SnacksNotifierWarn = { fg = colors.fg, bg = colors.float_bg },
    SnacksNotifierBorderWarn = with_bold({ fg = colors.yellow, bg = colors.float_bg }, bold_yellow),
    SnacksNotifierTitleWarn = with_bold({ fg = colors.yellow, bg = colors.float_bg }, bold_yellow),
    SnacksNotifierError = { fg = colors.fg, bg = colors.float_bg },
    SnacksNotifierBorderError = { fg = colors.red, bg = colors.float_bg },
    SnacksNotifierTitleError = { fg = colors.red, bg = colors.float_bg, bold = true },

    -- Lazy / Flash / RenderMarkdown
    LazyH1 = with_bold({ fg = colors.contrast_fg, bg = colors.yellow }, true),
    LazyButton = { fg = colors.fg, bg = colors.bg_cursorline },
    LazyButtonActive = with_bold({ fg = colors.contrast_fg, bg = colors.yellow }, true),
    FlashMatch = { fg = colors.contrast_fg, bg = colors.blue },
    FlashCurrent = with_bold({ fg = colors.contrast_fg, bg = colors.orange }, true),
    FlashLabel = with_bold({ fg = colors.contrast_fg, bg = colors.yellow }, true),

    -- Markdown
    ["@markup.heading"] = yellow_accent(),
    ["@markup.heading.1"] = yellow_accent(),
    ["@markup.heading.2"] = { fg = colors.blue, bold = true },
    ["@markup.heading.3"] = { fg = colors.cyan, bold = true },
    ["@markup.heading.4"] = { fg = colors.purple, bold = true },
    ["@markup.bold"] = { bold = true },
    ["@markup.italic"] = { italic = true },
    ["@markup.link"] = { fg = colors.blue, underline = true },
    ["@markup.link.url"] = { fg = colors.cyan, underline = true },
    ["@markup.raw"] = { fg = colors.green },
    ["@markup.raw.block"] = { fg = colors.green },
    ["@markup.list"] = yellow_accent(),

    -- Spell checking
    SpellBad = { undercurl = true, sp = colors.red },
    SpellCap = { undercurl = true, sp = colors.yellow },
    SpellRare = { undercurl = true, sp = colors.purple },
    SpellLocal = { undercurl = true, sp = colors.cyan },

    -- Matching brackets
    MatchParen = with_bold({ fg = colors.yellow, underline = true }, bold_yellow),

    -- Cursor
    Cursor = { fg = colors.contrast_fg, bg = colors.cursor, blend = 30 },
    CursorIM = { fg = colors.contrast_fg, bg = colors.cursor, blend = 30 },
    lCursor = { link = "Cursor" },
    TermCursor = { fg = colors.contrast_fg, bg = colors.cursor },

    -- Non-text / whitespace
    EndOfBuffer = { fg = opts.transparent and colors.guide or colors.bg_dark },
    NonText = { fg = colors.guide },
    Whitespace = { fg = colors.guide },
    SpecialKey = { fg = colors.guide },
  }

  add_float_and_menu_groups(groups, colors, opts, bold_yellow)

  if type(opts.on_highlights) == "function" then
    opts.on_highlights(groups, colors)
  end

  return groups
end

local function apply_terminal_colors(colors)
  local palette = {
    [0] = colors.bg_dark,
    [1] = colors.red,
    [2] = colors.green,
    [3] = colors.yellow,
    [4] = colors.blue,
    [5] = colors.purple,
    [6] = colors.cyan,
    [7] = colors.fg_dark,
    [8] = colors.subtle,
    [9] = colors.red_soft,
    [10] = colors.git_add,
    [11] = colors.orange,
    [12] = colors.blue,
    [13] = colors.purple,
    [14] = colors.aqua,
    [15] = colors.fg,
  }
  for idx, hex in pairs(palette) do
    vim.g["terminal_color_" .. idx] = hex
  end
end

local function sync_autocmds(bold_yellow)
  local augroup = vim.api.nvim_create_augroup(AUGROUP_NAME, { clear = true })

  if bold_yellow then
    vim.api.nvim_create_autocmd("Syntax", {
      group = augroup,
      callback = function()
        if is_dark_yellow_scheme(vim.g.colors_name) then
          enforce_bold_yellow()
        end
      end,
    })
  end

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = augroup,
    callback = function()
      if not is_dark_yellow_scheme(vim.g.colors_name) then
        vim.api.nvim_create_augroup(AUGROUP_NAME, { clear = true })
      end
    end,
  })
end

---Apply all highlight groups, terminal colors, and optional syntax emphasis.
---@param colors table
---@param opts DarkYellowConfig
function M.apply(colors, opts)
  local groups = M.build(colors, opts)
  for group, spec in pairs(groups) do
    vim.api.nvim_set_hl(0, group, spec)
  end

  if opts.terminal_colors then
    apply_terminal_colors(colors)
  end

  local bold_yellow = not (opts.styles and opts.styles.bold_yellow == false)
  sync_autocmds(bold_yellow)
end

return M
