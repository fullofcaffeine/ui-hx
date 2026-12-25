package uihx.test;

import genes.react.Element;
import genes.react.JSX.*;
import genes.react.React.useState;
import uihx.dom.Button;
import uihx.dom.Dialog;
import uihx.dom.Icon;
import uihx.dom.IconButton;
import uihx.dom.StatusChip;
import uihx.dom.UiStyles;

/** The page that the browser test opens. */
@:genes.reactComponent
function Example():Element {
  final open = useState(false);
  final removed = useState(false);
  return <main>
    <h1>Example</h1>
    <StatusChip tone={removed.value ? Danger : Success} label={removed.value ? "Removed" : "Ready"} />
    <StatusChip tone={Waiting} label="Waiting" />
    <StatusChip tone={Neutral} label="Not started" />
    <Button label="Remove a file" look={Primary} icon={Folder} onClick={() -> open.set(true)} />
    <Button label="Not available" disabled={true} onClick={() -> removed.set(true)} />
    <Dialog open={open.value} title="Remove this file?" onClose={() -> open.set(false)}>
      <p>You cannot undo this.</p>
      <Button label="Keep" onClick={() -> open.set(false)} />
      <Button label="Remove" look={Destructive} onClick={() -> { removed.set(true); open.set(false); }} />
    </Dialog>
  </main>;
}

/** Ways to close a dialog that do not start in a button of this library. */
@:genes.reactComponent
function HardCases():Element {
  final open = useState(false);
  final busy = useState(false);
  final mounted = useState(false);
  return <main>
    <Button label="Open" look={Quiet} onClick={() -> open.set(true)} />
    <Button label="Open a busy one" onClick={() -> { busy.set(true); open.set(true); }} />
    <IconButton icon={Plus} label="" onClick={() -> {}} />
    <Button label="Add one" onClick={() -> mounted.set(true)} />
    <Dialog open={open.value} title="Form" onClose={() -> if (!busy.value) open.set(false)}>
      <form method="dialog"><button type="submit">Close by form</button></form>
      <IconButton icon={Close} label="Finish" onClick={() -> { busy.set(false); open.set(false); }} />
    </Dialog>
    {mounted.value ? <Dialog open={true} title="Added" onClose={() -> mounted.set(false)}>
      <Icon name={Check} />
    </Dialog> : null}
  </main>;
}

@:jsRequire("react")
extern class ReactRuntime {
  @:native("createElement") static function strict(type:StrictModeType, props:Null<{}>, child:Element):Element;
  static final StrictMode:StrictModeType;
}

@:ts.type("typeof import('react').StrictMode")
extern class StrictModeType {}

@:jsRequire("react-dom/client")
extern class ReactDomClient {
  static function createRoot(container:js.html.Element):{function render(element:Element):Void;};
}

class DomTest {
  static function main():Void {
    final style = js.Browser.document.createStyleElement();
    style.textContent = UiStyles.render(ExampleTheme.THEME);
    js.Browser.document.head.appendChild(style);
    final root:Null<js.html.Element> = js.Browser.document.getElementById("root");
    if (root != null)
      ReactDomClient.createRoot(root).render(ReactRuntime.strict(ReactRuntime.StrictMode, null,
        js.Browser.location.hash == "#hard" ? <HardCases /> : <Example />));
  }
}
