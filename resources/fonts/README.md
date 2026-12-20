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

## What is still missing

An `.otf` holding a `CFF ` table of **Type 2** charstrings, for the twelve `TTCff…` classes and for
the OpenType gates of the reader, of the metadata reader and of the scaled-font layer. The extension
is not the rule: a distribution's `.otf` files can all hold `CFF2`, a different format this reader
does not read. Until such a file is carried here, three tests skip with
`TTInstalledFonts class >> noCffFontInstalledReason` and two examples answer nil.
`doc/FONT-ARCHDOC-PLAN.md` §11 holds the whole of that story.
