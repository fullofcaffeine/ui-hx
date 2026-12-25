package uihx.core;

/** A meaning together with its background. */
typedef ToneColors = {
  final text:Color;
  final surface:Color;
}

/**
 * The colors of one appearance, named by purpose.
 *
 * Every field is required. A theme that forgets one does not compile.
 */
typedef Palette = {
  /** Window background. */
  final background:Color;
  /** Cards and panels. */
  final surface:Color;
  /** A selected row or a neutral label. */
  final raised:Color;
  /** Dividers. They carry no information alone. */
  final border:Color;
  /** The outline of a control. */
  final controlBorder:Color;
  final text:Color;
  final mutedText:Color;
  final accent:Color;
  final onAccent:Color;
  final focus:Color;
  final success:ToneColors;
  final warning:ToneColors;
  final danger:ToneColors;
}

/**
 * One product look.
 *
 * The product owns the values. This library owns the names, the contrast rule,
 * and the components that use the names. Web code turns a theme into CSS with
 * `ThemeCss`. React Native code reads the same fields directly.
 */
typedef Theme = {
  final light:Palette;
  final dark:Palette;
}
