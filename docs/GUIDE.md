# Guide

Import each module that you use. Its short names, such as `Primary`, come with
it. Each short name has one meaning in the whole library.

| Module                | Names                                                          |
| --------------------- | -------------------------------------------------------------- |
| `uihx.dom.Button`     | `Primary`, `Outline` (default), `Quiet`, `Destructive`         |
| `uihx.dom.StatusChip` | `Neutral`, `Success`, `Waiting`, `Danger`                      |
| `uihx.dom.Icon`       | `Back`, `Check`, `Clock`, `Close`, `Folder`, `Plus`, `Warning` |
| `uihx.dom.IconButton` | none                                                           |
| `uihx.dom.Dialog`     | none                                                           |
| `uihx.core.Theme`     | `Theme`, `Palette`, `ToneColors`                               |

```haxe
<Button label="Save" onClick={save} look={Primary} icon={Check} disabled={busy} />
<IconButton icon={Close} label="Close" onClick={close} />
<StatusChip tone={Waiting} label="Waiting" />
<Dialog open={open.value} title="Remove?" onClose={() -> open.set(false)}>…</Dialog>
```

`look`, `icon` of a `Button`, and `disabled` are optional. Everything else is
required. `onClick` and `onClose` are functions without arguments.

`UiStyles.render(theme)` returns all the CSS. `Contrast.problems(palette)`
returns the color pairs that are hard to read.

## Rules

- Use one `Primary` button in a view.
- Write the state in the label of a chip. Color only repeats it.
- Set `open` to false in `onClose`. `open` always decides.
- Do not pass an empty label. The browser console reports it.
- Write a color as six lowercase hex digits: `"#3a44c0"`.
- Use the CSS variables, such as `var(--ui-surface)`, in your own CSS. Do not
  copy a color value.

## What belongs here

A component belongs here when two products need it with the same behavior. Navigation,
product pictures, and product words stay in the product.
