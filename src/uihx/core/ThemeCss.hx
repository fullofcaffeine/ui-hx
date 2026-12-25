package uihx.core;

import uihx.core.Theme.Palette;

/**
 * Writes a theme as CSS custom properties, such as `--ui-accent`.
 *
 * The page follows the appearance of the system. An element with
 * `data-theme="light"` or `data-theme="dark"` selects one appearance.
 */
class ThemeCss {
  public static function render(theme:Theme):String {
    final light = declarations(theme.light, "light");
    final dark = declarations(theme.dark, "dark");
    return ':root, [data-theme="light"] {\n$light}\n'
      + '@media (prefers-color-scheme: dark) {\n:root:not([data-theme]) {\n$dark}\n}\n'
      + '[data-theme="dark"] {\n$dark}\n';
  }

  static function declarations(palette:Palette, scheme:String):String {
    final values:Array<{name:String, color:Color}> = [
      {name: "background", color: palette.background},
      {name: "surface", color: palette.surface},
      {name: "raised", color: palette.raised},
      {name: "border", color: palette.border},
      {name: "control-border", color: palette.controlBorder},
      {name: "text", color: palette.text},
      {name: "muted-text", color: palette.mutedText},
      {name: "accent", color: palette.accent},
      {name: "on-accent", color: palette.onAccent},
      {name: "focus", color: palette.focus},
      {name: "success", color: palette.success.text},
      {name: "success-surface", color: palette.success.surface},
      {name: "warning", color: palette.warning.text},
      {name: "warning-surface", color: palette.warning.surface},
      {name: "danger", color: palette.danger.text},
      {name: "danger-surface", color: palette.danger.surface}
    ];
    return '  color-scheme: $scheme;\n'
      + [for (value in values) '  --ui-${value.name}: ${value.color.css()};\n'].join("");
  }
}
