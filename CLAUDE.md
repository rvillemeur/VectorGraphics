# CLAUDE.md

Guidance for Claude Code in this repository: commands, constraints and traps. How the code works is
in `doc/ARCHITECTURE.md`; why it is that way is in `doc/decisions/`.

## Goal

1. Port the Cuis VectorEngine (`VectorEnginePlugin.pck.st`) to Pharo: vector rasterising in pure
   Pharo, TrueType glyphs included.
2. Stand in for the Cairo layer of Alexandrie, so that Bloc, and anything else drawing through
   `AeCanvas`, can draw through this rasteriser or through a Vulkan device.

Cairo stays faster on every scene measured, so Bloc's default renderer stays Alexandrie's. This
project is the replacement a user asks for. The figures are in
`doc/decisions/canvas-replaces-cairo.md`.

## Loading

```smalltalk
Metacello new
    baseline: 'VectorGraphics';
    repository: 'github://rvillemeur/VectorGraphics:main/src';
    onConflictUseIncoming;
    load
```

The default load is the rasteriser and the canvas; it names no class of Bloc or of Alexandrie.
Every layer above is a group: `README.md` lists them, `doc/USAGE.md` says which one each use needs.

- `fonts` changes the image as it loads: a `postLoadDoIt:` sends `VGFontEngine install`, and text is
  then drawn through this project.
- Metacello reuses a baseline already in the image. Prove a load in a fresh image.

## Running tests

There is no single suite class. A code package is covered by the test package named after it, except:

- `-Benchmarks` has its gates in `VectorGraphics-Vulkan-Tests`, because they drive the device.
- `-Conformance` is driven by the backend suites it exists for.
- `-Reflection` is exercised by `VGArchitectureTest`.
- `VectorGraphics-Tests` holds the abstract documentation gate and no concrete test.

```smalltalk
VGCairoDrawingTest suite run.
VGCairoDrawingTest run: #testAFillOutsideTheSurfaceTouchesNothing.
```

Traps:

- A suite that opens a window or drives the device through uFFI can take the image down. Commit
  first, then run that suite alone.
- `VectorGraphics-Canvas-Tests` as a whole takes about ten minutes. Run the classes the change
  touches.
- `VGFontRouteRecordingGateTest` recompiles methods of three projects. Run it alone.
- A package-level test count double-counts an abstract `TestCase` with concrete subclasses
  (`VGTiledFrameTestCase`). Ask each concrete class for `testSelectors size`.
- `VGBlocExamplesTest` and `VGVulkanExamplesTest` answer zero to `testSelectors`: they inherit their
  tests from `VGCairoExamplesTest` and override `exampleHolders`.
- `VGFontFace class >> default` caches a parse for the life of the image. Clear it after a change to
  a font parser.

`.github/workflows/tests.yml` runs the packages that need neither a device nor a window.

## Packages

- Source is `src/<PackageName>/` in Tonel, written by Iceberg. Edit through the image, commit from
  the image. A shell `git commit` detaches the image from the branch: `git add` a document, then
  commit from the image.
- **Forty-six packages is the ceiling.** Add one only by merging two others.
- `VGArchitectureTest class >> allowedDependencies` says which package may name which. This file does
  not. Add a dependency to that table and to `BaselineOfVectorGraphics` in the commit that needs it.
- Change a group or an edge of the baseline together with the test that states it.

Four facts of the table are easy to get wrong:

- The engine depends on nothing. The default group names no class of Bloc or of Alexandrie, by
  literal or by superclass.
- `VectorGraphics-Canvas-Examples` and `VectorGraphics-Canvas-Tests` name each other, because
  `VGArchitectureExamples` has the architecture gate for a subject. The baseline states one direction,
  since a cycle has no load order. It is the only cycle allowed.
- The canvas tests and the conformance corpus name Alexandrie on purpose: comparing with live Cairo
  needs it.
- Only the Vulkan family may name a PharoVulkan class. `VGBackendSelectionTest` holds that rule, not
  `allowedDependencies`.

## Working rules

- Write the failing test first, for a feature and for a bug. Run the critics on what changed.
- A domain object a reader inspects also gets a class-side `<sampleInstance>` example, in the
  matching `-Examples` package, and an `<inspectorPresentationOrder:title:>` view. An internal helper
  gets neither.
- An example takes no argument, rebuilds its object on every call and asserts nothing. It is named
  `open…` when it opens a window.
- A view never mutates the inspected object, and asks the real predicate rather than restating it.
- `VGCairoExamplesTest` holds every example holder and view to that shape.
- A comment states a present fact: no unit number, plan section or dated measurement.
- A finished plan becomes a one-page record in `doc/decisions/`.
- No hand-written count in a document unless a test checks it.

## Porting from Cuis

- Cuis `ShortPointArray` is `Int16PointArray` here, over `DoubleByteArray`.
- Cuis `AffineTransformation`, `PreferenceSet` and `DirectoryEntry` have no counterpart: do not port
  code that needs them.
- `VectorCanvas` inherits from `Object` and depends on nothing of Morphic. The Bloc path does not go
  through it.
- `TrueTypeFont` inherits from Pharo's `AbstractFont`; its metrics methods must match that protocol.

## Fonts for the tests

`resources/fonts/` carries the font fixtures, with their licences and a `README.md` for provenance.
Reach them only through `TrueTypeExamples class >> repositoryFontPathNamed:`, which answers nil in an
image loaded by Metacello.

## Documents

| File | Holds |
|---|---|
| `README.md` | Every package and every group |
| `doc/USAGE.md` | The three levels of use, and the experiment corpus |
| `doc/ARCHITECTURE.md` | How the packages work inside |
| `doc/decisions/` | What was decided, why, and what was refused |
| `doc/REVIEW-2-PLAN.md` | The live plan |
