package uihx.test;

import genes.react.Element;
import genes.react.JSX.*;
import genes.react.React.useState;
import uihx.core.ThemeCss;
import uihx.dom.Button;
import uihx.dom.Dialog;
import uihx.dom.Icon;
import uihx.dom.StatusChip;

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
    <Button look={Primary} icon={Folder} onClick={_ -> open.set(true)}>Remove a file</Button>
    <Button disabled={true} onClick={_ -> removed.set(true)}>Not available</Button>
    <Dialog open={open.value} title="Remove this file?" onClose={() -> open.set(false)}>
      <p>You cannot undo this.</p>
      <Button onClick={_ -> open.set(false)}>Keep</Button>
      <Button look={Destructive} onClick={_ -> { removed.set(true); open.set(false); }}>Remove</Button>
    </Dialog>
  </main>;
}

@:jsRequire("react-dom/client")
extern class ReactDomClient {
  static function createRoot(container:js.html.Element):{function render(element:Element):Void;};
}

class DomTest {
  static function main():Void {
    final style = js.Browser.document.createStyleElement();
    style.textContent = ThemeCss.render(ExampleTheme.THEME);
    js.Browser.document.head.appendChild(style);
    final root:Null<js.html.Element> = js.Browser.document.getElementById("root");
    if (root != null)
      ReactDomClient.createRoot(root).render(<Example />);
  }
}
