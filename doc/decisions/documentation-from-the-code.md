# Documentation drawn from the code

Sources, now deleted; read them with `git show` at `1b463b5`: `doc/FONT-ARCHDOC-PLAN.md`.

## Decided

- **Two artefacts, two libraries.** ArchDoc draws the structure from pragmas on accessors. AlgoTrace
  records the order of a real headless run. A picture is never copied into a document.
- **Where a class has no accessor for a slot, it declares the relation in a class-side table.** No
  accessor is added for documentation's sake.
- **The recording uses MetaLinks removed in an `ensure:`.** A literal fixture of order, depth and
  selector holds it. Its gate recompiles methods and runs alone.
- **Both libraries are in the `documentation` group alone.**
- **Manifests declare no forbidden dependency.** `VGArchitectureTest` already states them.
- **A row of a table opens on the object it is about**, through `asInspectorModel`. Views whose rows
  lead nowhere keep plain associations.
- **A glyph sheet is a table with a row a glyph index**, sized from the face's metrics rather than its
  widest advance, which one odd glyph can inflate.
- **A scene is drawn by the renderer that measured it** (`VGMeasuredScene`).
- **Fonts and renderer are posed and restored together.** `VGFontEngine uninstall` repairs a
  half-posed image.

## Refused

- Two types for a font path, `String` and `FileReference`, merged at every call.
- One shared fixture locator, until a third client appears.
