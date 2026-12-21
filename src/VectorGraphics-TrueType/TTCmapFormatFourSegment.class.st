"
I am one segment of a `cmap` subtable of format 4: a run of code points of the Basic Multilingual Plane, the glyphs that draw them, and how the two are joined.

The format stores my four fields in four parallel arrays, so `TTCmapTableParser` reads my end code, my start code and my delta in that order, and my range offset after them, from an array whose own position the glyph arithmetic needs. `mapsByDeltaAlone` is the one question that arithmetic asks of me: a range offset of zero means every code point of mine is drawn by the glyph `codePoint + delta`, and no glyph array is read for me at all. A segment with a range offset keeps its glyphs in that array, two bytes each, and a glyph of zero there is a hole rather than a glyph of `0 + delta`.

I am a value the parser builds and throws away: the character map it answers holds glyphs, not segments. Every format 4 subtable ends on a terminator segment, whose start code and end code are both `16rFFFF`.
"
Class {
	#name : 'TTCmapFormatFourSegment',
	#superclass : 'Object',
	#instVars : [
		'startCode',
		'endCode',
		'delta',
		'rangeOffset',
		'glyphArrayBase'
	],
	#category : 'VectorGraphics-TrueType-Reading',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Reading'
}

{ #category : 'accessing' }
TTCmapFormatFourSegment >> codePointCount [
	"How many code points this segment covers. A segment whose end code is 16rFFFF and whose
	 start code is the same covers one, which is the terminator every format 4 subtable ends on."

	^ endCode - startCode + 1
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> codePoints [
	"The code points this segment covers, from its start code to its end code."

	^ startCode to: endCode
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> delta [
	"The number added to a code point, or to a glyph read from the glyph array, to give the glyph
	 the font draws it by. It is signed, so a segment may map downwards."

	^ delta
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> delta: anInteger [

	delta := anInteger
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> endCode [
	"The last code point this segment covers, which the format stores before the start code."

	^ endCode
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> endCode: anInteger [

	endCode := anInteger
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> glyphArrayBase [
	"Where in the table the glyph of my start code lies, or nil when nothing has told me. The
	 format counts my range offset from the slot it was read from, so only the reader of the
	 table can work this out."

	^ glyphArrayBase
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> glyphArrayBase: anInteger [

	glyphArrayBase := anInteger
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> glyphPositionOf: aCodePoint [
	"Where in the table the glyph of this code point of mine lies: two bytes per code point past
	 the glyph of my start code. Only a segment that keeps glyphs is asked this."

	^ glyphArrayBase + (2 * (aCodePoint - startCode))
]

{ #category : 'inspector' }
TTCmapFormatFourSegment >> inspectorSegment: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Segment'>
	"What I cover and how I map, as the two-column fact table. The rows are asked of
	 #summaryFacts, so the tab cannot show a figure I do not state."

	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Fact'
				    evaluated: [ :each | each key ]) width: 240);
		  addColumn:
			  (SpStringTableColumn title: 'Value' evaluated: [ :each | each value ]);
		  items: self summaryFacts;
		  yourself
]

{ #category : 'testing' }
TTCmapFormatFourSegment >> mapsByDeltaAlone [
	"Whether every code point of this segment is mapped by adding my delta to it. A segment of
	 range offset zero holds no glyph array, so nothing is read for it."

	^ rangeOffset = 0
]

{ #category : 'printing' }
TTCmapFormatFourSegment >> printOn: aStream [
	"My range and which of the two ways I map, because I am read in a list of hundreds."

	aStream
		nextPutAll: (VGCharacterMap codePointLabelOf: startCode);
		nextPutAll: '..';
		nextPutAll: (VGCharacterMap codePointLabelOf: endCode).
	self mapsByDeltaAlone
		ifTrue: [ aStream nextPutAll: ' by delta '; print: delta ]
		ifFalse: [
			aStream nextPutAll: ' through its glyphs at '; print: glyphArrayBase ]
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> rangeOffset [
	"How far the glyphs of this segment lie from the slot this offset was read from, in bytes, or
	 zero when the segment holds no glyphs of its own and maps by its delta alone."

	^ rangeOffset
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> rangeOffset: anInteger [

	rangeOffset := anInteger
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> startCode [
	"The first code point this segment covers."

	^ startCode
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> startCode: anInteger [

	startCode := anInteger
]

{ #category : 'accessing' }
TTCmapFormatFourSegment >> summaryFacts [
	"My facts, as the rows of the two-column table a reader is shown. Every figure is asked of me,
	 so a test reads the same figures the inspector tab does."

	^ {
		  ('First code point' -> (VGCharacterMap codePointLabelOf: startCode)).
		  ('Last code point' -> (VGCharacterMap codePointLabelOf: endCode)).
		  ('Code points' -> self codePointCount printString).
		  ('Delta' -> delta printString).
		  ('Glyphs' -> (self mapsByDeltaAlone
			   ifTrue: [ 'none of its own: it maps by its delta' ]
			   ifFalse: [ 'at ' , glyphArrayBase printString , ', two bytes each' ])) }
]
