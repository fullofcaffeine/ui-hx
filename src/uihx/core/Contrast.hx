package uihx.core;

import uihx.core.Theme.Palette;

/** One pair of colors that a person cannot read well enough. */
typedef ContrastProblem = {
  final pair:String;
  final ratio:Float;
  final required:Float;
}

/**
 * Checks a palette against the WCAG 2.2 AA contrast minimums.
 *
 * Text needs 4.5 to 1. The outline of a control and the focus ring need 3 to 1.
 * Run `problems` in a test of the product, for the light and the dark palette.
 */
class Contrast {
  static inline final TEXT = 4.5;
  static inline final CONTROL = 3.0;

  public static function problems(palette:Palette):Array<ContrastProblem> {
    final found:Array<ContrastProblem> = [];
    function check(pair:String, front:Color, back:Color, required:Float):Void {
      final value = ratio(front, back);
      if (value < required)
        found.push({pair: pair, ratio: value, required: required});
    }
    final backgrounds = [
      {name: "background", color: palette.background},
      {name: "surface", color: palette.surface},
      {name: "raised", color: palette.raised}
    ];
    for (back in backgrounds) {
      check('text on ${back.name}', palette.text, back.color, TEXT);
      check('mutedText on ${back.name}', palette.mutedText, back.color, TEXT);
      check('accent on ${back.name}', palette.accent, back.color, TEXT);
      check('controlBorder on ${back.name}', palette.controlBorder, back.color, CONTROL);
      check('focus on ${back.name}', palette.focus, back.color, CONTROL);
      // The outline of a destructive button.
      check('danger on ${back.name}', palette.danger.text, back.color, CONTROL);
    }
    check("onAccent on accent", palette.onAccent, palette.accent, TEXT);
    check("success", palette.success.text, palette.success.surface, TEXT);
    check("warning", palette.warning.text, palette.warning.surface, TEXT);
    check("danger", palette.danger.text, palette.danger.surface, TEXT);
    return found;
  }

  /** From 1 (the same color) to 21 (black on white). */
  public static function ratio(left:Color, right:Color):Float {
    final a = luminance(left);
    final b = luminance(right);
    return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
  }

  static function luminance(color:Color):Float
    return 0.2126 * linear(color.channel(0)) + 0.7152 * linear(color.channel(1)) + 0.0722 * linear(color.channel(2));

  static function linear(channel:Int):Float {
    final value = channel / 255;
    return value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
  }
}
