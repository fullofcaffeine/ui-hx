package uihx.dom;

import uihx.core.Theme;
import uihx.core.ThemeCss;

/** All the CSS that a page needs: the colors of the theme and `ui.css`. */
class UiStyles {
  public static function render(theme:Theme):String
    return ThemeCss.render(theme) + componentRules();

  /** Puts `ui.css` in the program, so a consumer needs no path to the file. */
  static macro function componentRules():haxe.macro.Expr {
    final path = haxe.macro.Context.resolvePath("uihx/dom/ui.css");
    haxe.macro.Context.registerModuleDependency("uihx.dom.UiStyles", path);
    return macro $v{sys.io.File.getContent(path)};
  }
}
