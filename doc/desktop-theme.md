# Desktop theme and fonts

On Linux, macOS and Windows, classi reads an optional config file:

```
$XDG_CONFIG_HOME/classi/config.json   (default: ~/.config/classi/config.json)
```

It is watched while the app runs. Edits to it, to the palette file it points
to, or re-pointing a symlink (e.g. a theme switcher) apply immediately.
Without the file, classi uses its built-in green theme.

## Example (Hyprland theme switcher)

```json
{
  "theme": {
    "source": "~/.config/hypr/active-theme.conf"
  },
  "font": {
    "family": "JetBrainsMono Nerd Font",
    "monospace": "JetBrainsMono Nerd Font"
  }
}
```

## `theme`

| Key      | Meaning |
|----------|---------|
| `source` | Palette file. Formats: Hyprland `colors.conf` (`$name = rgb(hex)`), GTK `colors.css` (`@define-color name #hex;`) or CSS variables, Lua (`local name = "#hex"`), JSON (`{"name": "#hex"}`). `~` and `$VAR` are expanded; symlinks are followed. |
| `mode`   | `auto` (default), `light` or `dark`. `auto` reads a `mode` file (`dark`/`light`) next to the resolved source, else uses the luminance of `base`. While a palette is active the in-app light/dark switch is disabled. |
| `colors` | Palette overrides, e.g. `{"mauve": "#ff8204"}`. With `base` and `text` it also works without `source`. |
| `roles`  | Which palette color fills which accent role. Defaults: `primary: mauve`, `secondary: lavender`, `tertiary: teal`, `error: red`. |

The palette uses Catppuccin names. Required: `base`, `text`. Used if present:
`mantle`, `crust`, `surface0`–`surface2`, `overlay0`, `subtext0`/`subtext1`.

| Palette    | Used for |
|------------|----------|
| `base`     | window background |
| `mantle`, `crust` | lower surfaces |
| `surface0`–`surface2` | cards, fields, chips (rising elevation) |
| `text` / `subtext0` | text / secondary text |
| `overlay0` | outlines |

## `font`

| Key         | Meaning |
|-------------|---------|
| `family`    | UI font; any installed (fontconfig) family name. |
| `fallback`  | String or list of fallback families. |
| `monospace` | Font for error details and Typst output (default `monospace`). |
| `files`     | `{"Family": "path/to/font.ttf"}` for fonts that are not installed. |

Problems (unreadable files, invalid JSON, missing colors) are shown under
Settings → Theme.
