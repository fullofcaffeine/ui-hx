package uihx.test;

import uihx.core.Color;
import uihx.core.Contrast;
import uihx.core.Theme.Palette;
import uihx.core.Theme.ToneColors;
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

    // One color for everything: each pair that the check knows must fail.
    final same:Color = "#808080";
    final tone:ToneColors = {text: same, surface: same};
    final flat:Palette = {
      background: same, surface: same, raised: same, border: same, controlBorder: same, text: same, mutedText: same,
      accent: same, onAccent: same, focus: same, success: tone, warning: tone, danger: tone
    };
    final expected = [for (back in ["background", "surface", "raised"])
      for (front in ["text", "mutedText", "accent", "controlBorder", "focus", "danger"]) '$front on $back']
      .concat(["onAccent on accent", "success", "warning", "danger"]);
    check([for (problem in Contrast.problems(flat)) problem.pair].join(", ") == expected.join(", "),
      "each pair is checked");

    checkRefused(() -> same.channel(3), "a fourth channel");
    // Not a Haxe literal: this stands for a value from JavaScript code.
    final wrong:Color = @:privateAccess new Color("red; }");
    checkRefused(() -> wrong.channel(0), "a wrong color in the contrast check");
    checkRefused(() -> wrong.css(), "a wrong color in a style sheet");
  }

  static function checkRefused(action:()->Void, message:String):Void {
    var refused = false;
    try
      action()
    catch (_:haxe.Exception)
      refused = true;
    check(refused, '$message is refused');
  }

  static function check(passed:Bool, message:String):Void
    if (!passed)
      throw new haxe.Exception(message);
}
