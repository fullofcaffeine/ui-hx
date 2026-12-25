package uihx.dom;

import genes.react.Element;
import genes.react.JSX.*;
import uihx.dom.Icon;
import uihx.dom.internal.Words;

typedef IconButtonProps = {
  final icon:IconName;
  /** A screen reader says these words, and the pointer shows them. */
  final label:String;
  final onClick:()->Void;
  @:optional final disabled:Bool;
}

/** A button for a drawing that everybody knows, such as `Back` or `Close`. */
@:genes.reactComponent
function IconButton(props:IconButtonProps):Element
  return <button className="ui-button ui-button-icon" type="button" aria-label={Words.check(props.label, "IconButton")}
    title={props.label} disabled={props.disabled == true} onClick={_ -> props.onClick()}>
    <Icon name={props.icon} />
  </button>;
