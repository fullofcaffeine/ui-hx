// Each case is a mistake that is easy to make. It must fail when Haxe compiles,
// and the message must name the mistake.
import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { mkdtemp, rm, writeFile } from "node:fs/promises";
import path from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));

async function compile(body) {
  const folder = await mkdtemp(path.join(root, "build", "mistake-"));
  try {
    await writeFile(
      path.join(folder, "Mistake.hx"),
      `import genes.react.Element;
import genes.react.JSX.*;
import uihx.core.Color;
import uihx.dom.Button;
import uihx.dom.Dialog;
import uihx.dom.StatusChip;
@:genes.reactComponent
function View():Element { ${body} }
class Mistake { static function main() js.Browser.console.log(<View />); }
`,
    );
    return await new Promise((resolve) => {
      execFile(
        path.join(root, "node_modules/.bin/haxe"),
        [
          ..."-lib genes-ts -cp src -D genes.ts -D genes.ts.jsx_import_source=react".split(
            " ",
          ),
          ...["-cp", folder, "--main", "Mistake"],
          ...["-js", path.join(folder, "out", "index.tsx")],
        ],
        { cwd: root },
        (error, stdout, stderr) =>
          resolve({ ok: error === null, output: stdout + stderr }),
      );
    });
  } finally {
    await rm(folder, { force: true, recursive: true });
  }
}

const cases = [
  [
    "a correct view compiles",
    "return <Button onClick={_ -> {}}>Save</Button>;",
    null,
  ],
  [
    "an unknown look",
    "return <Button look={Huge} onClick={_ -> {}}>Save</Button>;",
    /Huge/u,
  ],
  [
    "a look written as text",
    'return <Button look="primary" onClick={_ -> {}}>Save</Button>;',
    /look|ButtonLook/u,
  ],
  ["a button without an action", "return <Button>Save</Button>;", /onClick/u],
  ["a state without words", "return <StatusChip tone={Success} />;", /label/u],
  [
    "a dialog without a title",
    "return <Dialog open={true} onClose={() -> {}}>Text</Dialog>;",
    /title/u,
  ],
  [
    "a misspelled property",
    "return <Button onClick={_ -> {}} disabeld={true}>Save</Button>;",
    /disabeld/u,
  ],
  [
    "a short color",
    'final color:Color = "#fff"; return <p>{(color : String)}</p>;',
    /six lowercase hex digits/u,
  ],
];

for (const [name, body, message] of cases) {
  test(name, async () => {
    const { ok, output } = await compile(body);
    assert.equal(ok, message === null, output);
    if (message !== null) assert.match(output, message);
  });
}
