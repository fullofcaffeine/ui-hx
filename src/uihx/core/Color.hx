package uihx.core;

/**
 * An opaque sRGB color, written as `#rrggbb`.
 *
 * Only this form is accepted, because the contrast check must read each value.
 * A literal is checked when Haxe compiles, so a wrong color cannot ship.
 */
abstract Color(String) to String {
  inline function new(value:String)
    this = value;

  @:from
  public static macro function literal(value:haxe.macro.Expr):haxe.macro.Expr
    return switch value.expr {
      case EConst(CString(text, _)):
        if (!~/^#[0-9a-f]{6}$/.match(text))
          haxe.macro.Context.error('"$text" is not a color. Write six lowercase hex digits, for example "#3a44c0".', value.pos);
        macro @:pos(value.pos) @:privateAccess new uihx.core.Color($value);
      default:
        haxe.macro.Context.error('A color must be a literal such as "#3a44c0".', value.pos);
    }

  /** One channel from 0 to 255. `index` is 0 for red, 1 for green, 2 for blue. */
  public function channel(index:Int):Int {
    final value = Std.parseInt("0x" + css().substr(1 + index * 2, 2));
    if (value == null || index < 0 || index > 2)
      throw new haxe.Exception('A color has the channels 0, 1, and 2, not $index.');
    return value;
  }

  /**
   * The checked text. JavaScript code can pass a wrong value that Haxe never
   * saw. That value must not count as black or reach a style sheet.
   */
  public function css():String {
    if (!~/^#[0-9a-f]{6}$/.match(this))
      throw new haxe.Exception('"$this" is not a color.');
    return this;
  }
}
