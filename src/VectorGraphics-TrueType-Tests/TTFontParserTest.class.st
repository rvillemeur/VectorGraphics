"
I hold the table readers of the TrueType parser, one table at a time, against bytes built here rather than against a font file.

Each test lays out the few fields of one table in a `ByteArray` with `putUShort:at:in:` and its siblings, then asserts what the reader makes of them: the units per em, the bounds and the index-to-location format from the font header; the ascent, the descent, the line gap and the metric count from the horizontal header; the glyph count from the maximum profile; the family name from the naming table; the glyph offsets from `loca`, which are stored halved in the short format and must be doubled; the advance widths from `hmtx`, where the last width read applies to every trailing glyph; and the kerning pairs, in both the Windows and the macOS layout of the same table.

The character map is read in its format 0 and format 6 shapes, and the subtable is chosen by platform: a font with no platform-zero subtable answers `nil` instead of guessing one.

Two tests are about fonts that are wrong rather than fonts that are unusual. A composite glyph whose arguments are not x and y values raises an error, which is the fault that used to open a debugger inside a font read. And the dash is chosen by preference: the wide minus when the face has one, the fallback when it has not.

Building the bytes by hand is the point. A fault in a reader can be stated as the one field that was misread, and the suite needs no font installed on the machine to run.
"
Class {
	#name : 'TTFontParserTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-TrueType-Tests-Tests',
	#package : 'VectorGraphics-TrueType-Tests',
	#tag : 'Tests'
}

{ #category : 'fixtures' }
TTFontParserTest >> bytesOfAFormatFourSubtableThroughAGlyphArray [
	"A cmap table of one Windows subtable of format 4, holding one segment from $F to $H with a
	 delta of 100 and a range offset of 2, whose glyph array states glyph 7 for $F, a hole for $G
	 and glyph 9 for $H. testCmapProcessReadsAFormatFourSegmentThroughItsGlyphArray writes the
	 same bytes out line by line, because what that test pins is the bytes themselves."

	| bytes |
	bytes := ByteArray new: 42.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 1 at: 3 in: bytes. "one subtable"
	self putUShort: 3 at: 5 in: bytes. "Windows platform"
	self putUShort: 1 at: 7 in: bytes. "basic multilingual plane"
	self putULong: 12 at: 9 in: bytes. "the subtable begins at byte 13"
	self putUShort: 4 at: 13 in: bytes. "format 4: segment mapping"
	self putUShort: 30 at: 15 in: bytes. "length, which the reader does not use"
	self putUShort: 0 at: 17 in: bytes. "language"
	self putUShort: 2 at: 19 in: bytes. "twice the segment count: one segment"
	self putUShort: 0 at: 21 in: bytes. "searchRange, which the reader skips"
	self putUShort: 0 at: 23 in: bytes. "entrySelector, which the reader skips"
	self putUShort: 0 at: 25 in: bytes. "rangeShift, which the reader skips"
	self putUShort: 72 at: 27 in: bytes. "the segment ends at $H"
	self putUShort: 0 at: 29 in: bytes. "reservedPad"
	self putUShort: 70 at: 31 in: bytes. "the segment starts at $F"
	self putShort: 100 at: 33 in: bytes. "the delta"
	self putUShort: 2 at: 35 in: bytes. "the glyph array begins right after this offset"
	self putUShort: 7 at: 37 in: bytes. "$F is drawn by glyph 7"
	self putUShort: 0 at: 39 in: bytes. "$G is a hole in the segment"
	self putUShort: 9 at: 41 in: bytes. "$H is drawn by glyph 9"
	^ bytes
]

{ #category : 'fixtures' }
TTFontParserTest >> characterMapOfSlots: anArray [
	"A VGCharacterMap over slots written by hand, named as the commonest subtable a desktop font
	 carries: segment mapping, Windows, the Basic Multilingual Plane. The tests that build their
	 slots directly are about the mapping and not about the subtable, so they all take the same
	 naming and say nothing about it."

	^ VGCharacterMap
		  mapping: anArray
		  format: TTCmapTableParser segmentMappingFormat
		  platform: TTCmapTableParser windowsPlatformId
		  encoding: TTCmapTableParser bmpEncodingId
]

{ #category : 'helpers' }
TTFontParserTest >> putShort: value at: pos in: bytes [

	"Write a signed 16-bit big-endian integer."

	| v |
	v := value < 0
		     ifTrue: [ value + 65536 ]
		     ifFalse: [ value ].
	bytes at: pos put: ((v bitShift: -8) bitAnd: 255).
	bytes at: pos + 1 put: (v bitAnd: 255)
]

{ #category : 'helpers' }
TTFontParserTest >> putULong: value at: pos in: bytes [

	"Write an unsigned 32-bit big-endian integer."

	bytes at: pos     put: ((value bitShift: -24) bitAnd: 255).
	bytes at: pos + 1 put: ((value bitShift: -16) bitAnd: 255).
	bytes at: pos + 2 put: ((value bitShift: -8)  bitAnd: 255).
	bytes at: pos + 3 put: (value bitAnd: 255)
]

{ #category : 'helpers' }
TTFontParserTest >> putUShort: value at: pos in: bytes [

	"Write an unsigned 16-bit big-endian integer."

	bytes at: pos put: ((value bitShift: -8) bitAnd: 255).
	bytes at: pos + 1 put: (value bitAnd: 255)
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testAFormatFourSegmentNamesItsCodesItsDeltaAndWhetherItMapsByDeltaAlone [
	"The four fields a format 4 subtable stores per segment, under their own names, and the one
	 question the glyph arithmetic asks of them: a range offset of zero means the segment maps a
	 code point by its delta and reads no glyph array at all."

	| byDelta throughTheArray |
	byDelta := TTCmapFormatFourSegment new
		           startCode: 65;
		           endCode: 66;
		           delta: -20;
		           rangeOffset: 0;
		           yourself.
	throughTheArray := TTCmapFormatFourSegment new
		                   startCode: 70;
		                   endCode: 72;
		                   delta: 100;
		                   rangeOffset: 2;
		                   yourself.
	self assert: byDelta startCode equals: 65.
	self assert: byDelta endCode equals: 66.
	self assert: byDelta delta equals: -20.
	self assert: byDelta rangeOffset equals: 0.
	self assert: byDelta mapsByDeltaAlone.
	self deny: throughTheArray mapsByDeltaAlone.
	self assert: throughTheArray codePointCount equals: 3.
	self
		assert: (throughTheArray codePoints collect: [ :each | each ]) asArray
		equals: #( 70 71 72 )
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testAFormatFourSegmentPrintsItsRangeAndHowItMaps [
	"A segment is read in a list of hundreds, so it says its range and which of the two ways it
	 maps. The code points are printed in hexadecimal, which is how a font's documentation and
	 the Unicode standard write them."

	self
		assert: (TTCmapFormatFourSegment new
				 startCode: 65;
				 endCode: 90;
				 delta: -20;
				 rangeOffset: 0;
				 yourself) printString
		equals: 'U+0041..U+005A by delta -20'.
	self
		assert: (TTCmapFormatFourSegment new
				 startCode: 16r3042;
				 endCode: 16r3042;
				 delta: 100;
				 rangeOffset: 2;
				 glyphArrayBase: 37;
				 yourself) printString
		equals: 'U+3042..U+3042 through its glyphs at 37'
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapNameTablesNameEveryFormatPlatformAndEncodingTheParserKnows [
	"The words a reader is shown for a subtable live beside the numbers they name. Each table
	 names exactly the ids this parser knows: the four formats it dispatches on, the two
	 platforms it accepts, and the three encodings those platforms carry. A number absent from
	 a table is one VGCharacterMap has no word for, and shows as the number it is."

	self
		assert: TTCmapTableParser formatNames keys asSortedCollection asArray
		equals: { 
				TTCmapTableParser byteEncodingFormat.
				TTCmapTableParser segmentMappingFormat.
				TTCmapTableParser trimmedTableFormat.
				TTCmapTableParser segmentedCoverageFormat } asSortedCollection asArray.
	self
		assert: TTCmapTableParser platformNames keys asSortedCollection asArray
		equals: { 
				TTCmapTableParser unicodePlatformId.
				TTCmapTableParser windowsPlatformId } asSortedCollection asArray.
	self
		assert: TTCmapTableParser encodingNames keys asSortedCollection asArray
		equals: { 
				TTCmapTableParser bmpEncodingId.
				TTCmapTableParser prcEncodingId.
				TTCmapTableParser everyPlaneEncodingId } asSortedCollection asArray.
	self
		assert: (TTCmapTableParser formatNames
				 at: TTCmapTableParser segmentedCoverageFormat)
		equals: 'segmented coverage'.
	self
		assert: (TTCmapTableParser platformNames
				 at: TTCmapTableParser windowsPlatformId)
		equals: 'Windows'.
	self
		assert: (TTCmapTableParser encodingNames
				 at: TTCmapTableParser everyPlaneEncodingId)
		equals: 'Unicode, every plane'
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessAnswersAMapThatNamesItsSubtable [
	"A character map read out of a font is not a bare array of slots: it knows which subtable it
	 came from. The parser is the only object that knows all three facts at once — the format word
	 it dispatched on, and the platform and the encoding of the pair it preferred — so it is the
	 parser that states them, and a reader of the map never has to go back to the font to ask."

	| bytes entry map |
	bytes := ByteArray new: 52.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 1 at: 3 in: bytes. "one subtable"
	self putUShort: 3 at: 5 in: bytes. "platform 3: Windows"
	self putUShort: 10 at: 7 in: bytes. "encoding 10: Unicode, every plane"
	self putULong: 12 at: 9 in: bytes. "the subtable follows this header"
	self putUShort: 12 at: 13 in: bytes. "format 12"
	self putUShort: 0 at: 15 in: bytes. "reserved"
	self putULong: 40 at: 17 in: bytes. "length"
	self putULong: 0 at: 21 in: bytes. "language"
	self putULong: 2 at: 25 in: bytes. "two groups"
	self putULong: 65 at: 29 in: bytes.
	self putULong: 66 at: 33 in: bytes.
	self putULong: 7 at: 37 in: bytes.
	self putULong: 300 at: 41 in: bytes.
	self putULong: 300 at: 45 in: bytes.
	self putULong: 20 at: 49 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	map := (TTCmapTableParser on: entry) process.
	self assert: map class equals: VGCharacterMap.
	self assert: map format equals: TTCmapTableParser segmentedCoverageFormat.
	self assert: map platform equals: 3.
	self assert: map encoding equals: 10.
	self assert: (map glyphIdAt: 65) equals: 7.
	self assert: (map glyphIdAt: 300) equals: 20.
	self assert: (map glyphIdAt: 0) equals: 0
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessFallsBackOnASubtableItCanReadWhenThePreferredOneIsOfAnUnknownFormat [
	"Droid Sans Fallback carries two Windows subtables: encoding 10, Unicode over every plane,
	 in format 12, and encoding 1, the Basic Multilingual Plane, in a format this parser reads.
	 Encoding 10 maps more code points, so it is preferred, but a format nobody here reads
	 answers nothing: the reader then goes on down its order of preference instead of rejecting
	 a font whose second subtable it understands."

	| bytes entry cmap |
	bytes := ByteArray new: 40.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 2 at: 3 in: bytes. "two subtables"
	self putUShort: 3 at: 5 in: bytes. "platform 3: Windows"
	self putUShort: 10 at: 7 in: bytes. "encoding 10: Unicode, every plane"
	self putULong: 20 at: 9 in: bytes. "its subtable, at byte 21"
	self putUShort: 3 at: 13 in: bytes. "platform 3: Windows"
	self putUShort: 1 at: 15 in: bytes. "encoding 1: Unicode BMP"
	self putULong: 28 at: 17 in: bytes. "its subtable, at byte 29"
	self putUShort: 12 at: 21 in: bytes. "format 12: a format this parser does not read"
	self putUShort: 0 at: 23 in: bytes. "its reserved half of the length"
	self putULong: 16 at: 25 in: bytes. "its length"
	self putUShort: 6 at: 29 in: bytes. "format 6"
	self putUShort: 12 at: 31 in: bytes. "length"
	self putUShort: 0 at: 33 in: bytes. "language"
	self putUShort: 0 at: 35 in: bytes. "firstCode"
	self putUShort: 1 at: 37 in: bytes. "entryCount"
	self putUShort: 42 at: 39 in: bytes. "the glyph of the first code point"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) process.
	self deny: cmap isNil.
	self assert: cmap slotCount equals: 1.
	self assert: (cmap glyphIdAt: 0) equals: 42
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessFindsUnicodePlatformSubtable [

	"2 subtables: platformID=3 (Windows) first, platformID=0 (Unicode) second.
	process seeks to the Unicode subtable and parses its format (format 6, 1 entry)."

	| bytes entry cmap |
	"Header: version(2) + nSubTables(2) = 4 bytes"
	"Subtable 1 record: pID=3, sID=1, offset=100 = 8 bytes → bytes 5-12"
	"Subtable 2 record: pID=0, sID=3, offset=20 = 8 bytes → bytes 13-20"
	"Format 6 data at byte 21 (offset 20 from initialOffset=1): format=6, length, version, firstCode=0, entryCount=1, glyph=42"
	bytes := ByteArray new: 32.
	self putUShort: 0   at: 1 in: bytes. "cmap version"
	self putUShort: 2   at: 3 in: bytes. "nSubTables"
	self putUShort: 3   at: 5 in: bytes. "subtable 1: pID=3"
	self putUShort: 1   at: 7 in: bytes. "subtable 1: sID=1"
	self putULong:  100 at: 9 in: bytes. "subtable 1: offset (won't be read)"
	self putUShort: 0   at: 13 in: bytes. "subtable 2: pID=0 (Unicode)"
	self putUShort: 3   at: 15 in: bytes. "subtable 2: sID=3"
	self putULong:  20  at: 17 in: bytes. "subtable 2: offset → byte 21 = 1+20"
	"Format 6 at bytes 21-32:"
	self putUShort: 6  at: 21 in: bytes. "format=6"
	self putUShort: 12 at: 23 in: bytes. "length (not used after reading)"
	self putUShort: 0  at: 25 in: bytes. "version (skip: 2)"
	self putUShort: 0  at: 27 in: bytes. "firstCode=0"
	self putUShort: 1  at: 29 in: bytes. "entryCount=1"
	self putUShort: 42 at: 31 in: bytes. "glyph index for code 1"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) process.
	self assert: cmap isNil not.
	self assert: cmap slotCount equals: 1.
	self assert: (cmap glyphIdAt: 0) equals: 42
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessIgnoresAFormatTwelveSubtableOfNoGroup [
	"A format 12 subtable claiming no group maps nothing, so the reader passes over it and tries
	 the next subtable the font carries — here a format 6 one of the Windows platform."

	| bytes entry cmap |
	bytes := ByteArray new: 48.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 2 at: 3 in: bytes. "two subtables"
	self putUShort: 3 at: 5 in: bytes.
	self putUShort: 10 at: 7 in: bytes. "the preferred one: Unicode, every plane"
	self putULong: 20 at: 9 in: bytes.
	self putUShort: 3 at: 13 in: bytes.
	self putUShort: 1 at: 15 in: bytes. "Unicode, basic multilingual plane"
	self putULong: 36 at: 17 in: bytes.
	self putUShort: 12 at: 21 in: bytes. "format 12, and then no group at all"
	self putUShort: 0 at: 23 in: bytes.
	self putULong: 16 at: 25 in: bytes.
	self putULong: 0 at: 29 in: bytes.
	self putULong: 0 at: 33 in: bytes.
	self putUShort: 6 at: 37 in: bytes. "format 6: trimmed table"
	self putUShort: 12 at: 39 in: bytes.
	self putUShort: 0 at: 41 in: bytes. "language"
	self putUShort: 65 at: 43 in: bytes. "first code point: $A"
	self putUShort: 1 at: 45 in: bytes. "one code point, mapped to glyph 42"
	self putUShort: 42 at: 47 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) process.
	self assert: (cmap glyphIdAt: 65) equals: 42
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessReadsAFormatFourSegmentThroughItsGlyphArray [
	"A segment of format 4 whose idRangeOffset is greater than zero reads its glyph out of the
	 array that follows the offsets, at a position the offset itself states. A glyph of zero
	 there maps to nothing and keeps glyph zero, rather than taking the segment's delta: a font
	 states a hole in a segment that way."

	| bytes entry cmap |
	bytes := ByteArray new: 42.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 1 at: 3 in: bytes. "one subtable"
	self putUShort: 3 at: 5 in: bytes. "Windows platform"
	self putUShort: 1 at: 7 in: bytes. "basic multilingual plane"
	self putULong: 12 at: 9 in: bytes. "the subtable begins at byte 13"
	self putUShort: 4 at: 13 in: bytes. "format 4: segment mapping"
	self putUShort: 30 at: 15 in: bytes. "length, which the reader does not use"
	self putUShort: 0 at: 17 in: bytes. "language"
	self putUShort: 2 at: 19 in: bytes. "twice the segment count: one segment"
	self putUShort: 0 at: 21 in: bytes. "searchRange, which the reader skips"
	self putUShort: 0 at: 23 in: bytes. "entrySelector, which the reader skips"
	self putUShort: 0 at: 25 in: bytes. "rangeShift, which the reader skips"
	self putUShort: 72 at: 27 in: bytes. "the segment ends at $H"
	self putUShort: 0 at: 29 in: bytes. "reservedPad"
	self putUShort: 70 at: 31 in: bytes. "the segment starts at $F"
	self putShort: 100 at: 33 in: bytes. "the delta, added to a glyph the array holds"
	self putUShort: 2 at: 35 in: bytes. "the glyph array begins right after this offset"
	self putUShort: 7 at: 37 in: bytes. "$F is drawn by glyph 7, and so by 107"
	self putUShort: 0 at: 39 in: bytes. "$G is a hole in the segment"
	self putUShort: 9 at: 41 in: bytes. "$H is drawn by glyph 9, and so by 109"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) process.
	self assert: (cmap glyphIdAt: 70) equals: 107.
	self assert: (cmap glyphIdAt: 71) equals: 0.
	self assert: (cmap glyphIdAt: 72) equals: 109
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessReadsAFormatFourSubtableSegmentByDelta [
	"A format 4 subtable whose every segment has an idRangeOffset of zero maps a code point by
	 adding the segment's delta to it. The delta is signed, so a segment may map downwards, and a
	 code point no segment covers stays glyph zero."

	| bytes entry cmap |
	bytes := ByteArray new: 44.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 1 at: 3 in: bytes. "one subtable"
	self putUShort: 3 at: 5 in: bytes. "Windows platform"
	self putUShort: 1 at: 7 in: bytes. "basic multilingual plane"
	self putULong: 12 at: 9 in: bytes. "the subtable begins at byte 13"
	self putUShort: 4 at: 13 in: bytes. "format 4: segment mapping"
	self putUShort: 32 at: 15 in: bytes. "length, which the reader does not use"
	self putUShort: 0 at: 17 in: bytes. "language"
	self putUShort: 4 at: 19 in: bytes. "twice the segment count: two segments"
	self putUShort: 0 at: 21 in: bytes. "searchRange, which the reader skips"
	self putUShort: 0 at: 23 in: bytes. "entrySelector, which the reader skips"
	self putUShort: 0 at: 25 in: bytes. "rangeShift, which the reader skips"
	self putUShort: 66 at: 27 in: bytes. "segment 1 ends at $B"
	self putUShort: 90 at: 29 in: bytes. "segment 2 ends at $Z"
	self putUShort: 0 at: 31 in: bytes. "reservedPad"
	self putUShort: 65 at: 33 in: bytes. "segment 1 starts at $A"
	self putUShort: 90 at: 35 in: bytes. "segment 2 starts at $Z"
	self putShort: -20 at: 37 in: bytes. "segment 1 maps downwards"
	self putShort: 10 at: 39 in: bytes. "segment 2 maps upwards"
	self putUShort: 0 at: 41 in: bytes. "segment 1 maps by its delta alone"
	self putUShort: 0 at: 43 in: bytes. "segment 2 maps by its delta alone"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) process.
	self assert: cmap format equals: TTCmapTableParser segmentMappingFormat.
	self assert: (cmap glyphIdAt: 65) equals: 45.
	self assert: (cmap glyphIdAt: 66) equals: 46.
	self assert: (cmap glyphIdAt: 90) equals: 100.
	self assert: (cmap glyphIdAt: 67) equals: 0
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessReadsAFormatTwelveSubtableGroupByGroup [
	"Format 12, segmented coverage: a count of groups, then one group per run of code points
	 giving its first code point, its last, and the glyph of the first — the glyphs of a run
	 follow one another. It is the only format that reaches a code point above the Basic
	 Multilingual Plane, and DroidSansJapanese.ttf carries nothing else, so a reader without it
	 refuses that font."

	| bytes entry cmap |
	bytes := ByteArray new: 52.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 1 at: 3 in: bytes. "one subtable"
	self putUShort: 3 at: 5 in: bytes. "platform 3: Windows"
	self putUShort: 10 at: 7 in: bytes. "encoding 10: Unicode, every plane"
	self putULong: 12 at: 9 in: bytes. "the subtable follows this header"
	self putUShort: 12 at: 13 in: bytes. "format 12"
	self putUShort: 0 at: 15 in: bytes. "reserved"
	self putULong: 40 at: 17 in: bytes. "length"
	self putULong: 0 at: 21 in: bytes. "language"
	self putULong: 2 at: 25 in: bytes. "two groups"
	self putULong: 65 at: 29 in: bytes. "first group: $A"
	self putULong: 66 at: 33 in: bytes. "to $B"
	self putULong: 7 at: 37 in: bytes. "mapped from glyph 7 up"
	self putULong: 300 at: 41 in: bytes. "second group: one code point above the Latin block"
	self putULong: 300 at: 45 in: bytes.
	self putULong: 20 at: 49 in: bytes. "glyph 20"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) process.
	self assert: cmap slotCount equals: 301.
	self assert: (cmap glyphIdAt: 65) equals: 7.
	self assert: (cmap glyphIdAt: 66) equals: 8.
	self assert: (cmap glyphIdAt: 300) equals: 20.
	self assert: (cmap glyphIdAt: 0) equals: 0
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessReadsTheWindowsUnicodeSubtableOfAFontWithNoUnicodePlatformSubtable [
	"Platform 3 encoding 1 is Unicode of the Basic Multilingual Plane, the most common
	 character map a font on a desktop carries: the fonts of the Droid and Open Sans families
	 hold that subtable and no subtable of platform 0 at all. A reader that looks for the
	 Unicode platform alone answers nothing for them, and a face is then rejected for mapping
	 no code point, so the subtable is read here as the Unicode map it is."

	| bytes entry cmap |
	bytes := ByteArray new: 24.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 1 at: 3 in: bytes. "one subtable"
	self putUShort: 3 at: 5 in: bytes. "platform 3: Windows"
	self putUShort: 1 at: 7 in: bytes. "encoding 1: Unicode BMP"
	self putULong: 12 at: 9 in: bytes. "the subtable follows this header"
	self putUShort: 6 at: 13 in: bytes. "format 6"
	self putUShort: 12 at: 15 in: bytes. "length"
	self putUShort: 0 at: 17 in: bytes. "language"
	self putUShort: 0 at: 19 in: bytes. "firstCode"
	self putUShort: 1 at: 21 in: bytes. "entryCount"
	self putUShort: 42 at: 23 in: bytes. "the glyph of the first code point"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) process.
	self deny: cmap isNil.
	self assert: cmap slotCount equals: 1.
	self assert: (cmap glyphIdAt: 0) equals: 42
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapProcessReturnsNilWhenNoSubtableIsUnicode [
	"Two subtables, neither of them a Unicode map: the Macintosh platform, whose encodings are
	 code pages of their own, and the Windows platform under encoding 3, which is a Chinese
	 code page. Neither offset is ever read, because a map this parser cannot turn into code
	 points is not one it follows."

	| bytes entry |
	bytes := ByteArray new: 20.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 2 at: 3 in: bytes. "two subtables"
	self putUShort: 1 at: 5 in: bytes. "platform 1: Macintosh"
	self putUShort: 0 at: 7 in: bytes. "encoding 0: Roman"
	self putULong: 100 at: 9 in: bytes. "offset, never used"
	self putUShort: 3 at: 13 in: bytes. "platform 3: Windows"
	self putUShort: 3 at: 15 in: bytes. "encoding 3: a Chinese code page"
	self putULong: 100 at: 17 in: bytes. "offset, never used"
	entry := TTFontTableDirEntry onBytes: bytes.
	self assert: (TTCmapTableParser on: entry) process isNil
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapSubtableDescriptionsStateThePlatformEncodingPreferenceAndFormatOfEachSubtable [
	"What the reader saw in the subtable directory, which is what the inspector view of the
	 parser shows: the pair of each subtable, where that pair stands in the order of
	 preference, and the format word of the subtable itself. Reading the directory must not
	 move the parser's own position, so the same answer comes back twice."

	| bytes entry descriptions |
	bytes := ByteArray new: 40.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 2 at: 3 in: bytes. "two subtables"
	self putUShort: 3 at: 5 in: bytes. "platform 3: Windows"
	self putUShort: 10 at: 7 in: bytes. "encoding 10: Unicode, every plane"
	self putULong: 20 at: 9 in: bytes. "its subtable, at byte 21"
	self putUShort: 3 at: 13 in: bytes. "platform 3: Windows"
	self putUShort: 3 at: 15 in: bytes. "encoding 3: a Chinese code page"
	self putULong: 28 at: 17 in: bytes. "its subtable, at byte 29"
	self putUShort: 12 at: 21 in: bytes. "format 12"
	self putUShort: 0 at: 29 in: bytes. "format 0"
	entry := TTFontTableDirEntry onBytes: bytes.
	descriptions := (TTCmapTableParser on: entry) subtableDescriptions.
	self assert: descriptions asArray equals: { 
			{ 3. 10. 1. 12 }.
			{ 3. 3. nil. 0 } }.
	self assert: (TTCmapTableParser on: entry) subtableDescriptions asArray
		equals: descriptions asArray
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testCmapSubtableDirectoryYieldsThePlatformEncodingAndOffsetOfEachSubtable [
	"The one walk of the subtable directory: the platform, the encoding and the offset the
	 font wrote for each subtable, in the order they stand in the table. Both the parse and
	 the view of this table read the directory through it, so it must not move the parser's
	 own position: the walk is asked twice and answers the same thing, and the parse that
	 follows still finds the preferred subtable."

	| bytes entry parser walked |
	bytes := ByteArray new: 40.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 2 at: 3 in: bytes. "two subtables"
	self putUShort: 3 at: 5 in: bytes. "platform 3: Windows"
	self putUShort: 10 at: 7 in: bytes. "encoding 10: Unicode, every plane"
	self putULong: 20 at: 9 in: bytes. "its subtable, at byte 21"
	self putUShort: 3 at: 13 in: bytes. "platform 3: Windows"
	self putUShort: 3 at: 15 in: bytes. "encoding 3: a Chinese code page"
	self putULong: 28 at: 17 in: bytes. "its subtable, at byte 29"
	self putUShort: 6 at: 21 in: bytes. "format 6"
	self putUShort: 0 at: 29 in: bytes. "format 0"
	entry := TTFontTableDirEntry onBytes: bytes.
	parser := TTCmapTableParser on: entry.
	walked := OrderedCollection new.
	parser subtableDirectoryDo: [ :platformId :encodingId :offset |
		walked add: { platformId. encodingId. offset } ].
	self assert: walked asArray equals: {
			{ 3. 10. 20 }.
			{ 3. 3. 28 } }.
	walked := OrderedCollection new.
	parser subtableDirectoryDo: [ :platformId :encodingId :offset |
		walked add: { platformId. encodingId. offset } ].
	self assert: walked asArray equals: {
			{ 3. 10. 20 }.
			{ 3. 3. 28 } }.
	self assert: parser process format equals: TTCmapTableParser trimmedTableFormat
]

{ #category : 'tests - glyf' }
TTFontParserTest >> testCompositeGlyphWithoutXYValuesRaisesAnError [
	"A composite glyph whose ARGS_ARE_XY_VALUES bit (2) is clear matches points instead of
	offsetting, which this parser does not support. It must raise, not open a debugger."

	| bytes entry parser |
	bytes := ByteArray new: 16.
	self putShort: -10 at: 1 in: bytes.
	self putShort: 10 at: 3 in: bytes.
	self putShort: 10 at: 5 in: bytes.
	self putShort: -10 at: 7 in: bytes.
	self putUShort: 1 at: 9 in: bytes.
	self putUShort: 0 at: 11 in: bytes.
	self putShort: 0 at: 13 in: bytes.
	self putShort: 0 at: 15 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	parser := TTGlyfTableParser on: entry nGlyphs: 0 offsets: #( ).
	self should: [ parser parseCompositeGlyph ] raise: Error
]

{ #category : 'tests - hmtx' }
TTFontParserTest >> testHmtxReusesLastAdvanceWidthForTrailingGlyphs [

	"numHMetrics = 1 < nGlyphs = 3: glyph 1 has a full record; glyphs 2 and 3
	inherit glyph 1's advance width and each have their own leftSideBearing only."

	| bytes entry glyphs |
	bytes := ByteArray new: 8.
	self putUShort: 400 at: 1 in: bytes. "glyph 1 advanceWidth"
	self putShort:    5 at: 3 in: bytes. "glyph 1 leftSideBearing"
	self putShort:   15 at: 5 in: bytes. "glyph 2 leftSideBearing (no advance width stored)"
	self putShort:   25 at: 7 in: bytes. "glyph 3 leftSideBearing (no advance width stored)"
	entry := TTFontTableDirEntry onBytes: bytes.
	glyphs := (1 to: 3) collect: [ :_ |
		TTGlyph new boundsLeft: 0 boundsRight: 0 boundsTop: 0 boundsBottom: 0; yourself ].
	(TTHmtxTableParser on: entry glyphs: glyphs numHMetrics: 1) process.
	self assert: (glyphs at: 1) advanceWidth equals: 400.
	self assert: (glyphs at: 2) advanceWidth equals: 400.
	self assert: (glyphs at: 3) advanceWidth equals: 400.
	self assert: (glyphs at: 2) leftSideBearing equals: 15.
	self assert: (glyphs at: 3) leftSideBearing equals: 25
]

{ #category : 'tests - hmtx' }
TTFontParserTest >> testHmtxSetsAllGlyphMetrics [

	"numHMetrics = nGlyphs = 3: every glyph gets a full advanceWidth + leftSideBearing record."

	| bytes entry glyphs |
	bytes := ByteArray new: 12.
	self putUShort: 500 at: 1 in: bytes.  "glyph 1 advanceWidth"
	self putShort:   10 at: 3 in: bytes.  "glyph 1 leftSideBearing"
	self putUShort: 600 at: 5 in: bytes.  "glyph 2 advanceWidth"
	self putShort:   20 at: 7 in: bytes.  "glyph 2 leftSideBearing"
	self putUShort: 700 at: 9 in: bytes.  "glyph 3 advanceWidth"
	self putShort:   30 at: 11 in: bytes. "glyph 3 leftSideBearing"
	entry := TTFontTableDirEntry onBytes: bytes.
	glyphs := (1 to: 3) collect: [ :_ |
		TTGlyph new boundsLeft: 0 boundsRight: 0 boundsTop: 0 boundsBottom: 0; yourself ].
	(TTHmtxTableParser on: entry glyphs: glyphs numHMetrics: 3) process.
	self assert: (glyphs at: 1) advanceWidth equals: 500.
	self assert: (glyphs at: 2) advanceWidth equals: 600.
	self assert: (glyphs at: 3) advanceWidth equals: 700.
	self assert: (glyphs at: 1) leftSideBearing equals: 10.
	self assert: (glyphs at: 3) leftSideBearing equals: 30
]

{ #category : 'tests - kern' }
TTFontParserTest >> testKernProcessOSXFormat [

	"OS X kern table: version is ULong so its high UShort = 1 and low UShort = 0.
	Reading as 2×UShort gives nTables=0 → triggers OSX rewind path.
	1 kern pair via the type-0 subtable after OSX header."

	| bytes entry pairs |
	bytes := ByteArray new: 30.
	"Bytes 1-4: version ULong = 0x00010000; read as UShort version=1, UShort nTables=0 → OSX"
	self putULong: 16r00010000 at: 1 in: bytes.
	"Bytes 5-8: nTables ULong = 1"
	self putULong: 1 at: 5 in: bytes.
	"Bytes 9-12: subtable length ULong (any)"
	self putULong: 0 at: 9 in: bytes.
	"Bytes 13-14: coverage = 0 (type 0, horizontal)"
	self putUShort: 0 at: 13 in: bytes.
	"Bytes 15-16: tupleIndex = 0"
	self putUShort: 0 at: 15 in: bytes.
	"type-0 subtable at byte 17:"
	self putUShort: 1  at: 17 in: bytes. "nKernPairs=1"
	"skip 6: bytes 19-24"
	self putUShort: 10 at: 25 in: bytes. "pair.left"
	self putUShort: 20 at: 27 in: bytes. "pair.right"
	self putShort:   5 at: 29 in: bytes. "pair.value"
	entry := TTFontTableDirEntry onBytes: bytes.
	pairs := (TTKernTableParser on: entry) process.
	self assert: pairs size equals: 1.
	self assert: (pairs at: 1) left equals: 10.
	self assert: (pairs at: 1) right equals: 20.
	self assert: (pairs at: 1) value equals: 5
]

{ #category : 'tests - kern' }
TTFontParserTest >> testKernProcessWindowsFormat [

	"Windows kern table (version + nTables as UShort, nTables > 0).
	1 kern pair via the standard type-0 subtable path."

	| bytes entry pairs |
	bytes := ByteArray new: 24.
	self putUShort: 0 at: 1 in: bytes. "version"
	self putUShort: 1 at: 3 in: bytes. "nTables=1 → Windows format"
	self putUShort: 0 at: 5 in: bytes. "subtable number (skip)"
	self putUShort: 0 at: 7 in: bytes. "subtable length (skip)"
	bytes at: 9  put: 0. "covHigh=0 (format 0)"
	bytes at: 10 put: 0. "covLow=0 (horizontal, no cross-stream)"
	self putUShort: 1 at: 11 in: bytes. "nKernPairs=1"
	"skip 6: searchRange(2)+entrySelector(2)+rangeShift(2) = bytes 13-18"
	self putUShort: 3  at: 19 in: bytes. "pair.left"
	self putUShort: 4  at: 21 in: bytes. "pair.right"
	self putShort:  -2 at: 23 in: bytes. "pair.value"
	entry := TTFontTableDirEntry onBytes: bytes.
	pairs := (TTKernTableParser on: entry) process.
	self assert: pairs size equals: 1.
	self assert: (pairs at: 1) left equals: 3.
	self assert: (pairs at: 1) right equals: 4.
	self assert: (pairs at: 1) value equals: -2
]

{ #category : 'tests - loca' }
TTFontParserTest >> testLocaFormat0DoublesStoredOffsets [

	"format 0: each UShort is stored as offset/2; parser multiplies by 2.
	2 glyphs → 3 offsets stored as [0, 50, 100] → actual [0, 100, 200]."

	| bytes entry offsets |
	bytes := ByteArray new: 6.
	self putUShort: 0   at: 1 in: bytes.
	self putUShort: 50  at: 3 in: bytes.
	self putUShort: 100 at: 5 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	offsets := (TTLocaTableParser on: entry format: 0 nGlyphs: 2) process.
	self assert: offsets size equals: 3.
	self assert: (offsets at: 1) equals: 0.
	self assert: (offsets at: 2) equals: 100.
	self assert: (offsets at: 3) equals: 200
]

{ #category : 'tests - loca' }
TTFontParserTest >> testLocaFormat1ReturnsLongOffsets [

	"format 1: each ULong is the actual byte offset; no scaling applied.
	2 glyphs → 3 offsets [0, 1000, 2000]."

	| bytes entry offsets |
	bytes := ByteArray new: 12.
	self putULong: 0    at: 1 in: bytes.
	self putULong: 1000 at: 5 in: bytes.
	self putULong: 2000 at: 9 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	offsets := (TTLocaTableParser on: entry format: 1 nGlyphs: 2) process.
	self assert: offsets size equals: 3.
	self assert: (offsets at: 1) equals: 0.
	self assert: (offsets at: 2) equals: 1000.
	self assert: (offsets at: 3) equals: 2000
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testParseCmapFormat0Returns256Elements [

	"cmap format 0: 6-byte header + 256 glyph-index bytes."

	| bytes entry cmap |
	bytes := ByteArray new: 262.
	self putUShort: 0 at: 1 in: bytes.   "format = 0"
	self putUShort: 262 at: 3 in: bytes. "length = 262"
	"bytes 5-6 = version (skipped)"
	"bytes 7..262 = glyph indices (all zero by default)"
	bytes at: 72 put: 5. "ASCII 'A' (codePoint 65) → glyph 5 at index 65+7=72"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) parseFormat.
	self assert: cmap size equals: 256.
	self assert: (cmap at: 66) equals: 5
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testParseCmapFormat6ReturnsTrimmedArray [

	"cmap format 6: firstCode=32, entryCount=3 → array size = 32+3 = 35."

	| bytes entry cmap |
	bytes := ByteArray new: 16.
	self putUShort: 6 at: 1 in: bytes.  "format = 6"
	self putUShort: 16 at: 3 in: bytes. "length"
	"version at 5-6 (skipped)"
	self putUShort: 32 at: 7 in: bytes. "firstCode = 32"
	self putUShort: 3 at: 9 in: bytes.  "entryCount = 3"
	self putUShort: 10 at: 11 in: bytes. "glyph 10 for codePoint 33"
	self putUShort: 20 at: 13 in: bytes. "glyph 20 for codePoint 34"
	self putUShort: 30 at: 15 in: bytes. "glyph 30 for codePoint 35"
	entry := TTFontTableDirEntry onBytes: bytes.
	cmap := (TTCmapTableParser on: entry) parseFormat.
	self assert: cmap size equals: 35.
	self assert: (cmap at: 33) equals: 10.
	self assert: (cmap at: 34) equals: 20.
	self assert: (cmap at: 35) equals: 30
]

{ #category : 'tests - head' }
TTFontParserTest >> testParseFontHeaderBounds [

	"head table: xMin=0, yMin=0, xMax=100, yMax=200 at bytes 37-44."

	| bytes entry data |
	bytes := ByteArray new: 52.
	self putUShort: 1000 at: 19 in: bytes. "unitsPerEm"
	self putShort: 0 at: 37 in: bytes.   "xMin"
	self putShort: 0 at: 39 in: bytes.   "yMin"
	self putShort: 100 at: 41 in: bytes. "xMax"
	self putShort: 200 at: 43 in: bytes. "yMax"
	self putShort: 0 at: 51 in: bytes.   "indexToLocFormat"
	entry := TTFontTableDirEntry onBytes: bytes.
	data := (TTHeadTableParser on: entry) process.
	self assert: (data at: #bounds) equals: (0 @ 0 corner: 100 @ 200)
]

{ #category : 'tests - head' }
TTFontParserTest >> testParseFontHeaderIndexToLocFormat [

	| bytes entry data |
	bytes := ByteArray new: 52.
	self putUShort: 2048 at: 19 in: bytes.
	self putShort: 1 at: 51 in: bytes. "indexToLocFormat=1 (long offsets)"
	entry := TTFontTableDirEntry onBytes: bytes.
	data := (TTHeadTableParser on: entry) process.
	self assert: (data at: #indexToLocFormat) equals: 1
]

{ #category : 'tests - head' }
TTFontParserTest >> testParseFontHeaderUnitsPerEm [

	| bytes entry data |
	bytes := ByteArray new: 52.
	self putUShort: 2048 at: 19 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	data := (TTHeadTableParser on: entry) process.
	self assert: (data at: #units) equals: 2048
]

{ #category : 'tests - glyf' }
TTFontParserTest >> testParseGlyphFlagsNoRepeat [

	"3 flags, no repeat bit set."

	| bytes entry flags |
	bytes := ByteArray with: 1 with: 2 with: 4.
	entry := TTFontTableDirEntry onBytes: bytes.
	flags := (TTGlyfTableParser on: entry nGlyphs: 0 offsets: #()) parseGlyphFlags: 3.
	self assert: flags size equals: 3.
	self assert: (flags at: 1) equals: 1.
	self assert: (flags at: 2) equals: 2.
	self assert: (flags at: 3) equals: 4
]

{ #category : 'tests - glyf' }
TTFontParserTest >> testParseGlyphFlagsWithRepeat [

	"Flag 0x09 (repeat bit set) with repCount=1 → two entries of 0x09, then 0x06."

	| bytes entry flags |
	bytes := ByteArray with: 9 with: 1 with: 6.
	entry := TTFontTableDirEntry onBytes: bytes.
	flags := (TTGlyfTableParser on: entry nGlyphs: 0 offsets: #()) parseGlyphFlags: 3.
	self assert: flags size equals: 3.
	self assert: (flags at: 1) equals: 9.
	self assert: (flags at: 2) equals: 9.
	self assert: (flags at: 3) equals: 6
]

{ #category : 'tests - hhea' }
TTFontParserTest >> testParseHorizontalHeaderAscent [

	"hhea table: ascent at bytes 5-6."

	| bytes entry data |
	bytes := ByteArray new: 36.
	self putShort: 800 at: 5 in: bytes.
	self putShort: 0 at: 7 in: bytes.
	self putShort: 50 at: 9 in: bytes.
	self putUShort: 100 at: 35 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	data := (TTHheaTableParser on: entry) process.
	self assert: (data at: #ascent) equals: 800
]

{ #category : 'tests - hhea' }
TTFontParserTest >> testParseHorizontalHeaderDescent [

	| bytes entry data |
	bytes := ByteArray new: 36.
	self putShort: 0 at: 5 in: bytes.
	self putShort: -200 at: 7 in: bytes.
	self putShort: 0 at: 9 in: bytes.
	self putUShort: 1 at: 35 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	data := (TTHheaTableParser on: entry) process.
	self assert: (data at: #descent) equals: -200
]

{ #category : 'tests - hhea' }
TTFontParserTest >> testParseHorizontalHeaderLineGapAndNumHMetrics [

	| bytes entry data |
	bytes := ByteArray new: 36.
	self putShort: 0 at: 5 in: bytes.
	self putShort: 0 at: 7 in: bytes.
	self putShort: 33 at: 9 in: bytes.    "lineGap"
	self putUShort: 512 at: 35 in: bytes. "numHMetrics"
	entry := TTFontTableDirEntry onBytes: bytes.
	data := (TTHheaTableParser on: entry) process.
	self assert: (data at: #lineGap) equals: 33.
	self assert: (data at: #numHMetrics) equals: 512
]

{ #category : 'tests - kern' }
TTFontParserTest >> testParseKernPairsType0ReturnsPairs [

	"2 kern pairs: (10,20,-5) and (3,7,15)."

	| bytes entry pairs |
	bytes := ByteArray new: 20.
	self putUShort: 2 at: 1 in: bytes.   "nKernPairs"
	"skip 6 bytes (searchRange+entrySelector+rangeShift)"
	self putUShort: 10 at: 9 in: bytes.  "pair1.left"
	self putUShort: 20 at: 11 in: bytes. "pair1.right"
	self putShort: -5 at: 13 in: bytes.  "pair1.value"
	self putUShort: 3 at: 15 in: bytes.  "pair2.left"
	self putUShort: 7 at: 17 in: bytes.  "pair2.right"
	self putShort: 15 at: 19 in: bytes.  "pair2.value"
	entry := TTFontTableDirEntry onBytes: bytes.
	pairs := (TTKernTableParser on: entry) parseSubTableType0.
	self assert: pairs size equals: 2.
	self assert: (pairs at: 1) left equals: 10.
	self assert: (pairs at: 1) right equals: 20.
	self assert: (pairs at: 1) value equals: -5.
	self assert: (pairs at: 2) left equals: 3.
	self assert: (pairs at: 2) value equals: 15
]

{ #category : 'tests - maxp' }
TTFontParserTest >> testParseMaximumProfileReturnsGlyphCount [

	"maxp table: 4-byte version (skipped) + 2-byte numGlyphs."

	| bytes entry |
	bytes := ByteArray new: 6.
	self putUShort: 300 at: 5 in: bytes. "numGlyphs = 300"
	entry := TTFontTableDirEntry onBytes: bytes.
	self assert: ((TTMaxpTableParser on: entry) process) equals: 300
]

{ #category : 'tests - maxp' }
TTFontParserTest >> testParseMaximumProfileSmallValue [

	| bytes entry |
	bytes := ByteArray new: 6.
	self putUShort: 1 at: 5 in: bytes.
	entry := TTFontTableDirEntry onBytes: bytes.
	self assert: ((TTMaxpTableParser on: entry) process) equals: 1
]

{ #category : 'tests - name' }
TTFontParserTest >> testParseNamingTableFamilyName [

	"One Macintosh record: pID=1, sID=0, lID=0, nID=1 (familyName), 'Test'."

	| bytes entry strings |
	bytes := ByteArray new: 22.
	self putUShort: 0 at: 1 in: bytes.  "format = 0"
	self putUShort: 1 at: 3 in: bytes.  "nRecords = 1"
	self putUShort: 18 at: 5 in: bytes. "storageOffset (from table start = offset 1)"
	self putUShort: 1 at: 7 in: bytes.  "pID = 1 (Macintosh)"
	self putUShort: 0 at: 9 in: bytes.  "sID = 0"
	self putUShort: 0 at: 11 in: bytes. "lID = 0 (English)"
	self putUShort: 1 at: 13 in: bytes. "nID = 1 (familyName)"
	self putUShort: 4 at: 15 in: bytes. "length = 4"
	self putUShort: 0 at: 17 in: bytes. "offset = 0"
	"string data at storageOffset+initialOffset = 18+1 = 19"
	bytes at: 19 put: 84. "T"
	bytes at: 20 put: 101. "e"
	bytes at: 21 put: 115. "s"
	bytes at: 22 put: 116. "t"
	entry := TTFontTableDirEntry onBytes: bytes.
	strings := (TTNameTableParser on: entry) process.
	self assert: strings size equals: 8.
	self assert: (strings at: 2) equals: 'Test'
]

{ #category : 'tests - selectGlyph' }
TTFontParserTest >> testSelectGlyphDashFallsBackWhenWideMinusAbsent [
	"codePoint 45 ($-). Preferred 16r2212 maps to unknownGlyph, so fallback to index 45."

	| slots glyphs unknownGlyph dashGlyph result |
	unknownGlyph := 'unknown'.
	dashGlyph := 'dash'.
	glyphs := Array new: 5 withAll: unknownGlyph.
	glyphs at: 2 put: dashGlyph.
	slots := Array new: 16r2213 withAll: 0. "0 → glyphs at: 1 = unknownGlyph"
	slots at: 46 put: 1. "codePoint 45 + 1 → glyphIndex 1 → glyphs at: 2 = dashGlyph"
	result := TTFontParser
		          selectGlyphFor: 45
		          from: (self characterMapOfSlots: slots)
		          glyphs: glyphs
		          unknownGlyph: unknownGlyph.
	self assert: result equals: dashGlyph
]

{ #category : 'tests - selectGlyph' }
TTFontParserTest >> testSelectGlyphDashPrefersWideMinus [
	"codePoint 45 ($-). Preferred 16r2212 maps to a real glyph."

	| slots glyphs unknownGlyph wideMinus result |
	unknownGlyph := 'unknown'.
	wideMinus := 'wide-minus'.
	glyphs := Array new: 5 withAll: unknownGlyph.
	glyphs at: 3 put: wideMinus.
	slots := Array new: 16r2213 withAll: 0.
	slots at: 46 put: 0. "codePoint 45 → unknownGlyph"
	slots at: 16r2213 put: 2. "16r2212+1 → glyphIndex 2 → glyphs at: 3 = wideMinus"
	result := TTFontParser
		          selectGlyphFor: 45
		          from: (self characterMapOfSlots: slots)
		          glyphs: glyphs
		          unknownGlyph: unknownGlyph.
	self assert: result equals: wideMinus
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testTheCarriedFormatTwelveFontMapsItsCodePoints [
	"The repository carries DroidSansJapanese.ttf, whose character map is in format 12 and in no
	 other, so this reads a real subtable of that format rather than bytes written by hand. The
	 figures are pinned: they change only if the carried file changes."

	| path map |
	path := TrueTypeExamples repositoryFontPathNamed: 'DroidSansJapanese.ttf'.
	path ifNil: [
		^ self skip: 'There is no checkout of VectorGraphics in this image' ].
	self assert: path exists description: 'the checkout has lost ' , path pathString.
	map := TrueTypeExamples characterMapOfAFormatTwelveFont.
	self assert: map format equals: TTCmapTableParser segmentedCoverageFormat.
	self assert: map slotCount equals: 65440.
	self assert: map mappedCount equals: 6619.
	self assert: (map glyphIdAt: 16r3042) equals: 26.
	self assert: (map glyphIdAt: 16r0041) equals: 0.
	self deny: map reachesBeyondTheBasicMultilingualPlane
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testTheParserFindsTheFormatFourSubtableOfTheTableItself [
	"A reader of the table asks for its format 4 segments without knowing where the subtable
	 lies: the parser walks its own directory. A table carrying no format 4 subtable answers no
	 segment rather than raising, and the walk leaves the parser where it found it, so a parse
	 after the question reads the same map."

	| bytes parser cmap ofAnotherFormat |
	bytes := self bytesOfAFormatFourSubtableThroughAGlyphArray.
	parser := TTCmapTableParser on: (TTFontTableDirEntry onBytes: bytes).
	self
		assert: (parser formatFourSegments collect: [ :each | each printString ])
			asArray
		equals: #( 'U+0046..U+0048 through its glyphs at 37' ).
	cmap := parser process.
	self assert: (cmap glyphIdAt: 70) equals: 107.
	ofAnotherFormat := self bytesOfAFormatFourSubtableThroughAGlyphArray.
	self putUShort: 6 at: 13 in: ofAnotherFormat. "format 6, not 4"
	self
		assert: (TTCmapTableParser on:
				 (TTFontTableDirEntry onBytes: ofAnotherFormat)) formatFourSegments
			asArray
		equals: #(  )
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testTheSegmentViewStatesTheRangeTheCountAndHowTheSegmentMaps [
	"The tab a reader opens on one segment of a format 4 subtable: its range in the notation of
	 the standard, how many code points it covers, its delta, and where its glyphs lie — or that
	 it keeps none, which is what a range offset of zero says. The figures are asked of the
	 segment, so the tab cannot state a range the segment does not have."

	| segment presenter rows |
	segment := (TTCmapTableParser on:
		            (TTFontTableDirEntry onBytes:
			             self bytesOfAFormatFourSubtableThroughAGlyphArray))
		           formatFourSegments first.
	presenter := (StInspectionContext new
		              inspectedObject: segment;
		              methodSelector: #inspectorSegment:;
		              yourself) basicNewInspectionPresenter:
		             (SpPresenterBuilder newApplication: SpApplication new).
	rows := Dictionary new.
	presenter items do: [ :item | rows at: item key put: item value ].
	self assert: (rows at: 'First code point') equals: 'U+0046'.
	self assert: (rows at: 'Last code point') equals: 'U+0048'.
	self assert: (rows at: 'Code points') equals: '3'.
	self assert: (rows at: 'Delta') equals: '100'.
	self assert: (rows at: 'Glyphs') equals: 'at 37, two bytes each'.
	self
		assert: ((TTCmapFormatFourSegment new
				  startCode: 65;
				  endCode: 90;
				  delta: -20;
				  rangeOffset: 0;
				  yourself) summaryFacts detect: [ :each | each key = 'Glyphs' ])
			value
		equals: 'none of its own: it maps by its delta'
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testTheSegmentsOfAFormatFourSubtableCarryTheirCodesDeltaAndGlyphArrayBase [
	"What the reader saw in a format 4 subtable, segment by segment, which is what the parse then
	 does the glyph arithmetic from. The fixture states one segment from $F to $H with a delta of
	 100 and a range offset of 2, and the glyph of its start code lies at byte 37: the slot the
	 offset was read from, byte 35, plus the offset itself."

	| entry segments |
	entry := TTFontTableDirEntry onBytes:
		         self bytesOfAFormatFourSubtableThroughAGlyphArray.
	segments := (TTCmapTableParser on: entry) formatFourSegmentsAt: 13.
	self assert: segments size equals: 1.
	self assert: segments first startCode equals: 70.
	self assert: segments first endCode equals: 72.
	self assert: segments first delta equals: 100.
	self assert: segments first rangeOffset equals: 2.
	self deny: segments first mapsByDeltaAlone.
	self assert: segments first glyphArrayBase equals: 37.
	self assert: (segments first glyphPositionOf: 72) equals: 41
]

{ #category : 'tests - cmap' }
TTFontParserTest >> testTheSubtablesViewOfTheCmapParserNamesThePreferenceAndFormatOfEachSubtable [
	"The tab a reader opens on the parser must say what the parser decided and why. Two subtables
	 of one Windows platform: the Unicode one, which is of the best preference and a format the
	 reader reads, and a Chinese code page, which is of no preference at all. The column blocks
	 only run per drawn row, so each one is sent the row by hand."

	| bytes entry presenter rows |
	bytes := ByteArray new: 40.
	self putUShort: 0 at: 1 in: bytes. "cmap version"
	self putUShort: 2 at: 3 in: bytes. "two subtables"
	self putUShort: 3 at: 5 in: bytes. "platform 3: Windows"
	self putUShort: 10 at: 7 in: bytes. "encoding 10: Unicode, every plane"
	self putULong: 20 at: 9 in: bytes. "its subtable, at byte 21"
	self putUShort: 3 at: 13 in: bytes. "platform 3: Windows"
	self putUShort: 3 at: 15 in: bytes. "encoding 3: a Chinese code page"
	self putULong: 28 at: 17 in: bytes. "its subtable, at byte 29"
	self putUShort: 12 at: 21 in: bytes. "format 12"
	self putUShort: 0 at: 29 in: bytes. "format 0"
	entry := TTFontTableDirEntry onBytes: bytes.
	presenter := (StInspectionContext new
		              inspectedObject: (TTCmapTableParser on: entry);
		              methodSelector: #inspectorSubtables:;
		              yourself) basicNewInspectionPresenter:
		             (SpPresenterBuilder newApplication: SpApplication new).
	rows := presenter items asArray collect: [ :item |
		        presenter columns collect: [ :column |
			        column evaluation value: item ] ].
	self assert: rows equals: {
			{ '3'. '10'. '1'. '12' }.
			{ '3'. '3'. 'not Unicode'. '0' } }
]
