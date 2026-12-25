package uihx.test;

import uihx.core.Contrast;
import uihx.core.Theme.Palette;
import uihx.core.ThemeCss;

class CoreTest {
  static function main():Void {
    final light = ExampleTheme.THEME.light;
    check(Math.abs(Contrast.ratio("#000000", "#ffffff") - 21) < 0.001, "black on white is 21 to 1");
    check(Math.abs(Contrast.ratio("#ffffff", "#767676") - 4.54) < 0.01, "a published reference value");
    check(Contrast.problems(light).length == 0 && Contrast.problems(ExampleTheme.THEME.dark).length == 0,
      "the example theme is readable");

    final faint:Palette = {
      background: light.background, surface: light.surface, raised: light.raised, border: light.border,
      controlBorder: light.controlBorder, text: light.text, mutedText: "#b8c4c0", accent: light.accent,
      onAccent: light.onAccent, focus: light.focus, success: light.success, warning: light.warning, danger: light.danger
    };
    final pairs = [for (problem in Contrast.problems(faint)) problem.pair].join(", ");
    check(pairs == "mutedText on background, mutedText on surface, mutedText on raised", 'faint text is refused: $pairs');

    final css = ThemeCss.render(ExampleTheme.THEME);
    check(css.split("--ui-accent: #0b5c74;").length == 2, "the light accent is written once");
    check(css.split("--ui-accent: #8ad4ea;").length == 3, "the dark accent is written for the system and for a choice");
    js.Browser.console.log(css);
  }

  static function check(passed:Bool, message:String):Void
    if (!passed)
      throw new haxe.Exception(message);
}
