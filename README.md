# ui-hx

Write a readable, accessible interface in Haxe, with fewer lines and fewer
mistakes.

![The example dialog, light and dark](assets/example.png)

```haxe
<StatusChip tone={Success} label="Ready" />
<Button label="Remove a file" look={Primary} icon={Folder} onClick={() -> open.set(true)} />
<Dialog open={open.value} title="Remove this file?" onClose={() -> open.set(false)}>
  <Button label="Keep" onClick={() -> open.set(false)} />
</Dialog>
```

## Why

- **Your product keeps its own look.** You give the color values. The library
  gives the names, and the components use the names.
- **Unreadable colors fail a test.** `Contrast.problems` checks each important
  pair against the WCAG 2.2 AA minimums.
- **Mistakes stop at compile time.** A misspelled property, an unknown look, a
  button without a label, or a color such as `#fff` does not compile. The
  browser console reports an empty label.
- **Correct behavior is the default.** A button does not submit a form by
  accident. The page behind a dialog is inert, and the focus returns when the
  dialog closes or disappears.

## Use it

1. Write your colors once. A missing color does not compile. See
   [`ExampleTheme.hx`](test/uihx/test/ExampleTheme.hx).
2. Put the result of `UiStyles.render(theme)` in a `style` element of your page.
3. Check `Contrast.problems(theme.light)` and `Contrast.problems(theme.dark)`
   in a test.

React Native code can read the same theme fields directly. There are no React
Native components yet.

| Component    | Use it for                                           |
| ------------ | ---------------------------------------------------- |
| `Button`     | An action                                            |
| `IconButton` | An action with only a drawing, such as Back or Close |
| `StatusChip` | A short state in words                               |
| `Dialog`     | A question that the person must answer first         |
| `Icon`       | A decorative drawing beside text                     |

[`docs/GUIDE.md`](docs/GUIDE.md) is the complete reference on one page. Give it
to your AI coding agent.

## Limits

- The version is before 1.0, so names can change.
- It needs [Genes](https://github.com/fullofcaffeine/genes-ts) and React 19.
- Install it with [Lix](https://github.com/lix-pm/lix.client). It is not on
  lib.haxe.org, because Genes is not there.
- The browser tests run in Chromium only. No test uses a real screen reader.

## Work on the library

```sh
pnpm install
pnpm exec playwright install chromium
pnpm check
```

[MIT](LICENSE)
