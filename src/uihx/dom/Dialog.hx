package uihx.dom;

import genes.react.DialogElement;
import genes.react.Element;
import genes.react.JSX.*;
import genes.react.Node;
import genes.react.React.useRef;
import genes.react.SyntheticEvent;
import uihx.dom.internal.ReactHooks;
import uihx.dom.internal.Words;

typedef DialogProps = {
  final open:Bool;
  final title:String;
  /** Runs when the person closes the dialog. Set `open` to false here. */
  final onClose:()->Void;
  /** The content and its buttons. */
  final children:Node;
}

/**
 * A modal dialog on the native `dialog` element.
 *
 * The page behind it is inert while it is open. The focus returns when it
 * closes, also when the caller removes the whole component. `open` always
 * decides: if the browser closes the dialog and the caller keeps `open`, the
 * dialog opens again.
 */
@:genes.reactComponent
function Dialog(props:DialogProps):Element {
  final element = useRef((null : Null<DialogElement>));
  final titleId = ReactHooks.useId();

  ReactHooks.useLayoutEffect(() -> {
    final dialog = element.current;
    if (dialog != null && dialog.open != props.open) {
      if (props.open)
        dialog.showModal();
      else
        dialog.close();
    }
    return () -> {};
  });
  ReactHooks.useLayoutEffect(() -> {
    final dialog = element.current;
    return () -> {
      // Close before the element leaves the page. Then the browser can still
      // return the focus.
      if (dialog != null && dialog.open)
        dialog.close();
    };
  }, []);

  function cancel(event:SyntheticEvent<DialogElement>):Void {
    event.preventDefault();
    props.onClose();
  }

  // The browser closes the dialog itself for a form with the dialog method, and
  // for a repeated Escape.
  function closed(event:SyntheticEvent<DialogElement>):Void {
    final dialog = element.current;
    if (props.open && dialog != null && !dialog.open) {
      dialog.showModal();
      props.onClose();
    }
  }

  return <dialog className="ui-dialog" ref={element} aria-labelledby={titleId} onCancel={cancel} onClose={closed}>
    <h2 id={titleId}>{Words.check(props.title, "Dialog")}</h2>
    {props.children}
  </dialog>;
}
