package uihx.dom;

import genes.react.Element;
import genes.react.JSX.*;
import uihx.dom.Icon;
import uihx.dom.internal.Words;

enum abstract StatusTone(String) to String {
  final Neutral = "neutral";
  final Success = "success";
  /** A healthy step that still waits. */
  final Waiting = "warning";
  final Danger = "danger";
}

typedef StatusChipProps = {
  final tone:StatusTone;
  /** The state in words. Color and drawing only repeat it. */
  final label:String;
}

/** A short state, such as `<StatusChip tone={Success} label="Checked" />`. */
@:genes.reactComponent
function StatusChip(props:StatusChipProps):Element {
  final name:Null<IconName> = switch props.tone {
    case Neutral: null;
    case Success: Check;
    case Waiting: Clock;
    case Danger: Warning;
  };
  return <span className={'ui-chip ui-chip-${props.tone}'}>
    {name == null ? null : icon(name)}
    {Words.check(props.label, "StatusChip")}
  </span>;
}
