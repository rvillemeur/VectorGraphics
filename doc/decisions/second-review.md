# The second review

Source, now deleted; read it with `git show` at `20cc1eb`: `doc/REVIEW-2-PLAN.md`. The part shared with
PharoVulkan is in that project's `doc/decisions/third-review.md`.

## Decided

- **An extension of this project never redefines a method PharoVulkan owns.** The gate in
  `VGArchitectureTest` reads the Tonel files, because the image credits a method to whichever project
  loaded last.
- **`VGVulkanBackend >> dispatchOf:during:` catches `VkError` alone**, so a programming mistake no
  longer reads as a device failure.
- **The contour data of a glyph is read in one place**, `TTGlyphRecord`.
- **`VGTiledFillDecoder` reads a frame back; `VGTiledFillEncoding` writes it.** The code tables stay on
  the class side of the encoding: tests send to them, and moving them would only add delegations.
- **An entry and a paint say whether the tiled rasteriser draws them**, instead of a type test.
- **The table of `VGFrameProfile` stays written by hand**, because `VGFrameProfileTest` fails when it
  and the packages disagree.
- **Kept though nothing sends them**, because a user is told to: `releaseClassCachedState`,
  `defaultFamilyPointSize:` and `toRelative:`.
- **The licence is MIT**, and keeps the notices of Cuis and of Alexandrie.

## Measured

Coverage of the driver-free packages, methods / statement nodes. Some tests fail only under
instrumentation, so the figures are low estimates, `VectorGraphics-Canvas` most of all.

| Package | Methods | Statement nodes |
|---|---|---|
| `VectorGraphics-Paths` | 98 % | 98 % |
| `VectorGraphics-Engine` | 86 % | 80 % |
| `VectorGraphics-Canvas-Fonts` | 86 % | 83 % |
| `VectorGraphics-TrueType` | 84 % | 74 % |
| `VectorGraphics-Canvas` | 79 % | 68 % |
| `VectorGraphics-Canvas-Raster` | 75 % | 71 % |
| `VectorGraphics-Canvas-Geometry` | 71 % | 59 % |

`VectorGraphics-Canvas-Tests` takes about ten minutes, the other driver-free packages of both projects
seconds. A fast group and a slow group would let the fast one run on every change.

## Known and not fixed

- A fill closes its last subpath alone, so an open subpath followed by another M leaks its winding
  count to the right edge. Closing each one would also draw the closing line of a stroke made in the
  same pass.
- `SVGPathParser` refuses a number with no digit before its point, such as `.5`.
- `TTFontReader` parses the `kern` table and discards the pairs, so this reader kerns no text.
- The glyph reader divides by zero for a font with no letter M, such as `DroidSansJapanese.ttf`.
- On a machine with no font, `TrueTypeExamples class >> findDefaultFontPath` raises
  `OrderedCollection did not understand #source` instead of its own error.
- `VectorEngineAbstract >> geometryTransformation:` does nothing, and
  `PathCommand >> buildFromStream:in:` has no sender.
- Six methods of `VectorGraphics-Vulkan` still catch every `Error`.

## Left alone on purpose

The pixel inner loops, the long Cairo selectors and the generated `VGAlexandriePortedExperiments`.
