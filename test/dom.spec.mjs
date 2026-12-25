import { expect, test } from "@playwright/test";
import { readFileSync } from "node:fs";

const file = (name) => readFileSync(new URL(name, import.meta.url), "utf8");

test.beforeEach(async ({ page }) => {
  await page.setContent('<!doctype html><html lang="en"><div id="root"></div>');
  await page.addStyleTag({ content: file("../src/uihx/dom/ui.css") });
  await page.addScriptTag({ content: file("../build/dom.js") });
});

test("the dialog works with the keyboard and returns the focus", async ({
  page,
}) => {
  const opener = page.getByRole("button", { name: "Remove a file" });
  const dialog = page.getByRole("dialog", { name: "Remove this file?" });
  await page.keyboard.press("Tab");
  await expect(opener).toBeFocused();
  await page.keyboard.press("Enter");
  await expect(dialog).toBeVisible();
  await expect(dialog.getByRole("button", { name: "Keep" })).toBeFocused();

  // Escape goes through the state of the page, so it also works again.
  for (let round = 0; round < 2; round += 1) {
    await page.keyboard.press("Escape");
    await expect(dialog).toBeHidden();
    await expect(opener).toBeFocused();
    await page.keyboard.press("Enter");
    await expect(dialog).toBeVisible();
  }

  await dialog.getByRole("button", { name: "Remove" }).click();
  await expect(dialog).toBeHidden();
  await expect(page.getByText("Removed", { exact: true })).toBeVisible();
});

test("a disabled button does nothing and drawings stay silent", async ({
  page,
}) => {
  const button = page.getByRole("button", { name: "Not available" });
  await expect(button).toBeDisabled();
  await button.click({ force: true });
  await expect(page.getByText("Ready", { exact: true })).toBeVisible();
  for (const icon of await page.locator("svg").all())
    await expect(icon).toHaveAttribute("aria-hidden", "true");
});

test("the colors follow the system, and a choice wins", async ({ page }) => {
  const background = () =>
    page
      .getByRole("button", { name: "Remove a file" })
      .evaluate((element) => getComputedStyle(element).backgroundColor);
  await page.emulateMedia({ colorScheme: "light" });
  expect(await background()).toBe("rgb(11, 92, 116)");
  await page.emulateMedia({ colorScheme: "dark" });
  expect(await background()).toBe("rgb(138, 212, 234)");
  await page.evaluate(() => {
    document.documentElement.dataset.theme = "light";
  });
  expect(await background()).toBe("rgb(11, 92, 116)");
});

test("a chip and a button line up with and without an icon", async ({
  page,
}) => {
  const middle = async (locator) => {
    const box = await locator.boundingBox();
    return box.y + box.height / 2;
  };
  const waiting = await middle(page.getByText("Waiting", { exact: true }));
  const idle = await middle(page.getByText("Not started", { exact: true }));
  expect(Math.abs(waiting - idle)).toBeLessThan(1);
});
