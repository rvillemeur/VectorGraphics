# Fonts carried in this repository

A font here is a fixture: the suite and the examples read it so that a fact about a real font is
stated by a real font, and not only by bytes a test wrote by hand. Nothing in the rasteriser reads
these files, and no production class knows the directory exists. Where a *platform* keeps its fonts
is a separate question, stated in `TTFontCatalogue class >> defaultFontDirectories` and nowhere
else; `VGArchitectureTest >> testOnlyTheFontCatalogueNamesAPlatformFontDirectory` holds that rule.

## DroidSansJapanese.ttf

| | |
|---|---|
| Version | 1.20 |
| Copyright | Digitized data copyright Google Corporation © 2009 |
| Licence | Apache License, Version 2.0 — the text is in `LICENSE-Apache-2.0.txt` beside it |
| Size | 1173140 bytes |
| SHA-256 | `935867c21b8484c959170e62879460ae9363eae91f9b35e4519d24080e2eac30` |

Why this font. Its character map has one subtable, of platform 3, encoding 10, **format 12**, the
segmented coverage a font needs once it maps code points above U+FFFF. It maps 6619 code points out
of a map 65440 long and holds no Latin at all — its first group starts at U+203E — so it is also the
case where a reader that assumed a Latin font would answer nothing.

What reads it:

- `TTFontParserTest >> testTheCarriedFormatTwelveFontMapsItsCodePoints` reads it through
  `TTFontReader` and `TTCmapTableParser` and holds the map to its figures. The two format-12 tests
  beside it build their bytes by hand, which says what the parser does with a shape; this one says
  the shape occurs.
- `TrueTypeExamples class >> characterMapOfAFormatTwelveFont` is the one click a reader gets.

Both find the file through the Iceberg checkout rather than through a path written in the source, so
an image that loaded this project from Metacello has no copy of it. The test skips there and the
example answers nil behind `<needsAFixtureThisImageMayLack:>`.

## SourceSerif4-Regular.otf

| | |
|---|---|
| Version | 4.005 (release 4.005R of 2023-01-20) |
| Copyright | Copyright 2014 - 2023 Adobe (http://www.adobe.com/), with Reserved Font Name 'Source' |
| Licence | SIL Open Font License, Version 1.1 — the text is in `LICENSE-OFL-1.1-SourceSerif.txt` beside it |
| Size | 241392 bytes |
| SHA-256 | `edf160d0d584deee8a3bb2c3371b2a7624ca63580fbe02c57c1f4c91e84d8787` |

Why this font. Its outlines are **Type 2 charstrings in a `CFF ` table**, the OpenType shape this
reader reads, and it holds no `glyf` table and no `CFF2` one at all. The extension alone was never
the rule: the `.otf` files a distribution installs can all be `CFF2`, a different format this reader
does not read, and `Cantarell-VF.otf` — the only `.otf` of the machine this project was written on —
is such a font. Until this file landed, every gate and every example of the CFF reader stood down on
a machine like that. It is a static instance of the text optical size, 1464 glyphs, which is the
smallest file of the release that still carries a whole Latin face.

What reads it:

- `TTCffGlyphSourceTest >> testTheCarriedOpenTypeFontReadsItsCharstrings` holds the figures: the
  `CFF ` table with no `glyf` and no `CFF2` beside it, 1464 glyphs, and two contours in the outline
  of glyph 5. The other tests of that class read the bytes `VGFontBytesFixture` assembles, which say
  what the reader does with a shape; this one says the shape occurs in a real font.
- `TrueTypeExamples class >> openTypeFontPath` answers it, so everything that asks for an OpenType
  font reads the carried file first and scans the machine's own fonts only in an image that has no
  checkout. `TTReachableFonts class >> openTypeFontFile` is how the gates ask.
- `TrueTypeExamples class >> cffGlyphSource` is the one click a reader gets.
- `TTFontReaderTest >> testAnOpenTypeFontThisImageReachesIsReadIntoADescription` and
  `TTFontMetadataReaderTest >> testAnOpenTypeFontThisImageReachesIsNamedAndNotRejected` ran only on
  a machine with such a font installed; they run wherever a checkout is.

- `VGScaledFontExamples class >> openTypeFontFile`, the scaled-font layer of the canvas, asks
  `openTypeFontPath` the same question and keeps only its own: whether a face is built from the
  file. That is why `VectorGraphics-Canvas-Fonts-Examples` names
  `VectorGraphics-TrueType-Examples`. With it, `VGCairoTextTest >> testAnOpenTypeFontThisImageReachesDrawsItsGlyphs`
  draws the letter a of this font instead of standing down.

## What is still missing

Nothing. Both fixtures this project asked for are carried here. `doc/FONT-ARCHDOC-PLAN.md` §11 holds
the story of each.
