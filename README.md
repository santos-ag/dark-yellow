# dark-yellow

A focused dark colorscheme for Neovim anchored by warm yellow keywords and UI accents, keeping common variables neutral for effortless code readability.

`dark-yellow` splits background tone and color intensity into two independent options, so you can mix any dark canvas (from pitch near-black to soft warm charcoal/brown) with either balanced (`standard`) or punchy (`high`) foreground and syntax colors.

![dark-yellow default preview](assets/preview-default.png)

## Features

- **Three ready-to-use colorschemes**: `dark-yellow`, `dark-yellow-hard`, and `dark-yellow-soft`.
- **7 curated dark background palettes**: all dark and harmonious with yellow — ranging from deep near-black to subtle slate, espresso, and warm gray-brown.
- **2 color intensity levels**: `standard` (balanced, default) and `high` (vivid, high-contrast syntax & accents).
- **Integrated or elevated UI surfaces**: seamless flat floats/menus by default (`integrated`) or raised popup cards (`elevated`).
- **Live switching**: preview backgrounds, intensities, and float styles on the fly with `:DarkYellow`.
- **Broad ecosystem support**: Tree-sitter, LSP semantic tokens, `snacks.nvim`, `telescope.nvim`, `blink.cmp`, `nvim-cmp`, `neo-tree.nvim`, `gitsigns.nvim`, `indent-blankline.nvim`, `which-key.nvim`, `noice.nvim`, `flash.nvim`, `lazy.nvim`, and a built-in `lualine.nvim` theme.

## Installation (lazy.nvim)

### Default setup

```lua
{
  "santos-ag/dark-yellow",
  lazy = false,
  priority = 1000,
  opts = {},
  config = function(_, opts)
    require("dark-yellow").setup(opts)
    vim.cmd.colorscheme("dark-yellow")
  end,
}
```

### Custom background & intensity

```lua
{
  "santos-ag/dark-yellow",
  lazy = false,
  priority = 1000,
  opts = {
    background = "espresso", -- "hard" | "obsidian" | "medium" | "slate" | "espresso" | "soft" | "warm"
    intensity = "high",      -- "standard" (default) | "high"
    floats = "integrated",   -- "integrated" (default) | "elevated"
  },
  config = function(_, opts)
    require("dark-yellow").setup(opts)
    vim.cmd.colorscheme("dark-yellow")
  end,
}
```

### LazyVim

```lua
return {
  {
    "santos-ag/dark-yellow",
    opts = {
      background = "medium",
      intensity = "standard",
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "dark-yellow",
    },
  },
}
```

## Variants & Palettes

### Built-in `:colorscheme` presets

| Colorscheme | Background | Intensity |
|---|---|---|
| `:colorscheme dark-yellow` | Configurable (default: `medium`) | Configurable (default: `standard`) |
| `:colorscheme dark-yellow-hard` | `hard` (`#0A0A0A`) | `high` |
| `:colorscheme dark-yellow-soft` | `soft` (`#262626`) | `standard` |

### Background palettes (`background`)

| Name | Hex | Tone |
|---|---|---|
| `hard` | `#0A0A0A` | Deep near-black for maximum contrast |
| `obsidian` | `#121214` | Very dark neutral graphite |
| `medium` *(default)* | `#181818` | Balanced dark charcoal midpoint |
| `slate` | `#16191E` | Subtle cool dark graphite |
| `espresso` | `#1E1A16` | Deep dark brown-black |
| `soft` | `#262626` | Soft dark charcoal |
| `warm` | `#2A2520` | Soft brownish-gray |

### Element intensity (`intensity`)

| Intensity | Aliases | Character |
|---|---|---|
| `standard` *(default)* | `soft` | Balanced foreground (`#dcdcdc`) and soft yellow (`#FFF785`) for long sessions |
| `high` | `hard` | Brighter foreground (`#e8e8e8`) and richer gold-yellow (`#FFEB80`) with stronger saturation |

## Screenshots

### `dark-yellow-hard` (`hard` background + `high` intensity)

![dark-yellow-hard preview](assets/preview-hard.png)

### `dark-yellow-soft` (`soft` background + `standard` intensity)

![dark-yellow-soft preview](assets/preview-soft.png)

### Background palettes & float styles (`obsidian`, `slate`, `espresso`, `warm`)

![dark-yellow background palettes](assets/preview-palettes.png)

## Configuration

Full default configuration:

```lua
require("dark-yellow").setup({
  -- Background palette:
  -- "hard" | "obsidian" | "medium" | "slate" | "espresso" | "soft" | "warm"
  background = "medium",

  -- Foreground & syntax intensity:
  -- "standard" (default, soft-like) | "high" (hard-like)
  -- Aliases: "soft" -> "standard", "hard" -> "high"
  intensity = "standard",

  -- Popup & floating window style:
  -- "integrated" (shares editor background) | "elevated" (raised card surface)
  floats = "integrated",

  -- Transparent editor background
  transparent = false,

  -- Set vim.g.terminal_color_0..15
  terminal_colors = true,

  styles = {
    comments = { italic = true },
    keywords = { bold = true },
    -- Keep yellow syntax & accents bold even when legacy Vim syntax files reload
    bold_yellow = true,
  },

  -- Customize resolved palette tokens before highlights are built
  on_colors = function(colors) end,

  -- Customize highlight group definitions before they are applied
  on_highlights = function(highlights, colors) end,
})
```

## Live Preview Command

Switch options interactively without restarting Neovim:

```vim
:DarkYellow
:DarkYellow espresso
:DarkYellow background=warm intensity=high
:DarkYellow floats=elevated
:DarkYellow transparent=true
```

## Lualine

A native Lualine theme is included:

```lua
require("lualine").setup({
  options = {
    theme = "dark-yellow",
  },
})
```

## Testing

```sh
nvim --headless -u NONE -i NONE -l tests/run.lua
```

## License

[MIT](LICENSE)
