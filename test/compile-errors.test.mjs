// Each case is a mistake that is easy to make. It must fail when Haxe compiles,
// and the message must name the mistake.
import assert from "node:assert/strict";
import { execFile } from "node:child_process";
import { mkdir, mkdtemp, rm, writeFile } from "node:fs/promises";
import path from "node:path";
import { describe, test } from "node:test";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("..", import.meta.url));

async function compile(body) {
  await mkdir(path.join(root, "build"), { recursive: true });
  const folder = await mkdtemp(path.join(root, "build", "mistake-"));
  try {
    await writeFile(
      path.join(folder, "Mistake.hx"),
      `import genes.react.Element;
import genes.react.JSX.*;
import uihx.core.Color;
import uihx.dom.Button;
import uihx.dom.Dialog;
import uihx.dom.Icon;
import uihx.dom.IconButton;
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

const save = "onClick={() -> {}}";
const cases = [
  [
    "a correct view compiles",
    `final words = "Save"; return <Button label={words} ${save} />;`,
    null,
  ],
  [
    "an unknown look",
    `return <Button label="Save" look={Huge} ${save} />;`,
    /Huge/u,
  ],
  [
    "a look written as text",
    `return <Button label="Save" look="primary" ${save} />;`,
    /look|ButtonLook/u,
  ],
  ["a button without an action", 'return <Button label="Save" />;', /onClick/u],
  [
    "a button without a label",
    `return <Button icon={Close} ${save} />;`,
    /label/u,
  ],
  [
    "a drawing button without a label",
    `return <IconButton icon={Close} ${save} />;`,
    /label/u,
  ],
  ["a state without words", "return <StatusChip tone={Success} />;", /label/u],
  [
    "a dialog without a title",
    "return <Dialog open={true} onClose={() -> {}}>Text</Dialog>;",
    /title/u,
  ],
  [
    "a dialog that cannot close",
    'return <Dialog open={true} title="A">Text</Dialog>;',
    /onClose/u,
  ],
  [
    "a misspelled property",
    `return <Button label="Save" ${save} disabeld={true} />;`,
    /disabeld/u,
  ],
  [
    "a short color",
    'final color:Color = "#fff"; return <p>{(color : String)}</p>;',
    /six lowercase hex digits/u,
  ],
];

// Genes checks component properties while it writes output, so each case needs
// a complete compile. Three at a time keep a small machine usable.
describe("mistakes", { concurrency: 3 }, () => {
  for (const [name, body, message] of cases) {
    test(name, async () => {
      const { ok, output } = await compile(body);
      assert.equal(ok, message === null, output);
      if (message !== null) assert.match(output, message);
    });
  }
});
