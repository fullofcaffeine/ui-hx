package uihx.dom;

import genes.react.Element;
import genes.react.JSX.*;
import uihx.dom.Icon;
import uihx.dom.internal.Words;

/** Each name is used once in this library, so a view can import them all. */
enum abstract ButtonLook(String) to String {
  /** The main action. Use one in a view. */
  final Primary = "primary";
  final Outline = "outline";
  final Quiet = "quiet";
  /** An action that removes or replaces something. */
  final Destructive = "destructive";
}

typedef ButtonProps = {
  final label:String;
  final onClick:()->Void;
  /** `Outline` when omitted. */
  @:optional final look:ButtonLook;
  @:optional final icon:IconName;
  @:optional final disabled:Bool;
}

/**
 * A native button that never submits a form by accident.
 *
 * `<Button label="Save" look={Primary} onClick={save} />`
 */
@:genes.reactComponent
function Button(props:ButtonProps):Element {
  final look:ButtonLook = props.look == null ? Outline : props.look;
  return <button className={'ui-button ui-button-$look'} type="button"
    disabled={props.disabled == true} onClick={_ -> props.onClick()}>
    {props.icon == null ? null : icon(props.icon)}
    {Words.check(props.label, "Button")}
  </button>;
}
