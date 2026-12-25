package uihx.dom.internal;

/** Two React 19 hooks that the pinned Genes release does not have yet. */
@:jsRequire("react")
extern class ReactHooks {
  @:genes.reactHook
  static function useId():String;

  /** Runs while the element is still in the page, also when it goes away. */
  @:genes.reactHook
  static function useLayoutEffect(effect:()->(()->Void), ?dependencies:Array<Bool>):Void;
}
