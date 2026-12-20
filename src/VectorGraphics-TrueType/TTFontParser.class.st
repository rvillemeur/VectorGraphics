"
Abstract base class for TrueType table parsers.

Each concrete subclass parses one named TrueType table from a TTFontTableDirEntry cursor and
returns structured data via a single `process` method. TTFontReader creates the appropriate
subclass for each table, passes it the entry (and any inter-stage inputs), and calls `process`.

## Protocol
  `TTXxxTableParser on: entry` — factory constructor (shared by most subclasses)
  `process` — parse the table; return type is subclass-specific

## Subclasses
  TTHeadTableParser  — 'head': bounds, unitsPerEm, indexToLocFormat
  TTMaxpTableParser  — 'maxp': glyph count
  TTHheaTableParser  — 'hhea': ascent, descent, lineGap, numHMetrics
  TTNameTableParser  — 'name': font name strings
  TTCmapTableParser  — 'cmap': Unicode character map (subtable selection + format parsing)
  TTLocaTableParser  — 'loca': glyph offset array (needs indexToLocFormat + nGlyphs)
  TTGlyfTableParser  — 'glyf': TTGlyph array (needs nGlyphs + loca offsets)
  TTHmtxTableParser  — 'hmtx': advance widths + side bearings (mutates glyphs array)
  TTKernTableParser  — 'kern': kern pairs (handles both Windows and OSX table variants)

## Utility (class-side)
  `selectGlyphFor:from:glyphs:unknownGlyph:` — Unicode glyph substitution for dash/star;
  not table-specific, kept here for discoverability.
"
Class {
	#name : 'TTFontParser',
	#superclass : 'Object',
	#instVars : [
		'entry'
	],
	#category : 'VectorGraphics-TrueType-Reading',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Reading'
}

{ #category : 'architecture' }
TTFontParser class >> archRelations [
	"What an instance of me holds, declared here because I expose no accessor for it: the
	 directory entry of the one table I parse, which is also a read stream over the font's
	 bytes positioned at that table. Each row is the role, the multiplicity, the target and
	 the opposite; nil names no opposite.
	 The entry is given at creation, by on:, so every parser has one. A subclass inherits this
	 row, which is the truth about each of them: every table parser holds the entry it reads."

	^ #( #( #entry #one #TTFontTableDirEntry nil ) )
]

{ #category : 'constants' }
TTFontParser class >> glyphSubstitutions [
	"The code points asked for in place of another: a wide minus for an ASCII dash, a centered
	 asterisk for an ASCII star. A substitution source has no glyph of its own in the
	 character map, so whoever walks the map has to ask for these keys as well."

	^ Dictionary newFrom: {
			  ($- codePoint -> 16r2212).
			  ($* codePoint -> 16r2217) }
]

{ #category : 'instance creation' }
TTFontParser class >> on: anEntry [

	^ self new initWithEntry: anEntry
]

{ #category : 'glyph selection' }
TTFontParser class >> selectGlyphFor: codePoint from: aCharacterMap glyphs: glyphs unknownGlyph: unknownGlyph [
	"Select the best glyph for codePoint. Substitutes the code points glyphSubstitutions
	 declares — a wide minus for the ASCII dash, a centered asterisk for the ASCII star.
	 Falls back to the original codePoint if the preferred substitute is absent from the
	 font."

	| preferredCodePoint g |
	preferredCodePoint := self glyphSubstitutions
		                      at: codePoint
		                      ifAbsent: [ codePoint ].
	g := glyphs
		     at: (aCharacterMap glyphIdAt: preferredCodePoint) + 1
		     ifAbsent: [ unknownGlyph ].
	g == unknownGlyph ifTrue: [
		g := glyphs
			     at: (aCharacterMap glyphIdAt: codePoint) + 1
			     ifAbsent: [ unknownGlyph ] ].
	^ g
]

{ #category : 'initialization' }
TTFontParser >> initWithEntry: anEntry [

	entry := anEntry
]

{ #category : 'parsing' }
TTFontParser >> process [

	^ self subclassResponsibility
]
