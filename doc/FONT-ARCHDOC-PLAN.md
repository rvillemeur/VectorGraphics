# Documenting the Bloc font-engine replacement

This is the decided plan, settled in the design interview of 25 November 2026. It supersedes the
first draft of this document, which proposed one library and a static view of the route.

The subject is the route by which text in a Bloc window is drawn by our own code instead of by
FreeType and Cairo's toy font API: `VGFontEngine install` and everything it puts in the way of a
glyph. The code works and every class carries a comment, yet the project reads as obscure, because
nothing in it shows *which object holds which* and *what happens in what order*. Those two
questions get one artefact each, and both artefacts are generated from the code rather than written
beside it.

## 1. The route

| Package | Classes | Part in the route |
|---|---|---|
| `VectorGraphics-Canvas-Fonts` | 12 | The font objects proper: face, scaled font, options, glyph, atlas, mask, extents. |
| `VectorGraphics-TrueType` | 47 | Reads an sfnt file: tables, character map, glyph outlines, CFF charstrings, the catalogue of installed families. |
| `VectorGraphics-Bloc-Text` | 8 | The Bloc and Alexandrie side: canvas, renderer, offscreen, text context, the Cairo adapter, the font manager. |
| `VectorGraphics-Bloc-FontEngine` | 1 | `VGFontEngine`, which writes the two image slots and takes them back. |

`VGFontEngine install` writes exactly two slots: `AeFontManager globalInstance`, which becomes a
`VGFontManager` reading the machine's fonts through our own sfnt reader and no FreeType at all, and
`BlHostRenderer class >> preferableClass`, which becomes `VGAeRenderer`, whose canvas builds a
`VGAeTextContext` that asks the posed font for its `VGAeTextFont` adapter instead of marshalling a
`cairo_scaled_font_t`.

## 2. What already exists, and what is missing

Already in the image: a class comment on every class of the route; 15 `<sampleInstance>` examples in
`VectorGraphics-Bloc-Text-Examples` over four holder classes, among them
`managerReadyToDrawDefaultText` and `textFontWithAWarmCairoMaskAtlas`; inspector views on
`VGFontEngine class`, `VGScaledFont`, `VGFontManager`, `VGAeTextFont`, `VGFontFace` and
`VGGlyphAtlas`; and package-level layering already enforced by the 77 tests of
`VGArchitectureTest`, whose `allowedDependencies` table states what may reach what.

Missing, and therefore the whole of this plan: not one relation is declared, so no diagram can be
generated and nothing fails when a holding stops being true; there is no view of a live object's
graph; there is no artefact at all that shows the order of the hand-offs; and the two Bloc packages
have no manifest.

## 3. Decisions

1. **ArchDoc** — structure — is its own checkout at
   `/home/me/workspace/iceberg/rvillemeur/ArchDoc`, registered in Iceberg, no remote for now.
2. **AlgoTrace** — order — is a second checkout on the same terms.
3. The generated views live **in VectorGraphics**, in a new package `VectorGraphics-Documentation`,
   and the project's own agreement is extended in the same commit that adds it.
4. The renderer is **Roassal**, in `ArchDoc-Roassal`, shown through `aBuilder newRoassal`.
5. A relation is declared by a **pragma on the accessor** that reads the instance variable. For a
   class that deliberately exposes no accessor — only `VGFontFace`, which hides `glyphSource`,
   `metadata` and `outlines` behind `familyName`, `styleName` and `outlineOfGlyphAt:` — the
   declarations go in a **class-side `archRelations` table**. No instance variable is given a new
   public accessor for the sake of documentation.
6. A lazily built holding is declared with its own kind, `<archCache: #one to: #Target>`, and drawn
   in a distinct edge style. The five are `VGScaledFont >> fontExtents`, `>> outlines`,
   `>> aeTextFont`, `VGFontFace >> outlines` and `VGAeTextFont >> cairoMaskAtlas`.
7. `VectorGraphics-TrueType` is documented **whole**, 46 classes, with its own diagram, leaning on
   the `ManifestVectorGraphicsTrueType` that already exists.
8. The order of the hand-offs is **traced from a real run**. The trace is captured by **MetaLink**
   from the documentation package, on a declared list of methods, uninstalled in an `ensure:` block.
   No production method is instrumented, and the recording therefore crosses into `Bloc` and
   `Alexandrie`, which the standing rules forbid us to edit. The recorded trace is kept as a
   fixture, so a reader never instruments anything.
9. The enforcement tests live in a new package `VectorGraphics-Documentation-Tests`, in
   `VGFontArchitectureTest`. `VGArchitectureTest` gains only the dependency rows and the new project
   names; package layering stays its subject, object-level holdings become the new class's.
10. The architecture itself is written in the **manifest class comments**, in Microdown, in the
    image. `doc/ARCHITECTURE.md` and `README.md` get pointers of a few lines, never a second copy.
11. The work is cut into **slices**, each judged before the next starts. Three were built: the
    declarations, the manifests and the pointers, and then the recorded order of the route, which
    was cut out of slice two when that slice was agreed because it records a live run rather than
    reading declarations.

## 4. The two libraries

### ArchDoc

| Package | Holds |
|---|---|
| `ArchDoc-Core` | `ArchDocRelation`, `ArchDocEdge`, `ArchDocGraph`, `ArchDocModel`, `ArchDocObjectGraph`, `ArchDocChecker`, `ArchDocDependencies`. No UI dependency. |
| `ArchDoc-Roassal` | The class-diagram and object-graph renderers. |
| `ArchDoc-Examples` | One `<sampleInstance>` example per class. |
| `ArchDoc-Tests` | The suite. |

`ArchDocModel` reads the declarations of a package — pragmas and class-side tables alike — and
infers the undeclared edges from static references, so the diagram distinguishes a declared holding
from a mere use. `ArchDocChecker` answers `unresolvedRelations`, `missingOpposites`,
`sampleInstanceViolations` and `forbiddenDependencies`; an architecture test is a test over those
four answers.

### AlgoTrace

| Package | Holds |
|---|---|
| `AlgoTrace-Core` | `AlgoTrace`, `AlgoStep`, `AlgoPhase`, the null and recording tracers, and `AlgoMetaLinkRecorder`. No UI dependency. |
| `AlgoTrace-Inspector` | The Spec views on a trace and on a step. |
| `AlgoTrace-Examples` | One `<sampleInstance>` example per class. |
| `AlgoTrace-Tests` | The suite. |

`AlgoMetaLinkRecorder` is the addition the algorithm-explainer skill does not describe: it takes a
list of methods, installs a `MetaLink` on each that records a step into the current trace, runs a
block, and removes every link in an `ensure:`, whether the block answered or raised.

## 5. The relations of slice one

Twelve classes of `VectorGraphics-Canvas-Fonts`, seventeen declarations. *Certain* means the class
comment or the code states the holding outright; *external* means the target is not ours.

| Holder | Accessor | Kind | Target | Note |
|---|---|---|---|---|
| `VGScaledFont` | `fontFace` | one | `VGFontFace` | certain |
| `VGScaledFont` | `options` | one | `VGFontOptions` | certain |
| `VGScaledFont` | `atlas` | one | `VGGlyphAtlas` | certain |
| `VGScaledFont` | `fontExtents` | cache one | `VGFontExtents` | memoised, immutable font |
| `VGScaledFont` | `outlines` | cache many | `VGGlyphOutline` | per-glyph cache |
| `VGScaledFont` | `aeTextFont` | cache one | `VGAeTextFont` | lazy adapter, opposite `scaledFont` |
| `VGFontOptions` | `antialias` | one | `VGCairoAntialias` | certain |
| `VGFontOptions` | `hintStyle` | one | `VGCairoHintStyle` | certain |
| `VGFontOptions` | `hintMetrics` | one | `VGCairoHintMetrics` | certain |
| `VGFontOptions` | `subpixelOrder` | one | `VGCairoSubpixelOrder` | certain |
| `VGGlyphAtlas` | `masks` | many | `VGGlyphMask` | certain |
| `VGGlyphMask` | `surface` | one | `AeCairoImageSurface` | certain, external |
| `VGFontFace` | `glyphSource` | one | `TTGlyphSource` | class-side table, no accessor |
| `VGFontFace` | `metadata` | one | `TTFontMetadata` | class-side table, no accessor |
| `VGFontFace` | `outlines` | cache many | `VGGlyphOutline` | class-side table, no accessor |
| `VGFontFace class` | `defaultFace` | cache one | `VGFontFace` | lazily built, kept for the session |
| `VGAeTextFont` | `cairoMaskAtlas` | cache one | `VGGlyphAtlas` | the *second* atlas; Cairo's masks are not ours |

Two rows of the first draft were wrong and are corrected here: `cairoMaskAtlas` holds one
`VGGlyphAtlas`, not a collection of masks, and `VGGlyphOutline >> contours` holds plain arrays of
points, no class of ours, so it is not a relation at all.

Value objects are not relations: `fontMatrix`, `userToDeviceMatrix`, and the numbers inside
`VGFontExtents`, `VGTextExtents` and `VGGlyph`.

### What unit 1.7 found when the declarations were written

Five of the seventeen rows were not relations, and the live objects said so:

- `VGScaledFont >> outlines` caches arrays of points, not `VGGlyphOutline` instances; the outline
  objects belong to `VGFontFace`, and the scaled font keeps the transformed contours.
- the four rows of `VGFontOptions` name symbols. `VGCairoAntialias` and its three siblings are
  namespaces of constants with no instance side at all, and the slots hold the symbol a constant
  answers, so these are value holdings like `fontMatrix`.

Two more rows were corrected against the objects: `VGGlyphAtlas >> masks` is a cache of many, not a
structural holding, because the answer for a glyph that inks nothing is `nil`, remembered so a space
is looked at once and never again; and `VGGlyphMask >> surface` holds a `VGCairoImageSurface`, this
package's own surface class, not Alexandrie's `AeCairoImageSurface`.

One row was added: `VGAeTextFont >> scaledFont`, the reciprocal of `aeTextFont`, without which the
checker reports a declaration whose opposite nothing states.

That makes thirteen declarations, which the checker now reads with nothing to say about them, except
one finding that is a real defect of the examples rather than of the declarations:
`VGScaledFontExamples >> fontFaceOfAnOpenTypeFont` raises `Error: the font has no CFF table` in this
container, because the system font it picks has no CFF table. It is pinned in unit 1.9.

ArchDoc gained three things it needed to state the real architecture, each with its own test:

- `archClassRelations`, a class-side table for what a class object itself holds, since
  `VGFontFace class >> defaultFace` keeps the bundled face for the life of the image;
- `archCache:to:opposite:`, so a lazily built adapter can name the role it is reached back under;
- a `brokenExample` finding, so an example that cannot run is reported rather than stopping the
  reading of the package.

## 6. Slice one, unit by unit

Every unit obeys the cycle: failing test, smallest code that passes, refactor with the suite green,
a class-side `<sampleInstance>` example in the sibling `-Examples` package, an
`inspection<Name>: aBuilder` view, then `run_critics` on what changed. A unit is not done until all
five artefacts exist and critics are clean.

- **Unit 1.0 — the checkouts.** `git init` both repos, write `.project` and `.properties`, register
  both in Iceberg. *Done.*
- **Unit 1.1 — `ArchDocRelation`.** Parse one accessor pragma into a relation that answers its role,
  its target symbol, its multiplicity and whether it is a cache. First failing test:
  `ArchDocRelationTest >> testOneRelationReadsItsRoleAndTargetFromAnAccessorPragma`.
- **Unit 1.2 — `ArchDocModel`.** Collect the relations of a package from pragmas and from class-side
  `archRelations` tables; answer the inferred uses from static references; answer an `ArchDocGraph`
  of nodes and edges.
- **Unit 1.3 — `ArchDocChecker`.** The four answers, each with a test that constructs a broken
  declaration and sees it reported.
- **Unit 1.4 — `ArchDocObjectGraph`.** Walk a live instance through its declared relations by slot
  reflection, not by sending accessors, so a class that hides an instance variable is still read.
  Bound in depth and in node count, and it must never force a lazy holding: an unbuilt cache reads
  as absent, not as an error.
- **Unit 1.5 — `ArchDoc-Roassal`.** The class diagram of a package and the graph of an object.
  Declared edges solid, caches dashed, inferred uses faint.
- **Unit 1.6 — `BaselineOfArchDoc`** and a load proof from the local checkout into a fresh image.
- **Unit 1.7 — the declarations** of the seventeen rows above, in VectorGraphics.
- **Unit 1.8 — `VectorGraphics-Documentation`**: an *Architecture* tab on `Package` and an *Object
  graph* tab on `VGScaledFont`.
- **Unit 1.9 — `VGFontArchitectureTest`** in `VectorGraphics-Documentation-Tests`: every declaration
  resolves, every opposite is reciprocal, every sample instance's actual holdings agree with its
  declarations.
- **Unit 1.10 — the agreement edits**, in one commit: two `allowedDependencies` rows, two packages
  and a `documentation` group in `BaselineOfVectorGraphics`, and `'ArchDoc'` and `'Roassal'` added
  to the list `testTheBaselineNamesOnlyBlocMuTalkAndPharoVulkanAsExternalProjects` asserts — a test
  whose name then changes to say what it now asserts.

Then stop, open the two tabs, and judge whether the picture answers the question.

## 7. Slice two, once slice one is judged

- Relations on the eight classes of `VectorGraphics-Bloc-Text` and the whole of
  `VectorGraphics-TrueType`, with a diagram for each package. *Done* — the Bloc side in one commit,
  the reader one commit per tag, Reading, Glyphs, Fonts and CFF.
- `ManifestVectorGraphicsBlocText` and `ManifestVectorGraphicsBlocFontEngine`, their class comments
  holding the architecture of the route in Microdown, plus `archDocEntryPoints` and
  `archDocForbiddenDependencies` on the manifest of `VectorGraphics-Canvas-Fonts`. *Done, except
  the forbidden dependencies*, which were cut from the slice when it was agreed: the dependency
  table in `VGArchitectureTest class >> allowedDependencies` already states every edge of this
  project and enforces it, so declaring the same rule a second time on a manifest buys a reader
  nothing and gives the two statements room to disagree. The entry points went on all four
  manifests of the route rather than on Canvas-Fonts alone, since a reader asks the same question
  of every package and silence reads as an oversight.
- AlgoTrace, `AlgoMetaLinkRecorder`, the declared route list, the recorded trace fixture, and the
  *Route* tab that shows the hand-offs in order — extending the `inspectorRoute:` view that
  `VGFontEngine class` already carries. *Deferred by agreement*, as its own slice: it is a
  recorder of a live run rather than a reading of declarations, and the declarations were worth
  judging first.
- The pointers in `doc/ARCHITECTURE.md`, which today states that the canvas layer is deliberately
  not described there, and in `README.md` beside the `load: 'fonts'` recipe. *Done* — section 14 of
  the first and a *Reading the font route* section in the second, plus the rows the packages and
  groups tables of `README.md` were missing.

Three facts the slice turned up, each worth its own decision:

- `VGAeTextContext >> ownTextFont` is declared a cache, by this project's reading of the word: a
  holding whose absence in a live object means nothing. It is nil for the whole life of a context
  that a real Alexandrie font is posed on, and that route never reads it.
- `VectorGraphics-Documentation-Examples` was walking a live `VGFontManager`, which is an edge to
  `VectorGraphics-Bloc-Text` that neither the dependency table nor the baseline granted. Both now
  state it, and the baseline requires the package for the documentation itself as well, because the
  *Object graph* tab is an extension installed on that class and an extension of an absent class is
  dropped at load.
- The one `.otf` installed on this machine, `Cantarell-VF.otf`, holds a `CFF2` table and no `CFF `
  one. Every OpenType failure of the suite is that: `VGScaledFontExamples class >>
  fontFaceOfAnOpenTypeFont`, `TrueTypeExamples class >> cffGlyphSource`, three failures and five
  errors in `VectorGraphics-TrueType-Tests` and one error in `VectorGraphics-Canvas-Fonts-Tests`.
  Reading `CFF2`, or testing OpenType against a font the project carries, is the next decision on
  the reader and not part of this documentation work.

## 8. Slice three, the order of the hand-offs

Decision 8 built, once slice two was judged. Seven decisions were taken before a line was written,
and each is stated here with the artefact that holds it.

- **The whole AlgoTrace library**, as section 4 describes it: `AlgoTrace-Core`,
  `AlgoTrace-Inspector`, `AlgoTrace-Examples` and `AlgoTrace-Tests`, in its own checkout at
  `/home/me/workspace/iceberg/rvillemeur/AlgoTrace`. No `AlgoTrace-Bloc` and no player: the
  inspector is the player, and a Bloc player is a second renderer of a picture the tables already
  draw.
- **The recorded run** is `VGAeRendererExamples spaceWithTextDrawnIntoAPixelBuffer`, headless and
  the whole route: a real Bloc space of text drawn into a pixel buffer through this project's
  engine, which crosses every layer from the font manager to the renderer.
- **The trace is kept as literal rows** in `VGFontRouteRecording class >> recordedRoute`, forty-nine
  of them, each the order, the depth and the selector. No receiver `printString` is kept: a
  printString is a picture of an object at a moment, and a fixture of printStrings goes stale
  without the route having changed at all.
- **Sixteen declared hand-off crossings**, one per layer, in
  `VGFontRouteRecording class >> declaredHandOffs`: a class name, a selector and the note saying
  what the crossing is for. The class is a name and not a compiled method because installing a
  meta-link recompiles the method it is installed on, and the note is kept once per method rather
  than once per row, since the same method is crossed once per glyph and a note repeated twelve
  times is a note that can disagree with itself. `declaredHandOffPairs`, `handOffNotes` and
  `declarationOfHandOff:` are derived from that one list; the review of section 16 says why.
- **A new *Hand-offs* tab** on `VGFontEngine class`, beside the *Route* tab, which keeps its five
  installation rows unchanged. The *Route* tab states what installing poses; the new one states the
  order a run really went in. `VGFontHandOff` carries a row, so the tab reads
  `each indentedSelector` and `each note` rather than indexing a three-element array.
- **Three gates**, in `VGFontRouteRecordingGateTest`: the route recorded again now equals the
  fixture, row for row; not one instrumented method is left linked when the run is over; and the
  frame drawn with the links on is the frame drawn without them, pixel for pixel, with the ink
  stated first so two blank frames cannot make the comparison pass. The class is run on its own —
  about 150 ms a test, but it recompiles methods of three projects, so it wants the image to
  itself, and a clean checkout before it runs.
- **AlgoTrace is pinned local**, `gitlocal:///home/me/workspace/iceberg/rvillemeur/AlgoTrace/src`,
  until this slice is judged. Nothing was created on GitHub, so the `documentation` group loads on
  the author's machine alone for now, which `README.md` says in the group table.
  *Superseded on 2026-11-29*: the slice was judged and kept, the library is published at
  `https://github.com/rvillemeur/AlgoTrace`, and the pin is now
  `github://rvillemeur/AlgoTrace:main/src`, on a branch for the same reason as ArchDoc. The
  `documentation` group loads on any machine, and
  `VGArchitectureTest >> testEveryExternalProjectIsPinnedWhereThisProjectMeansIt` holds the pin to
  that.

Two things the slice turned up.

- `VGFontEngine class >> inspectorRouteContext:` asked `self includesSelector: #install`, which a
  class answers about its instance side, so the *Route* tab had never been offered to any reader
  since it was written. A failing test came first, then `self class includesSelector: #install` in
  both gates. A view's gate is code like any other and wants a test of its own: nothing else fails
  when a tab silently stops being offered.
- Most of what was planned as a unit of its own, the agreement edits, landed in the commit that
  first needed them, because this project's rule is that a dependency is stated in the table and in
  the baseline in the commit that introduces it. The documentation package gained an edge to
  `VectorGraphics-Bloc-FontEngine`, and its test package gained one to
  `VectorGraphics-Bloc-Text-Examples`, since the gate has to drive the very run the fixture was
  taken from.

## 9. Out of scope

PharoVulkan, which is the next subject and gets the same treatment once this one is proved;
`ArchDoc-Bloc`, since `aBuilder newRoassal` serves; any change to the font code itself, which has no
bug behind it; and the Morphic font route, `TrueTypeFont` and `TTFontDescription`, which the Bloc
route never reaches.

## 10. Commit discipline

Each unit is committed from the image through Iceberg at its green step. Documents outside `src/`
are committed from the host shell *before* any image commit, because an image commit sweeps every
untracked file in the checkout.

## 11. The font this repository carries, and the one it does not

Two of the examples of the font route read a font that was neither in this repository nor certain to
be installed on the machine running them. Both files have since landed.

Carried, since 2026-12-20:

- `resources/fonts/DroidSansJapanese.ttf`, a font whose character map is of format 12, for
  `TTCmapTableParser`. It is Apache 2.0, so `resources/fonts/LICENSE-Apache-2.0.txt` travels
  beside it, and `resources/fonts/README.md` records the version, the copyright, the digest, why
  this font rather than another, and what reads it.

Carried, since 2026-12-21:

- `resources/fonts/SourceSerif4-Regular.otf`, whose outlines are Type 2 charstrings in a `CFF `
  table, for the twelve `TTCff…` classes and for the OpenType gates of the reader and of the
  metadata reader. It is SIL Open Font License 1.1, so `resources/fonts/LICENSE-OFL-1.1-SourceSerif.txt`
  travels beside it, and `resources/fonts/README.md` records the version, the copyright, the digest,
  why this font rather than another, and what reads it. The extension was never the rule: the one
  `.otf` installed on the machine this was written on, `Cantarell-VF.otf`, holds a `CFF2` table and
  no `CFF ` one, and `CFF2` is a different format this reader does not read.

How each absence is stated, in one place each:

- `TrueTypeExamples class >> openTypeFontPath` answers the carried `.otf` wherever a checkout is,
  and otherwise asks the machine for a `.otf` *holding a `CFF ` table*, by reading the table
  directory of each candidate. It answers nil only when neither is reachable.
- `TrueTypeExamples class >> repositoryFontPathNamed:` asks the other question: the file of that
  name in `resources/fonts` of the checkout, found through `IceRepository registry` and never
  through a path written in the source. It answers nil in an image that loaded this project from
  Metacello, which is why carrying a font does not make the example unconditional.
- An example that may answer nil carries `<needsAFixtureThisImageMayLack: '<what is missing>'>`
  beside its `<sampleInstance>`. The example gates read that pragma and tolerate nil for those
  methods alone; every other example still has to answer an object, twice, rebuilt. A pragma
  crosses no package edge, which is why the mechanism is a pragma: the three marked examples sit in
  packages that may not name each other, nor the test packages that gate them.
- `TTReachableFonts class >> noCffFontReachableReason` holds the one sentence a gate skips with,
  which now names both ways of reaching such a font: an image with no checkout carrying
  `SourceSerif4-Regular.otf` and no installed font holding a `CFF ` table. The class was called
  `TTInstalledFonts` while the machine was the only source; it answers what this *image* can reach,
  and so do the two tests that were named for an installed font.
- `VGFontArchitectureTest` pins nothing any more. It states that no example of the route raises and
  that the marked example says which fixture it needs; the four whitelist methods it used to carry
  are gone.

What carrying the font bought, and what it could not. The format 12 example answers a map wherever
a checkout is, instead of only on a machine with a Japanese font installed, and
`TTFontParserTest >> testTheCarriedFormatTwelveFontMapsItsCodePoints` reads the file through
`TTFontReader` and `TTCmapTableParser`: 65440 entries, 6619 of them mapped, U+3042 to glyph 26, and
U+0041 to nothing, since the font holds no Latin. The two tests beside it build a format 12 subtable
by hand, which states what the parser does with that shape; the new one states that the shape
occurs. What this section promised and could not deliver is the pragma coming off: a Metacello load
puts no file of the repository in the image, so the example stays nil-tolerant and the test skips
there with `'There is no checkout of VectorGraphics in this image'`. The pragma was renamed to say
that — `needsAFixtureThisImageMayLack:`, because what an image may lack is a checkout and not only
an installed font. A checkout that has lost the file fails the test rather than skipping, which is
what keeps a carried font carried.

### What the second carried font bought, 2026-12-21

`SourceSerif4-Regular.otf` was chosen by reading the table directory of each candidate before
anything was carried: release 4.005R of Adobe's Source Serif, static instance of the text optical
size, 241392 bytes, `OTTO` with a `CFF ` table and neither `glyf` nor `CFF2`. The reader reads it
whole — 1464 glyphs, and the outline of glyph 5 has two contours — which
`TTCffGlyphSourceTest >> testTheCarriedOpenTypeFontReadsItsCharstrings` now pins.

Three gates that used to skip on a machine with no such font installed run wherever a checkout is:
`TTFontReaderTest >> testAnOpenTypeFontThisImageReachesIsReadIntoADescription`,
`TTFontMetadataReaderTest >> testAnOpenTypeFontThisImageReachesIsNamedAndNotRejected` and
`VGCairoTextTest >> testAnOpenTypeFontThisImageReachesDrawsItsGlyphs`.

The third needed a decision. The scaled-font layer of the canvas asked the question itself, in
`VGScaledFontExamples class >> openTypeFontFile`, by scanning the machine, so it read a machine font
while the reader read the carried one, and on a machine whose `.otf` files are all `CFF2` it read
nothing at all. The two answers were a second copy of the checkout lookup, which is the one thing
`repositoryFontPathNamed:` exists to prevent, or an edge from
`VectorGraphics-Canvas-Fonts-Examples` to `VectorGraphics-TrueType-Examples`. The edge was chosen:
`VGScaledFontExamples class >> openTypeFontFile` now sends `openTypeFontPath` and keeps only the
question of its own layer, whether a face is built from the file, and an examples package naming
another is the shape `VectorGraphics-Bloc-Text-Examples` already has. The edge to
`VectorGraphics-TrueType` came off the same entry in exchange, because the catalogue is no longer
named there: `VGArchitectureTest >> testEveryAllowedDependencyIsOneThePackageReallyMakes` said so.
The red test that asked for all of it is
`VGCairoTextTest >> testTheOpenTypeFontOfThisLayerIsTheOneTheReaderReaches`, which holds the two
halves of the font route to the same file.

The pragma still cannot come off either example: a Metacello load puts no file of the repository in
the image, so `cffGlyphSource` stays nil-tolerant, and its reason now names the carried file as well
as the installed fallback.

### Why one side answers nil and the other raises

A machine with no font holding a `CFF ` table is ordinary: that side answers nil behind the pragma,
and the reader of the example sees the sentence saying what to install.
A machine with no `.ttf` at all is not ordinary — it draws no text anywhere, through this project or
through any other.
`TextDrawingExamples class >> defaultFontDescription` therefore raises and says so, because an
example answering nil there would hand the reader an empty `Form` and no reason for it.

### Where a font directory may be named

Only `TTFontCatalogue class >> defaultFontDirectories` states where a platform keeps its fonts, and
`TTFontCatalogue class >> firstFontFileSuchThat:` is what every scan of the project asks.
The rule is held by `VGArchitectureTest >>
testOnlyTheFontCatalogueNamesAPlatformFontDirectory`, which reads the string literals of every
method of the project, blocks at any depth included, and fails on an absolute path naming a font or
a directory of fonts anywhere else.
Two defects came from scans of their own: a path under one developer's home directory in the text
glue, and `/usr/share/fonts` in the scaled-font examples, which showed nothing on macOS and on
Windows.
## 12. The character map became an object

Decided and built on 2026-12-20, after the format 12 example was read and found illegible: the
example answered a bare `Array` of 65440 slots, and an array of numbers says nothing about what it
is. `TTCmapTableParser >> process` now answers a `VGCharacterMap`, in the `Reading` tag of
`VectorGraphics-TrueType`, which owns the mapping and the three facts of the subtable it came from —
the format word, the platform and the encoding — and is never changed afterwards.

What the object settles, which nothing settled before:

- The `+ 1` that turns a code point into a slot was written in three places, one of them with a
  bounds check of its own. It is written once, in `glyphIdAt:`, which answers glyph zero for a code
  point outside the reach of the map rather than raising on the caller. The three callers —
  `TTFontReader >> codePointsToMapIn:`, `TTFontParser class >>
  selectGlyphFor:from:glyphs:unknownGlyph:` and `VGFontFace >> glyphIndexForCodePoint:` — ask the
  map instead.
- The coverage has names: `mappedCodePoints`, `mappedCount`, `lowestMappedCodePoint`,
  `highestMappedCodePoint`, `mapsCodePoint:`, and `runs`, which reads the mapping back as the
  contiguous stretches a format 12 subtable stores. The carried Japanese font covers 6619 code
  points in 4040 runs.
- `reachesBeyondTheBasicMultilingualPlane` answers from the code points the font really covers, not
  from the format word, so a format 12 subtable covering Latin alone does not claim the reach.
- `formatName`, `platformName` and `encodingName` ask `TTCmapTableParser` for its own constants, so
  a word here cannot name a format the parser does not read.
- Two inspector tabs make the example legible: `inspectorSummary:`, the two-column fact table over
  `summaryFacts`, and `inspectorRuns:`, one row per run. The parser keeps its own `Subtables` tab,
  whose comment had omitted format 12 since that format was read and now names it.

`VGCharacterMapTest`, twelve tests over maps built from slots written by hand, holds the arithmetic,
the bounds, the coverage of a map that covers nothing, the run splitting, the names and the printed
line. The real font in format 12 stays with `TTFontParserTest`, which now asks the object rather
than indexing an array.

### The design review of 2026-12-21, and what it changed

The feature was reviewed once its tests were green, as the cycle asks. Five findings were accepted
and each was answered by one refactoring, committed at its own green step.

- The subtable directory of a `cmap` table was walked in two places, by `TTCmapTableParser >>
  process` and by `>> subtableDescriptions`, each with its own `skip: 2` and its own loop over the
  count. `>> subtableDirectoryDo:` now holds that layout alone and yields the platform, the
  encoding and the offset of each subtable; both callers read it, and neither names a byte offset.
- A subtable was carried as an `Array` of three in one method and of four in the other, read by
  index. In `process` each preference rank now holds the read it would make, as a block, so no
  caller unpacks a position.
- `formatName`, `platformName` and `encodingName` were three cascades of equality tests. The
  parser answers them from three class-side tables, `formatNames`, `platformNames` and
  `encodingNames`, and `TTFontParserTest` states that each table's keys are the parser's own
  constants, so a name cannot outlive the format it names.
- A run was an `Array` of three numbers, read by index in four inspector columns and in one test
  literal. `VGCharacterMapRun` carries one, in the same `Reading` tag, and answers `from`, `to`,
  `glyphIdOfFirst`, `glyphIdOfLast`, `codePoints`, `codePointCount` and its own `summaryFacts`,
  with a *Run* tab of its own. The widest run of the carried Japanese font is the katakana U+30A1
  to U+30F6, 86 code points on glyphs 112 to 197, which
  `TrueTypeExamples class >> longestRunOfAFormatTwelveFont` answers.
- `mappedCodePoints`, `mappedCount`, `lowestMappedCodePoint` and `highestMappedCodePoint` each
  scanned the slots again, saying in four loops what `runs` already says. They now read out of the
  runs, and `runs` is the one scan of the mapping.

Declined, with the reason stated so the question is not reopened without a new one: moving
`TTFontParser class >> selectGlyphFor:from:glyphs:unknownGlyph:` onto the map, which needs a glyph
table this reader does not have as an object; the formatting of `summaryFacts`, which is
deliberately the shape every fact table of these projects uses; and the two critics of
`>> parseFormatFour`, its length and its cyclomatic complexity, which predate this feature and are
its own task.

One test changed in the whole review, and only in what it compares:
`testARunEndsWhereTheCodePointsOrTheGlyphsStopFollowingOneAnother` now compares
`VGCharacterMapRun` objects rather than Arrays of three. `VGCharacterMapTest` holds twelve tests,
and the reader's suite 355.

## 13. The second review of 2026-12-21, after the carried `.otf`

The font-fixture work of section 11 was reviewed the same way once its tests were green. Five points
were diagnosed, two were taken, and three were declined under the rule of three. The declined ones
are written down so the question is not reopened without a new reason.

### What was taken

- **One story, told in one place.** The three facts of the OpenType fixture — the carried file comes
  first, a Metacello image falls back on a scan of the machine, and a `.otf` holding `CFF2` is
  refused — were written out in seven comments and in `resources/fonts/README.md`. Six of the seven
  were on methods that only delegate, so a retelling could drift from the method that decides.
  `TrueTypeExamples class >> openTypeFontPath` keeps the whole story, because it is the decision, and
  each of the others now names it in a line and says only what is its own: `TTReachableFonts`, that
  a gate needs a font of Type 2 charstrings and skips without one; `VGScaledFontExamples`, that it
  also asks whether a face is built, which is the question `CFF2` answers no to; the two test
  fixtures, which door they go through. Comments only, no behaviour.
- **A format 4 segment became an object.** `TTCmapTableParser` read the segments of a format 4
  subtable into `Array`s of four slots and then asked them for `segment first`, `segment second`,
  `segment third` and `segment last` — the start code, the end code, the delta and the range offset,
  named nowhere. `TTCmapFormatFourSegment`, in the `Reading` tag, holds the four under their own
  names and answers `codePoints`, `codePointCount` and `mapsByDeltaAlone`, which is the one question
  the glyph arithmetic asks and is a range offset of zero.

  Two things followed from the object that the diagnosis had not asked for. The glyph array base no
  longer travels as a keyword through three methods: `readFormatFourGlyphArrayPositionsInto:`
  computes it from the slot the offset was read from, `glyphPositionOf:` does the
  two-bytes-per-code-point arithmetic on the segment, and `parseFormatFour` is two sends. And the
  two critics this section's first review declined — the length and the cyclomatic complexity of
  `parseFormatFour`, left then as "its own task" — are gone, with `run_critics` clean on the parser.

  The parse throws the segments away, so `formatFourSegments` and `formatFourSegmentsAt:` are how a
  reader sees them; the first walks the subtable directory, answers no segment for a table carrying
  none, and leaves the parser where it was.
  `TrueTypeExamples class >> widestFormatFourSegmentOfATrueTypeFont` and
  `TTCmapFormatFourSegment >> inspectorSegment:` are the example and the view of the new class, both
  under test. The two characterisation tests of the format, which pin the bytes of a subtable
  mapping by delta and of one mapping through a glyph array, passed unchanged throughout.

### The defect the review turned up

`VGCharacterMapRun >> summaryFacts` labelled a code point with `printStringBase: 16 nDigits: 4`,
whose answer is **cut** to the digits asked for rather than padded to them. U+1F600 therefore read as
`U+F600`, and the format 12 map — the one format of this reader that reaches above the Basic
Multilingual Plane — is exactly where such a code point comes from. The label is now
`VGCharacterMap class >> codePointLabelOf:`, which pads to four digits and gives a longer code point
the digits it needs; the run and the segment both use it. The failing test was written before the
method, which is how the cut was seen at all: the old suite had never shown an astral code point to
a reader.

### Declined, and why

- **`openTypeFontPath` answers a `String` while the doors around it answer a `FileReference`.** The
  `…Path` selectors of `TrueTypeExamples class` all answer strings, and after the comment cut two
  conversions are left, one per side of the route. Changing the family is wider than the gain.
- **`repositoryFontPathNamed:` followed by an existence check, in five senders.** The two shapes are
  deliberate: an example answers nil for either, while a test skips for "no checkout" and fails for
  "the checkout has lost the file". Folding the existence check into the lookup would destroy that
  distinction.
- **Extracting the fixture locator out of `TrueTypeExamples class`.** The class does carry two
  responsibilities, the examples and the project's font-fixture locator, but the locator has two
  clients outside its own package. Wait for a third, then move it whole.

`VectorGraphics-TrueType-Tests` 371, `VGArchitectureTest` 79, `VectorGraphics-Text-Tests` 23,
`VectorGraphics-Canvas-Fonts-Tests` 48. The package holds 47 classes and the whole suite 1353 tests
over 113 concrete classes.

### The mutation analysis of the three classes, and the trap in it

MuTalk was run over `TTCmapFormatFourSegment` and `VGCharacterMap` against `TTFontParserTest` and
`VGCharacterMapTest`. The honest figure is **74, over 723 mutants, with 182 alive and no test
excluded**. Of the survivors, 143 are in the three inspector views and 19 in `summaryFacts`, which
is the prose of a tab rather than behaviour; of the 20 left, two were real and are now pinned:

- `VGCharacterMap class >> codePointLabelOf:` survived `digits size < 3`, because no test labelled a
  code point of three digits — the one case where the padding does work on both sides of the string.
  `testACodePointIsLabelledInHexadecimalOfAtLeastFourDigits` now asserts `U+02FF` as well.
- `VGCharacterMap >> runs` survived increasing and decreasing the `0` its scan starts from, because
  every fixture of that class left slot one empty, so a scan beginning at one covered them all.
  `testAMapThatCoversCodePointZeroCountsItAmongItsRuns` maps U+0000 and holds the runs, the mapped
  code points, the count and both ends to it.

The remaining eighteen are equivalent mutants: `OrderedCollection new` to a subclass, `start := nil`
nullified where it is already nil, `ifEmpty: [ nil ]` to `ifEmpty: nil`, `String` to `ByteString` or
`WideString`, and `digits size < 5`, which answers the same string for every code point.

**Two traps cost most of the session, and both are about believing a score.** Write them down so the
next run does not pay again.

- **MuTalk's default test filter excludes any test that takes longer than 3 ms.** The default is
  `MTCompositeTestFilter` over `MTRedTestFilter` and `MTTimeTestFilter`, and the time filter's
  default is three milliseconds. `testAMapReachingAboveTheBasicMultilingualPlaneSaysSo` builds two
  arrays of 65537 slots, so it was dropped, and every mutant of the plane boundary was reported
  alive although the test kills it. Pass the filter explicitly:
  `testFilter: (MTCompositeTestFilter new filters: { MTRedTestFilter new. MTTimeTestFilter new maxDuration: 30 seconds })`,
  and read `generalResult excludedTests size` — it must be 0 — before reading the score.
- **Do not fork a mutation run at a low priority.** The first run, forked at priority 40, crashed the
  image outright, and the run after it reported survivors in `printOn:` and `codePointCount` that a
  hand-installed mutant kills in one send. Run the analysis in the foreground, and keep
  `classesToMutate` and `methodsToMutate` small enough that it finishes there.
- `TTCmapTableParser` was left out of the analysis. Mutating the offset arithmetic of a table reader
  makes it seek and allocate on nonsense figures while the tests read real fonts of the machine,
  which is the shape of the crash that opened the session. It needs a run of its own, in an image
  nothing else is using, and `TTFontParserTest` cut down to the byte-fixture tests that read no file.

A survivor in a view is not a gap worth closing by assertion: the fault it describes is a label a
reader would notice at once. The view tests hold what the tabs state, and that is where this stops.

## 14. What a row of the two font-route tabs opens

A reader asked what the Route tab and the Hand-offs tab do when a row is clicked, and found that
both opened the row rather than the thing the row is about. The Route tab opened an `Association`,
which repeats the two columns and says nothing more. The Hand-offs tab opened a `VGFontHandOff`,
whose four slots are the three figures already in the table plus the note, which is cut off at the
column's width.

The inspector decides the dive, and a view cannot change it. `StInspectorPresenter >> newInspectorFor:`
instantiates `aModel defaultObjectInspectorClass on: aModel asInspectorModel`, and the model is
`selectedItem` — the row object. A block installed with `whenActivatedDo:` is *added* to the
activation holder rather than replacing the inspector's own, so a view cannot intercept it either.
The only lever is the row object, and the only hook on the row object is `asInspectorModel`.

So the rows answer for themselves where a reader should land.

- `VGFontHandOff >> method` resolves the compiled method of a recorded crossing. The recording
  carries a selector alone, because that is what a meta-link answers, so the hand-off is given the
  name of its class when the recording builds it, read from the declaration of that selector. A
  selector no declaration mentions answers nil, and so does a declared class absent from the image,
  which is what an image holding no Bloc shows. Section 16 covers the move of that lookup.
- `VGFontHandOff >> asInspectorModel` answers the model of that method, and falls back on
  `super asInspectorModel` when there is none, so the dive always reaches something.
- `VGFontRouteFact`, in `VectorGraphics-Bloc-FontEngine`, is a label and a value, and answers
  `value asInspectorModel`. The Route tab builds its five rows with it, so opening a row opens the
  font manager that is posed, or the renderer class, or the boolean the state was asked for. The
  class has no inspector view and cannot have one: inspecting it opens its value, so no tab of it
  would ever be drawn.

The note was the other half of the question. A Spec table activates per row, never per column, and
`SpStringTableColumn` has no click of its own, so 'what the crossing is for' cannot be opened as a
column. `inspectorHandOffs:` became a composite instead: the table, extracted into
`handOffTableIn:`, above a `beNotEditable` text of 72 points that `whenSelectionChangedDo:` fills
with the whole note of the selected row. Thirty-five of the forty-nine notes are longer than sixty
characters, so the pane is what makes them readable. `SpPresenter >> newPresenterWith:` is broken in
this image — its body passes the block to itself — so the composite is built with
`aBuilder newPresenter` and an `SpBoxLayout newTopToBottom`.

Two tests of the tab had to change, because the view no longer answers the table itself: they now
reach it through `tableOfTheHandOffsTabOn:`, which detects the `SpTablePresenter` among the
composite's presenters. No assertion of theirs was weakened.

One trap met on the way, and not a defect of this project. `VGFontFace class >> default` keeps the
parsed face in a metaclass slot for the life of the image, so a face parsed before section 12
changed `TTCmapTableParser >> process` still held an `Array` where a `VGCharacterMap` now goes, and
three examples of the font route failed with `Array >> #glyphIdAt:`. Clearing the slot fixed it. A
cached parse outlives the code that made it.

## 15. Half a route, and why the image broke a measurement later

A reader opened `VGFontEngineExamples class >> textSceneInTheDefaultFamily` and the Preview tab of
the inspector raised. Four debuggers were waiting in the image, all with the same stack:
`VGFontFace(Object) >> doesNotUnderstand: #tfPointerAddress`, sent from
`AeCairoContext >> scaledFont:`, under `AeCanvas >> metricsFor:font:` and
`BARenderer class >> offscreenMeasureTextParagraph:`. A face of this project had reached a canvas of
Cairo's, which asks a face for its FreeType handle. No face of ours has one.

The state the image was in says the rest. `BlHostRenderer preferableClass` was `BARenderer`, Bloc's
own, while `AeFontManager globalInstance` held a `VGFontManager` and `VGFontManager
installedInstance` held one as well. Half the route was ours and half was Bloc's, which is a state
nothing in the project could repair: `VGFontEngine class >> uninstall` began by returning early
unless `isInstalled` answered true, and `isInstalled` is an and of both halves.

How the image got there was the actual defect, and it was in five callers. Each of them poses a
manager for the length of a frame, a window or a test, and puts it back with
`VGFontManager class >> restoreUpstreamManager:` alone:

- `VGAeRendererExamples class >> spaceWithTextDrawnIntoAPixelBuffer`
- `VGAeRendererExamples class >> openWindowWithTextDrawnByCairo`
- `VGRendererExamples class >> openWindowWithTextDrawnWithoutCairo`
- `VGAeRendererTest >> tearDown`
- `VGRendererTest >> testTheWindowSceneDrawsTextOfTwoSizesInACatalogueFamily`

`restoreUpstreamManager:` writes the slot Bloc reads and nothing else, so this project's own record,
`installedInstance`, was left holding the manager that had just been unposed. That record is what
`ensureUpstreamHoldsMine` acts on, and `VGAeCanvas >> prepareForSurface:`, `VGAeOffscreen >>
ensureReady` and `VGFontManager class >> startUp:` all send it. The next measurement therefore
posed our manager again, this time beside Bloc's renderer — and the measurement after that resolved
a face of ours for a context of Cairo's.

The leak was reproduced from a clean baseline before anything was changed, by running each suite in
turn and printing the three globals after it. `VGFontEngineTest`, `VGFontManagerTest`,
`VGFontManagerInstallationTest` and `VGFontRouteRecordingTest` all left the image as they found it;
`VGFontRouteRecordingGateTest` left `installedInstance` holding a manager of ours, and
`VGFontArchitectureTest` left it in upstream's slot too. All of them run
`spaceWithTextDrawnIntoAPixelBuffer`, directly or as one of the examples of the font route.

The fix is that the two slots move together.

- `VGFontManager class >> forgetTheManagerIPosed` drops the record and touches upstream's slot not
  at all, which is what a caller that has already put back the manager it found needs.
- `VGFontManager class >> uninstallGloballyRestoring:` does both: forget the record, then write the
  remembered manager back into upstream's slot. The five callers above now send this.
- `restoreUpstreamManager:` is left as it is, because `poseFacesOfThisProject:during:` restores
  upstream's slot while the engine is legitimately installed and must keep its record.
- `VGFontEngine class >> uninstall` gives each half back on its own and returns early only when
  neither half is ours, so it can take an image out of the broken state rather than refusing to act
  on it. A manager recorded but no longer in upstream's slot is forgotten and nothing else is
  written. `isInstalled` stays an and: the route is not posed in that state, and the Installation
  view of `VGFontManager` already shows the two facts separately.

Three tests state this. `VGFontEngineTest >>
testUninstallingGivesBackAnImageWhereOnlyTheManagerHalfIsPosed` poses the manager half alone and
asks for the image back. `VGFontEngineTest >>
testUninstallingForgetsAManagerRecordedButNoLongerInUpstreamsSlot` covers the other half-posed
shape, the one a leaking caller actually leaves: a record of ours with upstream's own manager in
place. `VGAeRendererTest >> testTheHeadlessFrameExampleLeavesNoManagerOfOursPosedAnywhere` runs the
example that leaked and asserts both slots afterwards. `VGFontEngineExamples class >>
engineAfterTheRouteWasPosedAndGivenBackAgain` is the example of the round trip, and the Route tab
of the engine is where a reader sees that neither half was left behind.

Two of the five sites are test methods, which the standing rule says not to touch while refactoring.
They were changed anyway, and said so before the work started: they are leak sites of the same
defect, not tests pinning an implementation detail.

## 16. The design review of the two font-route tabs

Four points of the review of 2026-12-21 were carried out, in this order, with the suite re-run after
each. Two were refused on the day and are recorded here with the reason.

**One declaration per crossing.** The class of a crossing and the note saying what it is for lived
in two class-side lists keyed by the same selector, `declaredHandOffPairs` and `handOffNotes`, so a
crossing added to one of them read as a selector no class resolved, or as a row with no note — and
`VGFontRouteRecordingTest >> testEveryDeclaredHandOffCarriesANoteSayingWhatTheCrossingIs` existed
because they could disagree. `declaredHandOffs` now holds the three facts together. The two
original methods became one-line derivations of it, so their six senders, four of them tests, did
not move.

**A hand-off knows which class it was recorded on.** `VGFontHandOff >> method` asked
`VGFontRouteRecording class >> classNameOfHandOff:` on every send: a method working on another
object's declaration table to answer a question about itself. The recording now reads the
declaration once, in `fromRoute:`, and gives the hand-off both its note and the name of its class;
`classNameOfHandOff:` is gone, replaced by `declarationOfHandOff:`, which answers class, selector
and note together — the lookup `fromRoute:` was doing twice.

Two details of that move are worth keeping. The name is `methodClassName`, not `className`, because
`Object` answers its own `className` and a method of that name would hide the selector Pharo's own
tools send; this is the project's standing rule about reflection selectors, met on the instance side
this time. And it is set beside the creation message rather than in it, because a hand-off holds
five facts and a message of five keywords trips `ReExcessiveArgumentsRule`, whose threshold is
`numArgs >= 5`. No test changed: both tests that name a hand-off's method already take it from
`VGFontRouteRecording fromFixture`, and the hand-offs they build by hand are the undeclared case,
which still answers nil.

**The instance variable says what it holds.** `VGFontRouteRecording` kept its hand-offs in a
variable called `rows`, the word the view uses, while the accessor, the tests and the class comment
all say hand-offs. Renamed with Pharo's own refactoring.

**The note pane is extracted.** `inspectorHandOffs:` built the table through `handOffTableIn:` but
assembled the note pane inline. `handOffNoteIn:for:` is its sibling, and the view is now the
assembly of two parts and nothing else.

**Refused: hand-off equality in place of the positional triples.** The fixture is forty-nine literal
`#( order depth selector )` rows, `fromRoute:` reads them by `first`, `second` and `third`, and
`route` rebuilds them so that `VGFontRouteRecordingGateTest` can compare a live recording with the
fixture. Giving `VGFontHandOff` `=` and `hash` would remove `route`, but the fixture stays a literal
either way and the gate's comparison is clear as it stands. Equality on a documentation object buys
nothing today.

**Carried out after all: the row object serves the font manager's views too.** Thirty-eight views
of this project build `->` property rows, and all of them dive into an `Association` rather than
into the thing the row is about. `VGFontRouteFact` fixed one. On the reader's word it is now
`VGInspectorRow`, in `VectorGraphics-Bloc-Text`, and `VGFontManager class >>
inspectorInstallation:` and `VGFontManager >> inspectorState:` build their rows with it as well: the
'Installed manager' row opens the manager, and the 'Default face' row the face. The move adds no
dependency edge, since `VectorGraphics-Bloc-FontEngine` already names `VectorGraphics-Bloc-Text`.
The name changed with the package, because a class called `VGFontRouteFact` in a table about a
manager's faces reads as something it is not.

Four consequences, each of them the project's own gates speaking.

- The example moved as well: an example in `VectorGraphics-Bloc-FontEngine-Examples` may name only
  `VectorGraphics-Bloc-FontEngine` and `VectorGraphics-TrueType`, so
  `routeFactOfTheStateOfTheRoute` is gone and `VGFontManagerExamples class >>
  rowOfTheManagerThatIsPosed` stands in its place.
- The tests of the row itself moved beside the class, into `VGInspectorRowTest` in
  `VectorGraphics-Bloc-Text-Tests`: that a row prints as its label and its value, that opening it
  opens the value, and the degenerate row whose value is nil.
- `VGFontRouteMap class >> components` claims every class of the font packages, so the map gained a
  seventh part, *What the views are built from*. It is not a stage of the route and says so.
- Three tests that read a row by `key` now read it by `label`: two of `VGFontManagerTest`, one of
  `VGFontManagerInstallationTest`. The two new tests that state the dive were written first and
  failed with `Message not understood: Association >> #label`.

The remaining thirty-six views of the project still build `Association` rows. A row object reaching
every one of them is still an abstraction nobody has asked for.

Two notes on what a row shows. Opening a row whose value is a boolean or a count lands on `true` or
on `7`, which is a dive worth little; a conditional that kept such a row on itself would be a test
on type, the smell this review exists to remove, so none was written. And the value column prints
through `printString`, so a row about a class shows `VGAeRenderer` and a row about nothing shows
`nil`.

## 17. A shaped run a reader can look at

A reader opened `VGHarfbuzzShapingExamples class >> glyphArrayShapedWithoutFreeType` and found an
array of `AeCairoGlyph` with nothing to see. The complaint was fair, and it is not a view that was
missing but an object.

An `AeCairoGlyph` carries three figures — `ulong index`, `double x`, `double y` — and no font. For
the sample word the array holds `17 at 0.0`, `35 at 12.45`, `28 at 24.42`, `45 at 35.52` and
`42 at 42.94`. Identifier 17 means nothing without the face it was read from, so an
`AeCairoGlyphArray` cannot draw itself, and an extension view on it could only ever repeat those
numbers in a table. The class also belongs to `Alexandrie-Cairo`, which this project may extend but
not edit.

`VGShapedRun` is the object that was missing. It holds the three things a picture needs: the
catalogue entry, the string and the pixel size. From those it shapes once through
`entry newHbFontScaledTo:`, which opens a blob and builds no `AeFTFace`; reads the entry's bytes
with `VGFontFace newForBytes:`; puts that face at its size as a `VGScaledFont`; and draws the
glyphs with `VGCairoContext >> showGlyphs:`, the same send
`VGAlexandriePortedExperiments class >> texWithHarfbuzzWithFontManager` uses. Two views follow:
*Picture*, the word itself, and *Glyphs*, a table of each placement whose rows are `VGInspectorRow`,
so a row opens the `AeCairoGlyph` it is about. The example
`VGHarfbuzzShapingExamples class >> runShapedWithoutFreeType` answers one, and
`glyphArrayShapedWithoutFreeType` is gone: no example of this project answers a bare glyph array
any more.

Where it lives was the one real decision. Drawing means naming `VGCairoImageSurface` and
`VGCairoSurfaceFormat`, which are in `VectorGraphics-Canvas`. The class was written in
`VectorGraphics-Bloc-Text` first, and `VGArchitectureTest >> testBlocTextStaysInsideItsAllowedDependencies`
refused it with `'VGShapedRun >> asForm -> VectorGraphics-Canvas'`. Declaring that edge would have
cost the property `declareFontEnginePackagesOn:` states: the fonts group loads the cairo text route
with no part of this project's canvas behind it. So the class sits in
`VectorGraphics-Bloc-Examples`, beside the example that answers it, and that package declares
`VectorGraphics-Canvas` and `VectorGraphics-Canvas-Geometry` in the dependency table and in the
baseline. An examples package that names the canvas is the shape
`VectorGraphics-Canvas-Fonts-Examples` already has, and no production package widened. Because
`VGFontRouteMap` claims only `VectorGraphics-Canvas-Fonts` and `VectorGraphics-Bloc-Text`, the map
says nothing about the run; while the class sat on the route it needed a part of its own, and that
part came back out with the move.

`VGShapedRunTest`, in `VectorGraphics-Bloc-Tests`, states five facts: that HarfBuzz places one
glyph per letter of the sample word and builds no `AeFTFace`, that the picture is as wide as the
last placement plus that glyph's advance and inks that far, that an empty run still has a picture
with nothing on it, that a run prints as `a VGShapedRun('Pharo' at 22 px in Source Sans Pro)`, and
that the Glyphs view fills every cell and opens the glyph a row is about.

Two traps are worth writing down, because both cost a wrong answer first.

- `VGScaledFont >> glyphAdvanceOf:` answers a `Point`. Added to the last glyph's `x` without taking
  its `x`, it made the extent `57@45@30` and a `Form` of that shape, which the first picture test
  did not catch. The test now asserts `form extent equals: run extent` and integer sides.
- An `AeCairoGlyphArray` answers itself as its own species and builds a fresh `AeCairoGlyph` over
  the same memory on every access. `collect:` over one raises
  `AeCairoGlyphArray cannot have variable sized instances`, so `rows` collects by hand into an
  `OrderedCollection`, and the view test checks the dive by what it answers rather than by identity.

## 18. Why the Preview tab of a profiled scene was empty

A reader opened `VGFrameProfileExamples class >> sceneOfOneCard` and the inspector's Preview tab
showed nothing. The scene draws: it draws through the kit that measured it, and the tab asked the
other one.

Bloc measures every text span during layout through `BlHostRenderer preferableClass`, and the span
keeps the scaled font of the kit that measured it. The profile builds its scene inside
`VGFrameProfile >> withRendererClass:during:`, which poses `VGRenderer`, so each label holds a
`VGScaledFont` over a `VGFontFace`. Bloc's Preview tab is `BlElement >> inspectionPreview:`, which
is `self asForm asMorph`, and `BlElement >> asForm` is
`BlHostRenderer preferableClass newFormFrom: self`. In an image that never posed this project the
posed kit is `BARenderer`, Alexandrie asks the face for its FreeType handle, and the morph dies on
`Message not understood: VGFontFace >> #tfPointerAddress`. The same scene drawn with
`VGRenderer newFormFrom:` answers a `120@100` form with 32768 pixel values, which is how the
diagnosis was settled before anything was written.

`VGFrameProfile >> withRendererClass:during:` already carried the general warning in its comment —
"a span measured on one backend keeps that backend scaled font, which the other backend cannot
draw" — and `VGFrameProfileTest` already held it for the two frames the profile times. What nobody
had stated is that the scene is also handed to a reader, who draws it through an inspector tab
rather than through a canvas.

No test caught it on purpose. `VGCairoExamplesTest >> viewMethodsAReaderOpensOf:` says that on an
object an example merely answers — a `Form`, a `BlElement` — the views of its own stack are no more
this project's to gate than Pharo's are. The scene was a plain `BlElement`, so Bloc's Preview was
outside the gate.

The fix makes the scene this project's own object: `VGMeasuredScene`, a `BlElement` subclass in
`VectorGraphics-Bloc`, tag `Elements`, beside `VGDrawnFrameElement`. It records the renderer class
that measured it, and `asForm` poses `rendererClassForDrawing` — that class, or the posed one when
nobody stamped it — for the length of the drawing, putting the posed class back afterwards, because
it is global state of Bloc. `VGFrameProfile >> newSceneWithout:` builds its root as one, stamped
with `BlHostRenderer preferableClass` at build time, which `withRendererClass:during:` has already
set. Both frames are still timed by drawing on a canvas with `aeFullDrawOn:` and never through
`asForm`, so no measurement moved.

Making the scene ours also puts Bloc's own views inside the gate for that example. Asked now,
`viewMethodsAReaderOpensOf:` on the scene answers `inspectorMeasurement:`, `inspectionPreview:`,
`inspectionTree:`, `inspectionResizers:` and `inspectionUserData:`, so the bug the reader met is
held by `VGBlocExamplesTest` from here on.

Two notes on what the class may name. The Measurement view lists the measuring kit, the posed kit
and the drawing kit, and its rows are plain associations rather than `VGInspectorRow`:
`VGArchitectureTest >> testBlocStaysInsideItsAllowedDependencies` refused the first version with
`'VGMeasuredScene >> inspectorMeasurement: -> VectorGraphics-Bloc-Text'`, and widening that entry
would end the property it states, that `VectorGraphics-Bloc` names nothing of the cairo route since
unit 3 of FONTS-LOAD-PLAN. The view asks `rendererClassForDrawing` for the third row rather than
restating the rule, so the view and `asForm` cannot drift.

The failing test written first is `VGFrameProfileTest >>
testASceneDrawsItselfThroughBlocWhateverRendererTheImageHasPosed`, which errored with the message
above. `VGMeasuredSceneTest`, in `VectorGraphics-Bloc-Tests`, states four facts from the class's own
side: the drawing poses the measuring kit and puts the posed one back, a scene nobody stamped draws
through the posed kit, a scene prints the kit that measured it, and the view fills every cell.

## 19. Every glyph of a face, drawn in a row a reader can scroll

A reader who opens a font face could see its metrics and an alphabet of sampled characters, but
nothing showed the glyphs the file actually holds, and a glyph no code point reaches was invisible.
The Glyphs tab answers that: one row per glyph index, from 0 to `glyphCount - 1`, with the glyph
drawn into a fixed box, the code points that reach it, the characters those code points are, and
the advance the font gives it in font units.

### What was decided, and why

The sheet is a table rather than a grid of thumbnails in one `Form`, because a Spec column block
runs only for a row the table draws. A font of twelve thousand glyphs therefore costs nothing until
the reader scrolls to it, and no cap has to be invented. The rows are every glyph index rather than
every mapped code point, because the unreached glyphs are exactly what the mapped view cannot show:
the embedded Source Sans Pro Regular has 1942 glyphs, 1298 of them mapped, so 644 are reachable only
by index.

One box fits every font. The font is scaled into it from the face's own metrics — the smaller of
`unitsPerEm` against the usable width and `ascent - descent` against the usable height — and never
from `maxAdvanceWidth`, which a study of 200 glyphs of two fonts showed to be the wrong ruler: it
gave 13 px where the height fit gave 25, and clipped nothing at either size. The default box is
32 by 36 with a margin of 2, which puts Source Sans Pro at 25 px and DroidSansJapanese at 24 px.

### Where it lives

`VGGlyphSheet`, in `VectorGraphics-Canvas`, tag `Inventory`, holds the face, the box, the reverse
map from glyph index to code points, and the scaled font built for that box. `VGFontFace` carries
one extension method pair owned by `VectorGraphics-Canvas` — `inspectorGlyphs:` and its context
gate — which delegates to a sheet, because drawing a glyph names a surface and
`VectorGraphics-Canvas-Fonts` may not name one. The sheet is in `VectorGraphics-Canvas` and not in
the fonts package for the same reason.

Two consequences of the dependency table, which `VGArchitectureTest class >> allowedDependencies`
states and which needed no change for this work. Neither `VectorGraphics-Canvas-Tests` nor
`VectorGraphics-Canvas-Examples` may name `VectorGraphics-Canvas-Fonts`, so neither the test nor the
example writes `VGFontFace`: both reach a face through `VGGlyphSheet class >> onDefaultFace`, which
is the Source Sans Pro Regular embedded in every Pharo image, so the counts a test asserts are the
same on every machine. The first draft used `VGScaledFontExamples fontFace`, which is the first
candidate *system* font — 6253 glyphs on this machine — and would have pinned a test to the
machine's font directory.

`VGFontFace >> characterMap` was added as a plain accessor, because the sheet builds the reverse map
itself by walking `mappedCodePoints`, which takes 4 ms for the 6619 entries of DroidSansJapanese.
The labelling of a code point is the character map's own `codePointLabelOf:`, reached through the
class of the map the face read rather than by naming `VGCharacterMap`, which this package may not.

### What one cell costs, and what that did to the gate

A cell rasterises one glyph through a fresh surface: about 9 ms. Filling the whole Glyphs tab of the
embedded face measured 16.8 s at the default box and 42.6 s at 64 by 72.

That is invisible to a reader and fatal to `VGCairoExamplesTest`, whose
`cellComplaintsOf:named:` asked every column block for every row of every table view of every
example subject. With the sheet examples and the two face examples in the suite that is 11601 cells,
about two minutes, in a suite already near its 10 minute limit. So the gate now samples: over 200
rows it fills the first hundred, the last hundred and every 25th between, which keeps glyph 0 and
the last glyph — the two places an off-by-one shows — and costs seconds. `rowsToFillOf:` holds that
rule and `testTheGateFillsEveryRowOfASmallTableAndSamplesABigOne` states it; a table of 200 rows or
fewer, which is every other view of this project, is still filled whole.

### The tests

`VGGlyphSheetTest`, in `VectorGraphics-Canvas-Tests`, states eleven facts: the row per glyph, the
code points that reach a glyph and the glyphs none reaches, the fit computed from the face's
metrics, that a glyph inks the box and that a glyph with no ink leaves it white, the labels and the
characters of a row, the advance in font units, the two views filling every cell, that a bigger box
forgets the font built for the old one, and what a sheet prints. `VGCairoTextTest >>
testAFaceAnswersTheCharacterMapItReadAndAnswersTheSameLookupAsIt` holds the new accessor to the
lookup the face already answered. `VGGlyphSheetExamples`, in `VectorGraphics-Canvas-Examples`,
carries the two `<sampleInstance>` examples the gate reads.

### The design review, and the four refactorings it asked for

Four points, all inside `VGGlyphSheet`, with the suite green after each.

`codePointLabelAt:` joined its labels with an `inject:into:` that restated `joinUsing: ' '`, which
answers the empty string for a glyph no code point reaches, exactly as the hand-written loop did.
Five lines gone.

`pixelSize` carried both fits in one expression. It is now `fitFromHeight min: fitFromWidth`, and
each fit is a method that says which ruler it uses: `fitFromHeight` scales `ascent - descent`
against the usable height, `fitFromWidth` gives one em the usable width, and `usableExtent` is the
box less its margin on each side. The Fit tab then gained the two fits as rows of their own, written
test first in `testTheFitViewStatesBothFitsAndWhichOfThemTheSizeIs`: a reader who sees 25 against 28
knows that the height bound the size and which figure to change. That is the one test of this work
whose expectation moved, `testTheFitViewStatesTheBoxTheSizeAndTheMetricsTheSizeCameFrom`, because
it pins the row keys and the tab now has ten rows rather than eight.

The rows themselves moved out of the view into `fitRows`, so the figures can be read without
building a presenter, and the view is six lines. `formOfGlyphAt:` gave up making its own surface to
`newBoxSurface`, which paints the box white; the drawing method is now the glyph alone.

`VGFontFace >> inspectorGlyphs:` and `inspectorGlyphsContext:` each build a sheet, which the review
left alone: twice is a coincidence, and the pair is two lines.

## 20. A row of the sheet is the glyph, not its number

Two faults a reader found in the Glyphs tab of section 19, both visible in one screenshot.

`FTTableMorph` forces every cell to one row height, 20.33 px by default, so the 36 px pictures were
cut at the top and the bottom and the letters read as slices. The view now asks for the height it
draws into, `boxExtent y + 4`, which is 40. The ask has to wait for the widget: measured, the same
`withAdapterDo:` made before the build is dropped without a word, so it goes inside `whenBuiltDo:`.
`testTheGlyphsViewGivesEachRowRoomForItsPicture` builds the table, reads `rowHeight` back through
the adapter and states the 40.

The second fault was the items. They were `Integer` glyph indexes, so clicking a row sent the
inspector to `Integer`, which answers in hex and octal and knows nothing of the font. An item is now
a `VGGlyphSheetRow`, in `VectorGraphics-Canvas` beside the sheet, holding its sheet and its index.

### What the row owns, and what the sheet keeps

The sheet keeps what is about the map it builds: `codePointsByGlyphIndex` and `codePointsAt:`, built
once for all rows, 4 ms for a big font. The row owns what is about one glyph: `codePointLabel`,
`characters`, `advance`, `pointCount`, `inksAnything`, and the drawing of its own large picture.
`codePointLabelAt:`, `charactersAt:` and `advanceAt:` left the sheet, and the two tests that stated
them moved into `VGGlyphSheetRowTest`. The thumbnail stays the sheet's work, because the sheet owns
the box and the font scaled into it, which is what makes every cell share one baseline.

A row prints as the glyph it stands for — `VGGlyphSheetRow(2, A)`, and `VGGlyphSheetRow(0)` for a
glyph no code point reaches — so a list of rows reads as characters rather than numbers.

### The two tabs of a glyph

**Picture.** The glyph at a 256 px box, black over three guides drawn first: the em box it was
designed in, the baseline it stands on, and the advance the next glyph starts at. The scale is the
same ruler the sheet uses, one em against the usable width or ascent less descent against the usable
height, whichever is smaller, which for the embedded face is 152.7 px inside a margin of 32. Probed
on the letter A: the baseline is blue at y 182, the advance is orange at x 115, the em box is grey
and 153 px square, and the glyph inks 3118 dark pixels. A glyph that inks nothing still answers the
guides, which is how a reader sees that a space of 200 units is a space and not a drawing that
failed; the test states that for the space glyph.

**Detail.** Eleven rows: glyph index, code points, characters, advance, bounds, contours, points,
whether it inks, then the family name, the style name and the units per em of the face. The three
face rows are there so that a row opened away from its sheet still says which font these numbers
belong to and at what scale they are read.

### Cost

One picture is about 470 ms at 256 px, against 9 ms for a thumbnail, and it is drawn only when a
reader opens a glyph. The gate builds each view of each example once, so the two examples of
`VGGlyphSheetRowExamples` add about a second to `VGCairoExamplesTest`, which stays at 7 passed.

## 21. The guides carry their figures

A reader who sees three lines still has to open the Detail tab to learn which is 544 and which is
1000, so each guide now states its own metric, and two more guides were added for the metrics a
glyph picture is otherwise silent about.

### Five guides, five labels

The picture draws, under the glyph: the em square, the ascent, the descent, the baseline and the
advance. The ascent and the descent are dashed, because they are figures of the face and not of the
glyph, and they share one colour for that reason. Each label names its metric and states its value
in font units — `em 1000`, `ascent 984`, `baseline 0`, `descent -273`, `advance 544` for the letter
A — and is set in the colour of the line it names, so no legend is needed. The baseline's figure is
always zero and is printed all the same: a reader who sees four figures and one bare line asks what
the bare line measures.

### The labels are set in the face itself

They are drawn by this rasteriser, through `VGCairoContext >> showText:` over the face scaled to
11 px, and not through Morphic's `Form` canvas, which is the path that will go away. The cost is
that a face holding no glyph for a character of a label — a symbol or an icon font — would print a
row of empty boxes, so `canDrawLabel:` asks the face for every character first and the guide is
drawn bare when one is missing. The test states both: the ascent and descent labels can be drawn in
the embedded face, and a label holding U+4E00 cannot.

### The box grew a gutter

A label set over the glyph is a label lost under a stem, so the picture is no longer a square. The
box is 360 by 300, with insets of 84 at the left and 26 at the top, 52 at the right and 30 at the
bottom; the three vertical metrics are labelled in the left gutter, the em square beside its top
right corner and the advance at the top beside its line. The glyph is then drawn at 194 px instead
of 153, so it is larger than before despite the gutters. The ascent runs within three pixels of the
em square's top edge in this face, which is why its label is set below its line and not above it.

Every guide is drawn at a half-pixel offset so that a one-pixel stroke covers exactly one row of
pixels, which is what lets a test read a guide's colour back. `testTheLabelsAreSetInTheGutterTheGlyphNeverReaches`
counts ink in the band between the ascent and the baseline, where only the baseline label can draw.

One picture now costs about 425 ms, against 470 ms for the 256 px box without labels: the box is
larger, the glyph is larger, and five labels are a few dozen small glyphs, so the figure did not
move. `VGCairoExamplesTest` stays at 7 passed.

## 22. A family of the catalogue is an object, and a catalogued face shows its glyphs

`TTFontCatalogue >> inspectorFamilies:` listed the families it scanned, one row a family, and a
reader who clicked a row opened `an Association`: the lower-case name the catalogue keys on,
pointing at a dictionary of entries by style. The row was a table cell and not a thing, so the click
led out of the domain instead of further into it.

### The family is now a class

`TTFontCatalogueFamily`, in `VectorGraphics-TrueType`, tag `Reading`, holds the family name as the
faces themselves spell it and the entries keyed by `TTFontStyle`. `TTFontCatalogue >> families`
builds one per group, sorted by the key, and `inspectorFamilies:` lists those objects, so clicking a
row opens a family. It builds them through `entriesByStyle:`, which reads the name from the entries
themselves, so the lower-case key the catalogue sorts on never reaches the reader; the longer
`name:entriesByStyle:` is what names a family holding no face, which is the degenerate state a test
states. The class answers `faces`, sorted by style name, `styleNames`, and
`gatheredValuesOf:`, which joins the distinct values of one metadata question over every face —
that is what makes a family's weights or widths readable as `400, 700` rather than as a list of
duplicates.

Two tabs:

- **Faces**, `inspectorFaces:`, a table of the `TTFontCatalogueEntry` themselves, with the style
  name, the weight class, the width class, the slant and the file. A row is an entry, so the click
  goes on to the face.
- **Family**, `inspectorIdentity:`, the rows that state what the faces have in common: the name, how
  many faces there are, their styles, and the gathered weights, widths and slants.

Both gates answer whether the family holds its dictionary, so a half-built object shows no tab.

### A catalogued face shows its glyphs

`TTFontCatalogueEntry` is read by the font reader, which knows no surface and cannot draw, so the
Glyphs tab a reader wants on a face cannot live in its own package. The two methods
`inspectorGlyphs:` and `inspectorGlyphsContext:` are extension methods of `VectorGraphics-Canvas`,
and they build `VGGlyphSheet onFace: (VGFontFace newForBytes: self bytes)`: the sheet of §19, with
the row of §20 and the guides of §21 behind every glyph. The gate is the entry's own
`isRejected not`, because an entry the scan refused holds bytes no face can be read from.

No new edge was needed in `VGArchitectureTest class >> allowedDependencies`. That table is read from
the literals of a package's own methods, and these two methods name `VGGlyphSheet` and `VGFontFace`
alone, both inside the canvas family; the class they extend is not a literal of them. The load order
the extension does need — the reader before the canvas — the baseline already states, since
`VectorGraphics-Canvas` names `VectorGraphics-Canvas-Fonts`, which names `VectorGraphics-TrueType`.

### What states it

`TTFontCatalogueTest` gained four tests over the fixture directory of six faces and two families:
that the families know their faces, that the Faces view spells what tells them apart, that the
Family view sums up what they share, and that a family prints as its name and the count of its
faces. `VGCatalogueGlyphsTest`, in `VectorGraphics-Canvas-Fonts-Tests`, states the two sides of the
Glyphs tab: that the sheet is built over the entry's own face, and that a rejected entry offers no
tab. `TrueTypeExamples class >> fontCatalogueFamilyOfThisMachine` is the one click, beside
`fontCatalogueEntryOfThisMachine`, and it is what keeps
`VGTrueTypeExamplesTest >> testEveryClassOfTheReaderWithAViewHasAnExampleAnsweringIt` green.

### The file example became a font example

`TrueTypeExamples class >> firstInstalledTrueTypeFile` answered a `FileReference`, and it was the
only example of the project that did: a reader who clicked it opened Pharo's file inspector, which
states a size and a stream and nothing about fonts. It is now
`entryOfTheFirstInstalledTrueTypeFile`, which answers `TTFontCatalogue new addFile: file` — the
catalogue's own row for that file, with the file in its Source tab, the metadata read off the stream
and the glyphs of the face in its Glyphs tab.

The two machine examples now say what tells them apart, each in the other's words:
`entryOfTheFirstInstalledTrueTypeFile` is the first file met, accepted or refused, and
`fontCatalogueEntryOfThisMachine` is the first face the reader can draw.
`VGTrueTypeExamplesTest >> testTheEntryOfTheFirstInstalledFileNamesThatFileAndNoOther` holds the
example to the file the catalogue finds first, and answers nil for nil on a machine with no `.ttf`
installed. `TTFontCatalogue class >> firstFontFileSuchThat:` is untouched and keeps its five other
senders, which are helpers and not examples.
