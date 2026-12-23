# Fonts without FreeType

Sources, now deleted; read them with `git show` in the PharoVulkan repository at `79dfd52`: `FONT-PLAN.md`, `FONTS-LOAD-PLAN.md`.

## Decided

- **Bloc loads, measures and draws text through `VectorGraphics-TrueType`.** Cairo may still draw the
  rest. HarfBuzz stays: it shapes from the bytes of a font and needs no FreeType.
- **A glyph is an A8 mask blitted by `cairo_mask_surface`.** That costs 0.42 microseconds a glyph,
  level with FreeType. Filling the outline costs 50, so paths serve shadows and text used as a path.
- **`VGFontManager` is posed as `AeFontManager`'s global instance.** The hook is on the canvas's
  context, not on a Cairo user font.
- **A scan reads metadata only.** A full parse of a 2.2 MB font costs 200 ms against 1 ms. A parsed
  face is kept for the session and dropped when the session changes.
- **A refused font keeps its path and its reason.** The scan goes on.
- **One discovery serves both registries**, `TTFontCatalogue`. It alone names the font directories of a
  platform.
- **Correctness is stated on metrics**, not on pixels compared with FreeType.
- **The `fonts` group loads no software canvas.** The cairo text route is in
  `VectorGraphics-Bloc-Text`. `VectorGraphics-Bloc-FontEngine` holds the install hook alone: were it
  required by `-Bloc`, every load of Bloc would change the image's fonts.
- **`inspectionOfSurface:` and `inspectionFaces:` keep upstream's names** on purpose: they override.

## Left out

Variable fonts, hinting, colour glyphs, bitmap strikes, Type 1, and fontconfig's matching.

## Still owed upstream

`Alexandrie-FreeType` must stay loadable: the gates compare with it, and it owns
`Integer >> from26Dot6FractionalPoint`, which Alexandrie uses outside FreeType.
