package uihx.dom;

import genes.react.DialogElement;
import genes.react.Element;
import genes.react.JSX.*;
import genes.react.Node;
import genes.react.React.deps;
import genes.react.React.useEffect;
import genes.react.React.useRef;
import genes.react.SyntheticEvent;

typedef DialogProps = {
  final open:Bool;
  final title:String;
  /** Runs when the person presses Escape. Set `open` to false here. */
  final onClose:()->Void;
  /** The content and its buttons. */
  final children:Node;
}

/**
 * A modal dialog on the native `dialog` element.
 *
 * The browser keeps the focus inside, makes the page behind it inert, and
 * returns the focus after the dialog closes. The caller owns the open state.
 */
@:genes.reactComponent
function Dialog(props:DialogProps):Element {
  final element = useRef((null : Null<DialogElement>));

  useEffect(() -> {
    final dialog = element.current;
    if (dialog != null && dialog.open != props.open) {
      if (props.open)
        dialog.showModal();
      else
        dialog.close();
    }
  }, deps(props.open));

  function cancel(event:SyntheticEvent<DialogElement>):Void {
    // The state of the caller closes the dialog, so the two cannot disagree.
    event.preventDefault();
    props.onClose();
  }

  return <dialog className="ui-dialog" ref={element} aria-label={props.title} onCancel={cancel}>
    <h2>{props.title}</h2>
    {props.children}
  </dialog>;
}
