package uihx.test;

import uihx.core.Color;
import uihx.core.Contrast;
import uihx.core.Theme.Palette;
import uihx.core.Theme.ToneColors;
import uihx.core.ThemeCss;

private typedef PaletteChange = {
  @:optional final controlBorder:Color;
  @:optional final text:Color;
  @:optional final mutedText:Color;
  @:optional final accent:Color;
  @:optional final onAccent:Color;
  @:optional final focus:Color;
  @:optional final success:ToneColors;
  @:optional final warning:ToneColors;
  @:optional final danger:ToneColors;
}

class CoreTest {
  static function main():Void {
    final light = ExampleTheme.THEME.light;
    check(Math.abs(Contrast.ratio("#000000", "#ffffff") - 21) < 0.001, "black on white is 21 to 1");
    check(Math.abs(Contrast.ratio("#ffffff", "#767676") - 4.54) < 0.01, "a published reference value");
    check(Contrast.problems(light).length == 0 && Contrast.problems(ExampleTheme.THEME.dark).length == 0,
      "the example theme is readable");

    checkEachField(light);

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

  /**
   * Makes one color unreadable at a time. Only the pairs with that color may
   * fail, so this finds a check that reads the wrong field.
   */
  static function checkEachField(good:Palette):Void {
    final faint = good.surface;
    final onEach = (name:String) -> [for (back in ["background", "surface", "raised"]) '$name on $back'];
    final tone = (surface:Color) -> ({text: surface, surface: surface} : ToneColors);
    final cases:Array<{field:String, palette:Palette, expected:Array<String>}> = [
      {field: "text", palette: with(good, {text: faint}), expected: onEach("text")},
      {field: "mutedText", palette: with(good, {mutedText: faint}), expected: onEach("mutedText")},
      {field: "accent", palette: with(good, {accent: faint}), expected: onEach("accent").concat(["onAccent on accent"])},
      {field: "controlBorder", palette: with(good, {controlBorder: faint}), expected: onEach("controlBorder")},
      {field: "focus", palette: with(good, {focus: faint}), expected: onEach("focus")},
      {field: "onAccent", palette: with(good, {onAccent: good.accent}), expected: ["onAccent on accent"]},
      {field: "success", palette: with(good, {success: tone(good.success.surface)}), expected: ["success"]},
      {field: "warning", palette: with(good, {warning: tone(good.warning.surface)}), expected: ["warning"]},
      {field: "danger", palette: with(good, {danger: tone(good.danger.surface)}), expected: onEach("danger").concat(["danger"])}
    ];
    for (one in cases) {
      final found = [for (problem in Contrast.problems(one.palette)) problem.pair].join(", ");
      check(found == one.expected.join(", "), 'only ${one.field} is refused: $found');
    }
  }

  static function with(good:Palette, change:PaletteChange):Palette
    return {
      background: good.background, surface: good.surface, raised: good.raised, border: good.border,
      controlBorder: change.controlBorder ?? good.controlBorder, text: change.text ?? good.text,
      mutedText: change.mutedText ?? good.mutedText, accent: change.accent ?? good.accent,
      onAccent: change.onAccent ?? good.onAccent, focus: change.focus ?? good.focus,
      success: change.success ?? good.success, warning: change.warning ?? good.warning, danger: change.danger ?? good.danger
    };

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
