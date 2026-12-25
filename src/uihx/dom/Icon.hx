package uihx.dom;

import genes.react.Element;
import genes.react.JSX.*;

/** The drawings of this library. Each one uses a 24 by 24 grid. */
enum abstract IconName(String) {
  final Back = "back";
  final Check = "check";
  final Clock = "clock";
  final Close = "close";
  final Folder = "folder";
  final Plus = "plus";
  final Warning = "warning";
}

private function drawing(name:IconName):String
  return switch name {
    case Back: "M15 5l-7 7 7 7";
    case Check: "M5 12.5l4.5 4.5L19 7.5";
    case Clock: "M12 3.5a8.5 8.5 0 1 0 0 17a8.5 8.5 0 0 0 0-17zM12 7.5V12l3 2";
    case Close: "M6 6l12 12M18 6L6 18";
    case Folder: "M3.5 7.5a2 2 0 0 1 2-2h4l2 2.5h7a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2z";
    case Plus: "M12 5v14M5 12h14";
    case Warning: "M12 4L3 19.5h18L12 4zM12 10v4.5M12 17v.01";
  };

typedef IconProps = {
  final name:IconName;
}

/**
 * A decorative drawing in the color of the text around it.
 *
 * A screen reader does not announce it, so the text beside it must carry the
 * meaning.
 */
@:genes.reactComponent
function Icon(props:IconProps):Element
  return <svg className="ui-icon" viewBox="0 0 24 24" aria-hidden="true">
    <path d={drawing(props.name)}></path>
  </svg>;

/** The same drawing, for a component that has an optional icon. */
function icon(name:IconName):Element
  return <Icon name={name} />;
