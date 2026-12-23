# Inside the VectorGraphics packages

This document holds what no single class comment can: the facts that span classes. Each class here
already carries its own comment, and the inspector views of the engine show the live state, so this
file states the order of things and the conventions two classes have to agree on.

The code lives in four packages, and each section below names the one it describes:

- `VectorGraphics-Engine` — the rasteriser itself: sections 1 to 7.
- `VectorGraphics-Text` — drawing a string with that rasteriser: section 8.
- `VectorGraphics-TrueType` — reading a font and the glyphs it holds: sections 9 and 10.
- `VectorGraphics-Paths` — the SVG path commands and their parser: section 11.

`VectorGraphics-Engine` and `VectorGraphics-Paths` each depend on nothing but the image, and
`VectorGraphics-TrueType` depends on `VectorGraphics-Paths` alone, because it answers a glyph as
path commands. `VectorGraphics-Text` is the one package that needs both the rasteriser and the font
reader, which is why the glue sits in a package of its own: no edge runs from the engine to the
font code or back. `VGArchitectureTest class >> allowedDependencies` states every edge, and its
tests hold the statement against what the code really names. Sections 12 and 13 span all four, and
section 14 says where the same facts are drawn from the code itself.

The layers above them — the canvas that stands in for Cairo, the Bloc backend and the Vulkan
backend — are described in section 15, at the altitude of what each part owns. Each of their packages
carries a comment naming its tags and its entry points, and `doc/decisions/` holds the reasons.

## 1. Coordinate spaces — `VectorGraphics-Engine`

There are two, and the engine reads them as the same.

- **Device space** is pixels of the target `Form`, x to the right and y down, which is what every
  buffer and every clip rectangle is indexed in.
- **Path space** is what a caller draws in. The engine applies no map between the two:
  `VectorEngineAbstract >> geometryTransformation:` is empty, so coordinates are pixel-direct. A
  caller that wants a transformation applies it to its points before it calls the engine.

A drawing method is prefixed for which space its arguments are read in: `abs_` takes absolute path
coordinates, `rel_` takes an offset from the current point. Both match the SVG letters of the same
name.

## 2. The four layers of a path call — `VectorGraphics-Engine`

A call from a client goes down four layers, and only the last one touches a buffer. Knowing the
order is what makes the engine readable.

| Layer | Example | What it adds |
|---|---|---|
| `abs_…` / `rel_…` | `abs_EllipseCenter:radiusX:radiusY:rotationAngle:start:sweep:` | takes points, keeps the SVG state: `pathCurrentX` and `pathCurrentY`, `previousCallX` and `previousCallY`, and the control point a smooth curve reflects, `previousCallControlX` and `previousCallControlY`, with the kind of curve that left it, `previousCallCurve` |
| `basic…` | `basicCubicBezierToX:y:control1X:y:control2X:y:` | takes numbers, applies the transformation, decides how many hops the curve needs |
| `prim…` | `primLineFromX:y:toX:y:hops:incrementX:incrementY:` | walks the figure in sub-pixel hops; the only layer that writes the buffers |
| end of path | `do_ClosePath`, `finishPath:` | closes the figure if asked, grows the blend box, then blends |

The `prim` layer is `subclassResponsibility` in `VectorEngineAbstract`: the abstract class owns the
path state and the geometry, and a concrete engine owns the pixels. There are four of them —
`primLineFromX:y:toX:y:hops:incrementX:incrementY:`,
`primQuadraticBezierFromX:y:toX:y:controlX:y:hops:`,
`primCubicBezierFromX:y:toX:y:control1X:y:control2X:y:hops:` and
`primArcCenterX:centerY:radiusX:radiusY:start:rotationCos:rotationSin:hops:angleDelta:`.

## 3. The buffers — `VectorGraphics-Engine`

`VectorEnginePixel` allocates one slot a pixel in each of two buffers, every time a `Form` is
installed. Width and height come from the target `Form`, so a resize means a new buffer.

| Buffer | In `VectorEngineSubPixel` | In `VectorEngineWholePixel` | Holds |
|---|---|---|---|
| `alphaMask` | `WordArray`, one 32-bit word a pixel | `ByteArray`, one byte a pixel | distance from the figure, as coverage: `16r7F` is an opaque centre, `16r00` is fully transparent |
| `edgeCounts` | `WordArray` | `ByteArray` | the winding number a fill is decided by, as a signed byte |

In the sub-pixel engine the three channel bytes of a word are little-endian, so byte 1 is blue,
byte 2 green and byte 3 red. `WordArray >> bytesAt:` and `WordArray >> bytesAt:put:` are how the
engine reads and writes one pixel as four bytes, and both are extension methods of this package —
as are `Bitmap >> bytesAt:`, `ByteArray >> bitAt:bitPosition:`, `Character class >> utf8BytesOf:`
and `Character class >> evaluate:withUtf8BytesOf:`. Fourteen such methods on base classes belong
to this package; none of them may be moved upstream without a reason, and none of them is a patch
of existing behaviour.

Four more numbers are precomputed per stroke by
`VectorEnginePixel class >> computeStrokeRadii:antiAliasingWidth:`, which answers the dilated half
width `(strokeWidth + antiAliasingWidth) / 2`, its square, and the **signed** square of the eroded
half width `(strokeWidth - antiAliasingWidth) / 2`. The sign is the point: a stroke thinner than
the anti-aliasing width has a negative eroded radius, so no pixel of it is ever fully opaque.
The anti-aliasing width itself is a class decision — 1.4 in `VectorEngineSubPixel`, 1.7 in
`VectorEngineWholePixel`, 1.0 as the default of `VectorEngineAbstract`.

## 4. The anti-aliasing algorithm — `VectorGraphics-Engine`

Vuletich prefiltering: a figure is walked rather than scanned, and every hop writes coverage
around itself.

1. The `prim` layer walks the figure in hops smaller than a pixel, `hopsPerPixel` of them to the
   pixel.
2. Each hop calls `updateAlphasForX:y:`, which writes every pixel within the dilated half width of
   the hop, comparing the squared distance against the two squared radii of section 3 and keeping
   the larger coverage already there.
3. Each hop calls `updateEdgesAndBoundsForX:y:`, which records a crossing in `edgeCounts` whenever
   the walk changes pixel row — `VectorEngineSubPixel >> updateEdgeCountAtX:y:` is that step, and
   it keeps `prevYTruncated` to know. A crossing left of the clip rectangle is counted at its left
   edge instead, which both keeps the winding number right and avoids writing outside the buffer.
4. `finishPath:` closes the figure if asked, grows the blend box by the dilated half width and by
   `blendHorizontalExpansion`, folds that box into the morph bounds, and only then intersects it
   with the clip rectangle.
5. A blend pass walks the blend box row by row, accumulates the winding number along the row,
   decides inside or outside, and writes the colours into the target `Form`.

**The buffers are consumed by the blend.** The pass writes zero into `alphaMask` and `edgeCounts`
at every pixel it visits, because the next path has to start from a clean buffer and clearing the
whole buffer would cost more than the drawing. So a buffer inspected after a completed drawing is
all zeros; the Buffers view of `VectorEnginePixel` says so, and its example walks a path without
blending it.

## 5. The two concrete engines — `VectorGraphics-Engine`

| | `VectorEngineSubPixel` | `VectorEngineWholePixel` |
|---|---|---|
| Memory | four bytes a pixel in each buffer | one byte a pixel |
| Decides | per colour channel, at three x positions `subPixelDelta` apart (0.25 of a pixel) | once a pixel |
| Blend hook | `blendFillOnlyAtX:y:pixelIndex:redIsInside:greenIsInside:blueIsInside:` | `blendFillOnlyAtX:y:pixelIndex:isInside:` |
| Horizontal expansion | `subPixelDelta`, since the red and blue samples sit outside the pixel | none |
| Use it for | an ordinary display, where three times the horizontal resolution is free | a high-DPI display, where it is not worth four times the memory |

Both are subclasses of `VectorEnginePixel`, so the path state, the bounds and the stroke radii are
written once.

## 6. Stroke, fill, and the passes they need — `VectorGraphics-Engine`

`strokeWidth:color:fillColor:do:` is the one entry a client should use, and it decides how many
passes the figure needs before any pixel is touched:

- no stroke colour, a transparent stroke colour, or a zero width, and it is `fillColor:do:` alone;
- no fill colour or a transparent one, and it is `strokeWidth:color:do:`;
- a stroke thinner than the anti-aliasing width, in a colour different from the fill, and it draws
  twice — the fill first, then the stroke — because one pass cannot keep two colours apart inside
  a band narrower than the filter.

The blend hooks follow the same three cases: `blendFillOnly`, `blendStrokeOnly` and
`blendStrokeAndFill`.

## 7. The canvas and the two engines — `VectorGraphics-Engine`

`VectorCanvas` is independent of Morphic: in Cuis it stood in for `Canvas` and was handed to the
morph tree, and that inheritance was dropped here because Morphic is not a target of this project.
It holds **two** engines: `engine`, which draws, and `boundsFinderEngine`, which measures.
`updatingMorphBoundsDo:` swaps the second in for the duration of a block and restores it in an
`ensure:`, so a caller can ask what a drawing would cover without painting it, and
`measuredMorphBounds` answers the box afterwards.

The measuring engine is a `VectorEngineBoundsFinder`, built by `setForm:` beside the drawing one.
It is a subclass of `VectorEnginePixel` and inherits every `prim…` walk and the whole of
`finishPath:`, so the box it answers is the box the drawing engine reports for the same commands,
not an estimate. What it overrides is only the writing: `updateAlphasForX:y:` writes no coverage,
`updateEdgesAndBoundsForX:y:` keeps the blend box and counts no edge, and `blendPath` runs no blend
pass, so a finder owns no buffer at all where a painting engine of the same size owns two arrays of
width times height. The margin `finishPath:` adds comes from the anti-aliasing width and the
horizontal expansion, and both differ between the whole-pixel and the sub-pixel engine, so the
finder takes them from the engine it stands in for through `mirror:`; `doSubPixelAntiAliasing`
mirrors it again after replacing that engine. `updatingMorphBoundsDo:` resets the finder's bounds
on entry, so each block measures its own drawing.

`VectorCanvas class >> onForm:` installs a `VectorEngineWholePixel`, so a canvas is one byte a
pixel in each buffer unless the engine is replaced by hand.

`morphBoundsAfterDraw` answers what the last drawing actually covered, in device space and before
any clipping. It is valid only straight after the drawing. The name is the one the Cuis port used,
where a morph stored that box as its own bounds; here it is simply the box a drawing touched.

The engine keeps no morph identity, although the Cuis original does: nothing in a Pharo image answers
the id it asks a morph for, and the buffer would cost every painted pixel a write.
`VectorEngineAbstractTest >> testTheEngineKeepsNoMorphIdentityState` holds that.

`setClipRect:` is in device coordinates and its convention is worth stating once: the rectangle
includes its left and top and excludes its right and bottom, so `clipRect:` keeps
`right - 1` and `bottom - 1` as the last pixel it draws.
## 8. Text: two routes to a glyph — `VectorGraphics-Text`

A glyph can be drawn as a figure or stamped as a picture, and the package does both.

**The vector route**, which is what this engine exists for:
`VectorEngineAbstract >> displayUtf8:at:trueTypeFont:color:scaleX:scaleY:` reads the contour data
of the font through `TTFontDescription >> glyphRecordAt:`, at a position
`contourDataIndexesByUtf8` answers, and walks it as quadratic Béziers inside one `fillColor:do:`. No
`TTGlyph` object is built at draw time: a `TTGlyphRecord` is a position in the flat contour data, and
the one reader of its layout. The scale is `1.0 /`
`TTFontDescription >> letterMTopSideBearing`, so a font is normalised by the height of its own
letter M, and the point size multiplies that. A byte with no entry in the map reads the unknown
glyph, and the continuation bytes of an unmapped code point are skipped, so one unmapped character
draws one unknown glyph rather than one per byte.

**The Form route**, which exists for anything blitting glyphs:
`TTFontDescription >> formGlyphForUtf8Byte1:byte2:byte3:byte4:pixelSize:` draws one glyph into a
`Form` and answers a `FormGlyph`, which carries that `Form` with its offsets and advance width.
`TrueTypeFont >> glyphAtUtf8Byte1:byte2:byte3:byte4:` is the cache in front of it.

## 9. Reading a font — `VectorGraphics-TrueType`

```
TTFontReader class >> readTTFFrom:    raw .ttf bytes
    → TTFontDescription               one face: contour data, metrics, name strings
        → TTGlyph                     one glyph: bounds, contours, advance width
            → TTContourConstruction   parse time only: points and their control flags
                → Int16PointArray     the coordinates, signed 16-bit, two per element

FontFamily                            registry, class-side, by family name
    → TrueTypeFontFamily              the faces of one family, by emphasis
        → TrueTypeFont                one family at one point size
            → FormGlyph               one glyph pre-rendered into a Form
```

Two details the chain depends on:

- `TTContourConstruction >> quadraticBeziersDo:` is where the TrueType flags become geometry: two
  consecutive end points are a straight segment, an end point and a control point and an end point
  are one quadratic Bézier, and two consecutive control points have an implied end point halfway
  between them. `TTGlyph >> addContourDataTo:tx:` writes the result into the flat contour data the
  vector route reads back through `TTGlyphRecord`.
- A composite glyph holds indexes rather than contours until
  `TTGlyph >> replaceIndexesByComponentGlyphsIn:` resolves them, and `TTGlyph >> isComposite`
  answers whether it had any.
- An OpenType font states its outlines in a `CFF ` table instead of `glyf`, and
  `TTFontReader class >> holdsTrueTypeOutlines:` is the one place that decides which route a
  file takes. `TTCffTableParser` reads everything the table says about the font, and one
  `TTCffGlyph` a glyph interprets its Type 2 charstring the first time somebody asks for its
  shape: `TTCffCharstringInterpreter` runs the charstring against `TTCffOutlineBuilder`, a cubic
  becomes the quadratics of `TTCffCubic`, and `TTCffContour` segments come out as the contours of
  an ordinary `TTGlyph`, whose box is computed from its points because CFF states none. So no
  method of `TTGlyph` may read the state of a glyph behind its own accessors, which
  `TTGlyphTest >> testOnlyTheGetterOfAnInstanceVariableReadsItDirectly` pins. A CID-keyed font
  is rejected with `#cidKeyedFont`, and the CFF2 table of a variable font is not read.

- The records themselves belong to a glyph source rather than to the face.
  `TTGlyphSource class >> on:count:indexToLocFormat:` asks
  `TTFontReader class >> holdsTrueTypeOutlines:` which format the file carries and answers a
  `TTGlyfGlyphSource` or a `TTCffGlyphSource`. Both answer `glyphCount`, `glyphAt:` and
  `outlineOfGlyphAt:`, so `VGFontFace` holds one source, memoises the outlines it has been
  asked for, and names neither format. The flags and the lengths of a composite glyph record
  are class-side constants of `TTGlyfGlyphSource`, because only the glyf route reads them.

## 10. The three caches, and who clears them — `VectorGraphics-TrueType`

| Cache | Lives in | Cleared by |
|---|---|---|
| the available families | the `AvailableFamilies` class variable of `FontFamily` | `FontFamily class >> releaseClassCachedState` |
| the faces of one family, by emphasis | the `ttFontDescriptionsByEmphasis` instance variable of `TrueTypeFontFamily` | `TrueTypeFontFamily >> clearCache` |
| one rendered `FormGlyph` per code point | the `glyphFormsByUtf8` instance variable of `TrueTypeFont`, a four-level tree 64 wide, one level a UTF-8 byte | `TrueTypeFont >> releaseCachedState`, which also walks the derivative fonts |

A reader who misses the last one renders every glyph of every frame again.

## 11. SVG path data — `VectorGraphics-Paths`

`SVGPathParser class >> parse:` reads a `d` attribute into a sequence of `PathCommand` instances,
with `SVGNumberStream` doing the lexing. `PathCommand class >> classFor:` maps the letter to the
class — `PathMoveToCommand` for M, `PathLineToCommand` for L, `PathLineToHCommand` for H,
`PathLineToVCommand` for V, `PathCurveToCommand` for C, `PathCurveToSmoothCommand` for S,
`PathQuadraticCurveToCommand` for Q, `PathQuadraticCurveToSmoothCommand` for T, `PathArcCommand`
for A and `PathCloseCommand` for Z — and `PathCommand class >> from:stream:` builds one. A lower
case letter means relative coordinates, which the instance keeps in
`PathCommand >> coordinatesAreRelative`.

Each instance then drives a canvas through `runOn:`, which is the only thing the commands know
about drawing. `VectorCanvas >> runPathCommands:` runs a whole sequence.

## 12. Costs and traps — all four packages

- **This engine is slow.** On an 800 by 600 frame of twelve cards the whole of it takes about 2149
  ms where Cairo takes under 2 ms, and nearly all of that is the hop walk and the blend. It is
  correct and self-contained, not fast.
- **The buffers are empty after a drawing**, as section 4 says. Inspect them during a path, not
  after one.
- **The vector route re-walks the contour data on every draw.** Only the `Form` route is cached.
- **A buffer belongs to one `Form` size.** Installing a `Form` reallocates both buffers, and an
  engine kept across a resize would index the old width.
- **The clip rectangle excludes its right and bottom edge**, while the engine's `clipRight` and
  `clipBottom` are the last pixel drawn. An off-by-one here shows as a one-pixel seam between
  sibling morphs.

## 13. Where to look in the image — all four packages

Every claim above can be opened. Each view is one click from an example, and each example
rebuilds its subject every call.

| View | Example that feeds it | Shows |
|---|---|---|
| `VectorEnginePixel >> inspectorBuffers:` | `VectorCanvasExamples class >> engineDuringAFillPath` | both buffers during a path, counted rather than described |
| `VectorEngineAbstract >> inspectorPathState:` | the same example | the path state and the bounds of the last drawing |
| `VectorCanvas >> inspectorTarget:` | `VectorCanvasExamples class >> canvasAfterADrawing` | the target form, which engine draws and which measures |
| `VectorEngineBoundsFinder >> inspectorMeasurement:` | `VectorCanvasExamples class >> boundsFinderAfterMeasuringATriangle` | the box measured, the margins mirrored from the painting engine, and that nothing was painted and no buffer allocated |
| `TTGlyph >> inspectorContours:` | `TrueTypeExamples class >> glyphWithContours` | each contour, with its straight segments and its quadratic Béziers counted by the drawing rule itself |
| `TTGlyph >> inspectorGlyph:` | the same example | the glyph as `VectorCanvas` really fills it |
| `TTFontDescription >> inspectorGlyphMap:` | `TrueTypeExamples class >> glyphMap` | every code point the font maps, with the record it points at |
| `TTFontDescription >> inspectorMapDensity:` | the same example | what that map costs in floats and index entries |
| `TTCffGlyph >> inspectorRecord:` | `TrueTypeExamples class >> cffGlyphRecordNotYetDrawn` | what is known of a lazy glyph, read without drawing it |
| `TTCffCharstringInterpreter >> inspectorContours:` | `TrueTypeExamples class >> cffGlyphInterpreter` | the contours a Type 2 charstring draws, segment by segment |
`VectorGraphicsDocumentationTest` holds this document and those artefacts to the code: every name
written in backticks here must exist, every example must run, every view must build from its
example, and no view may change what it inspects. It is abstract, and its four concrete
subclasses — `VGEngineDocumentationTest`, `VGPathsDocumentationTest`,
`VGTrueTypeDocumentationTest` and `VGTextDocumentationTest` — each name one package, so every
package's own examples, views and package comment are gated by its own suite, and this document
is read by all four.

## 14. The same facts, drawn from the code — the documentation group

This document is prose, and prose drifts. The facts of sections 8 to 10 are also declared on the
classes themselves, as pragmas on the accessors that hold them, and the documentation group draws
a reader a picture from those declarations rather than from this file:

```smalltalk
Metacello new
	baseline: 'VectorGraphics';
	repository: 'github://rvillemeur/VectorGraphics:main/src';
	load: 'documentation'.
```

It installs four tabs on the inspector of every package of this project — *Neighbours*, the project
with that package filled apart from the rest; *Components*, the six parts of the font route rather
than its classes; *Architecture*, the classes of the package and what each holds; and *Where to
start*, those classes in reading order. The entry points a package's manifest declares head that
last list, in the order they are declared, which is the one place in the documentation where the
author's intention beats a formula.

Five packages take part: the four of the font route, each declaring its own entry points in a
class-side `archDocEntryPoints` on its manifest, and the documentation package that reads them.
The group is not loaded by the default one, and nothing of this project names it, so the pictures
cost nothing to an image that does not ask for them. The `Reading the font route` section of
`README.md` says what each tab shows and where the declarations live.

## 15. The layers above — canvas, Bloc and Vulkan

### The canvas

`VGCairoImageSurface` and `VGCairoContext` answer the selectors of `AeCairoImageSurface` and
`AeCairoContext`. Their prefix says what they stand in for: Cairo.

A surface owns a `VGDisplayList`, and every context drawing on it records there, so two contexts on
one surface draw in the order their calls were made. A context never rasterises. A backend drains the
list through `drainInto:`: `VGSoftwareBackend` rasterises it with the engine of sections 1 to 7,
`VGVulkanBackend` fills it on the device. When the device fails, the same list is replayed on the
software backend, for the whole frame.

| Package | Owns |
|---|---|
| `VectorGraphics-Canvas` | The surface, the context, the display list and the paints. Calls no renderer |
| `VectorGraphics-Canvas-Geometry` | `VGPath` and `VGCairoMatrix`. Depends on nothing |
| `VectorGraphics-Canvas-Fonts` | A face at a size, its glyph atlas and the extents. Needs no renderer |
| `VectorGraphics-Canvas-Raster` | The software backend, the stroker, the mesh and the blur |
| `VectorGraphics-Reflection` | `VGCairoReferenceScanner`, which reads what a package really names |

### The Bloc backend

`VGRenderer` is a `BARenderer`; a user picks it with `BlHostRenderer preferableClass: VGRenderer`.
`VGCanvas` is an `AeCanvas` that overrides the methods building a backend object. Its superclass
`VGFontCanvas`, in `VectorGraphics-Bloc-Text`, knows how a glyph is drawn, and `VGAeCanvas` is the
sibling that draws the same glyphs on real Cairo.

`VGFontManager` answers Bloc's fonts with no FreeType. `VGFontEngine install` poses it, and
`VGFontEngine uninstall` gives the image back.

Bloc measures a paragraph during layout, before any frame exists. The canvas answering those
measurements is `VGOffscreen instance textMeasurer`.

### The Vulkan backend

The display list is binned into tiles and filled by a SPIR-V kernel compiled through PharoVulkan. By
default the pixels are read back into the surface. `VGVulkanPresentHost` is the opt-in route that
shows them from the device, with no read-back.
