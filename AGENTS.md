# Agent instructions

- Haxe in `src/` is the source. Never edit `build/`.
- Read `docs/GUIDE.md` before you use or add a component. Keep it to one page.
- Keep the library free of product names, product words, and product colors.
- Do not use `Dynamic`, `Any`, `untyped`, or `cast`. Do not weaken
  `tsconfig.json`.
- Do not copy component source from another project. Write it new, or record the
  license and the origin first.
- A new component needs a case in `test/dom.spec.mjs` and its likely mistake in
  `test/compile-errors.test.mjs`.
- Each short name, such as `Primary`, must have one meaning in the library.
- Run `pnpm check` before a commit. An independent review accepts each change.
