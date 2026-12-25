package uihx.dom.internal;

/**
 * Reports a control that has no words, because a screen reader cannot name it.
 *
 * This is an error in the console and not an exception: one missing translation
 * must not stop a whole application. Genes does not show the text of a property
 * to a type, so this check cannot run when Haxe compiles.
 */
class Words {
  public static function check(words:String, component:String):String {
    if (StringTools.trim(words) == "")
      js.Browser.console.error('ui-hx: $component needs words. Its text is empty.');
    return words;
  }
}
