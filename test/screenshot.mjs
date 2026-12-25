// Makes the README picture from the real components: node test/screenshot.mjs
import { chromium } from "@playwright/test";
import { readFileSync } from "node:fs";

const file = (name) => readFileSync(new URL(name, import.meta.url), "utf8");
const browser = await chromium.launch();
const page = await browser.newPage({
  viewport: { width: 1000, height: 390 },
  deviceScaleFactor: 2,
});
const side = (theme) => `<div class="side" data-theme="${theme}"></div>`;
await page.setContent(
  `<!doctype html><style>body{margin:0;display:flex;font:16px system-ui}.side{flex:1;height:390px;padding:28px;box-sizing:border-box;background:var(--ui-background);color:var(--ui-text)}.side .ui-dialog{position:static;width:320px;margin:22px 0 0}.side h1,.side h2{margin:0 0 12px}.side p{margin:0 0 16px}.side main>.ui-button,.side main>.ui-chip{margin:0 8px 0 0}h1{font-size:22px}.side main>.ui-chip{margin-bottom:16px}.side p+.ui-button{margin-right:8px}</style>${side("light")}${side("dark")}<div id="root" hidden></div>`,
);
await page.addStyleTag({ content: file("../src/uihx/dom/ui.css") });
await page.addScriptTag({ content: file("../build/dom.js") });
await page.locator("#root main").waitFor({ state: "attached" });
await page.evaluate(() => {
  for (const target of document.querySelectorAll(".side")) {
    target.append(document.querySelector("#root main").cloneNode(true));
    target.querySelector("dialog").show();
  }
});
await page.screenshot({ path: "assets/example.png" });
await browser.close();
