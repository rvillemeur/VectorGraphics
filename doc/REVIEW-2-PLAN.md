# VectorGraphics — second architecture and code review

Written 2026-12-23, against `9e5fac1`. The review read VectorGraphics and PharoVulkan together. This
document holds the VectorGraphics findings. The verdict, the rules both projects share and the
single order of work are in `PharoVulkan/doc/REVIEW-3-PLAN.md`; the point numbers below are its
numbers.

Points 2 to 7 are done, and nothing else is planned here.

## Baseline

Coverage of the driver-free packages. Some tests fail only under instrumentation, so the figures
are low estimates, `VectorGraphics-Canvas` most of all.

| Package | Methods | Statement nodes |
|---|---|---|
| `VectorGraphics-Canvas-Fonts` | 86 % | 83 % |
| `VectorGraphics-Paths` | 85 % | 89 % |
| `VectorGraphics-TrueType` | 84 % | 74 % |
| `VectorGraphics-Canvas` | 79 % | 68 % |
| `VectorGraphics-Canvas-Raster` | 75 % | 71 % |
| `VectorGraphics-Engine` | 72 % | 64 % |
| `VectorGraphics-Canvas-Geometry` | 71 % | 59 % |

The Bloc and Vulkan packages were not measured.

`VectorGraphics-Canvas-Tests` took 631 s; the nine other driver-free packages of the two projects
took about 12 s together. A fast group and a slow group would let the fast one run on every change.

## Point 2 — the extension files that redefine PharoVulkan

`VkAccess2.extension.st` and `VkPipelineStage2.extension.st`, in `VectorGraphics-Vulkan`, define
`shaderReadBit`, `shaderWriteBit` and `computeShaderBit`. PharoVulkan generates the same methods
since its commit `7d7198e`. The image already gives them to PharoVulkan, so the package reads as
modified; committing it removes the two files.

Then add a gate: no extension of this project may redefine a method PharoVulkan owns.

**Status.** Done.

- The two files are gone. This project now needs a PharoVulkan that holds `7d7198e`.
- `VGArchitectureTest` already had a gate against redefinitions, but it asks the image which methods
  are ours. PharoVulkan was loaded last, so the image filed the three methods under PharoVulkan and
  the gate saw nothing. `testNoExtensionFileOfThisProjectDefinesAMethodAnotherProjectOwns` reads the
  files instead, and failed on exactly these three methods before they were removed.
- The older gate could not see a keyword method either: it searched for the selector followed by a
  bracket, and the header carries the argument names. Both gates now parse the Tonel file.

## Point 3 — documentation that is wrong

- `CLAUDE.md` says `VectorCanvas` inherits from `Canvas`. Its superclass is `Object`.
- `CLAUDE.md` said `VGArchitectureTest` holds 60 tests. Corrected with point 2: it holds 81.
- `README.md` and `CLAUDE.md` disagree on whether PharoVulkan is published.
- The class comments of `VGCairoContext` and `VGCairoImageSurface` still describe a skeleton.
- There is no root licence, no `.gitignore` and no continuous integration.

**Status.** Done.

- The false statements above are corrected. So are those of seven more class comments that described
  unfinished work or a package that does not exist, and three manifests that named
  `VectorGraphics-Canvas-Paths`.
- `LICENSE` is MIT and keeps the notices of Cuis and of Alexandrie. The fonts keep their own.
- `.smalltalk.ston` runs the suites that need neither Bloc, nor Alexandrie, nor a device. It was run
  locally with smalltalkCI on Pharo 14. The GitHub workflow itself has not run before the first push.
- `VGArchitectureTest` is not in it, because it needs every package loaded, Bloc included.

**Found on the way, fixed.** `TextDrawingExamples class >> defaultFontPath` answered the first `.ttf`
of the system, whatever its style. Where that file is a bold one, `TrueTypeFontFamily` refuses it. It
now answers the first plain one.

**Found on the way, not fixed.** On a machine with no font, `TrueTypeExamples class >>
findDefaultFontPath` raises `OrderedCollection did not understand #source` instead of the error it
means to raise, because `ifNotEmpty:` answers the collection itself when it is empty.

## Point 4 — rules, done

- Cut `CLAUDE.md` to commands, constraints and traps. The architecture tour goes to
  `doc/ARCHITECTURE.md`.
- Bring home the six plans of this project that live in the PharoVulkan working directory, each
  reduced to a decision record.
- Rewrite comments that tell history. In `VGTiledFillKernel >> emitEntryGivenInterior:`, 24 lines
  of 33 are comment.
- 46 packages is the ceiling. Add one only by merging two others.

`doc/decisions/` holds the records. Unit numbers stay in the conformance corpus, where
they are data: `VGCairoInventory class >> planUnits` declares them.

## Point 5 — dead code and a broad handler

- No sender was found for `cachedFormDepth`, `setKernPairs:`, `releaseClassCachedState`,
  `cornerGridPositions`, `defaultFamilyPointSize:`, `toRelative:`, `verticesPerFace` and
  `overlapBackPosition`. Decide case by case: some may be public API.
- The skeleton machinery no longer describes anything: `VGNotYetImplemented`, the skeleton methods
  and views of `VGCairoObject`, the skeleton column of `VGCairoInventory` and `VGCairoSkeletonTest`.
- `VGVulkanBackend >> dispatchOf:during:` catches every `Error`, so a programming mistake reads as
  a device failure. Narrow it.

**Status.** Done.

- Deleted: `cachedFormDepth`, `setKernPairs:` with the slot only it wrote, `cornerGridPositions`,
  `verticesPerFace`, `overlapBackPosition`, and in PharoVulkan `compileShaderKernel:`.
- Kept as public API, because a comment or `doc/ARCHITECTURE.md` tells a user to send them:
  `releaseClassCachedState`, `defaultFamilyPointSize:` and `toRelative:`.
- The skeleton machinery is gone. The tests that skipped a case stopped by a skeleton no longer
  skip any: every case of both corpora is drawn, and a missing selector fails with its own error.
  Two tests of the deleted test class still held, and moved to `VGArchitectureTest` and
  `VGCairoInventoryTest`.
- `dispatchOf:during:` catches `VkError` alone. A machine with no device now keeps its reason, so it
  is not probed again on every frame.

**Found on the way, not changed.** `TTFontReader` parses the `kern` table and discards the pairs, so
no text is kerned by this reader. Six other methods of `VectorGraphics-Vulkan` catch every `Error`.

## Point 6 — coverage

`VectorGraphics-Engine` comes first, because everything draws through it. The path tests never draw
the SVG commands H, V, S, Q and T.

**Status.** Done for `VectorGraphics-Engine` and `VectorGraphics-Paths`. Measured the same way as
the baseline, except that the tests of both packages count for `VectorGraphics-Paths`, because the
drawing of its commands is tested beside the engine:

| Package | Methods | Statement nodes |
|---|---|---|
| `VectorGraphics-Engine` | 86 % | 80 % |
| `VectorGraphics-Paths` | 98 % | 98 % |

What remains in the engine is the inspector views, whose tests fail only under instrumentation, and
`geometryTransformation:`.

Drawing the commands found two defects, both corrected:

- An arc left the previous point where the arc started, so H, V and every relative command after it
  began there.
- A smooth curve reflected the control point of a curve of the other degree. SVG reflects only its
  own kind: S after Q, and T after C, start at the current point.

**Found on the way, not changed.**

- A fill closes its last subpath alone. An open subpath followed by another M leaks its winding
  count to the right edge of the drawing. Closing each one is simple for a fill; with a stroke in
  the same pass it would also draw the closing line, as it already does for the last subpath.
- `SVGPathParser` refuses a number with no digit before its point, such as `.5`, which SVG allows.
- `VectorEngineAbstract >> geometryTransformation:` does nothing and
  `PathCommand >> buildFromStream:in:` has no sender. Neither is tested.

## Point 7 — complexity

- `TTFontDescription >> formGlyphForUtf8Byte1:…` and `VectorEngineAbstract >> displayUtf8:…` both
  decode the glyph record format, with unnamed bytes (204, 128, 129, 205) and factors (0.51, 0.43,
  0.65). Extract Class: one reader of glyph records.
- `VGTiledFillEncoding` is 1007 lines with three roles. Extract the decoder first.
- `VGTiledFillRasteriser class >> supportsKindOf:` and `VGTiledFillSources` test types with
  `isKindOf:`. Replace Conditional with Polymorphism.
- `VGFrameProfile` keeps a table of about 50 keys by hand. Derive it, or hold it with a test.

Leave alone: the pixel inner loops, the long Cairo selectors and the generated
`VGAlexandriePortedExperiments`.

**Status.** Done.

- `TTGlyphRecord` reads the contour data for both callers and names its bytes and factors. The
  contour data of two fonts read back identical before and after.
- `VGTiledFillDecoder` reads a frame back, and holds the five buffer tabs of the inspector. The
  encoding keeps one-line delegations. Its code tables stay on its class side: tests send to them, and
  moving them would only add delegations.
- An entry and a paint say themselves whether the tiled rasteriser draws them: `isTiledFillEntry`,
  `isTiledFillPaint`, `tiledSourceExtent`, `writeTiledSourceInto:at:`.
- `VGFrameProfile` needed no change: `VGFrameProfileTest >>
  testEveryPackageAndTagOfThisProjectHasAStageAndNoOthers` already holds its table.

**Found on the way, not fixed.** The glyph reader divides by zero for a font with no letter M, such
as `DroidSansJapanese.ttf`.
