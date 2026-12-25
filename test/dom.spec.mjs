import { expect, test } from "@playwright/test";
import { readFileSync } from "node:fs";

const file = (name) => readFileSync(new URL(name, import.meta.url), "utf8");

test.beforeEach(async ({ page }) => {
  await page.setContent('<!doctype html><html lang="en"><div id="root"></div>');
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

test.describe("hard cases", () => {
  test.beforeEach(async ({ page }) => {
    await page.evaluate(() => {
      location.hash = "hard";
      document.body.innerHTML = '<div id="root"></div>';
    });
    await page.addScriptTag({ content: file("../build/dom.js") });
  });
  const open = (page, name) => page.getByRole("button", { name, exact: true });

  test("a dialog that a form closes can open again", async ({ page }) => {
    const dialog = page.getByRole("dialog", { name: "Form" });
    for (let round = 0; round < 2; round += 1) {
      await open(page, "Open").click();
      await dialog.getByRole("button", { name: "Close by form" }).click();
      await expect(dialog).toBeHidden();
      await expect(open(page, "Open")).toBeFocused();
    }
  });

  test("a dialog stays while the caller keeps it open", async ({ page }) => {
    const dialog = page.getByRole("dialog", { name: "Form" });
    await open(page, "Open a busy one").click();
    for (let count = 0; count < 4; count += 1) {
      await page.keyboard.press("Escape");
      await page.waitForTimeout(50);
      await expect(dialog).toBeVisible();
    }
    await dialog.getByRole("button", { name: "Finish" }).click();
    await expect(dialog).toBeHidden();
    await expect(open(page, "Open a busy one")).toBeFocused();
  });

  test("an empty label is reported", async ({ page }) => {
    const messages = [];
    page.on("console", (message) => messages.push(message.text()));
    // The next render of the page checks the labels again.
    await open(page, "Open").click();
    await expect(page.getByRole("dialog", { name: "Form" })).toBeVisible();
    expect(new Set(messages)).toEqual(
      new Set(["ui-hx: IconButton needs words. Its text is empty."]),
    );
  });

  test("a removed dialog returns the focus", async ({ page }) => {
    await open(page, "Add one").click();
    await expect(page.getByRole("dialog", { name: "Added" })).toBeVisible();
    await page.keyboard.press("Escape");
    await expect(page.getByRole("dialog")).toHaveCount(0);
    await expect(open(page, "Add one")).toBeFocused();
  });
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
  const buttons = ["Remove a file", "Not available"].map((name) =>
    middle(page.getByRole("button", { name })),
  );
  const [withIcon, without] = await Promise.all(buttons);
  expect(Math.abs(withIcon - without)).toBeLessThan(1);
});
