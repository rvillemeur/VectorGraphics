"
I hold VGCharacterMap to what it promises about a mapping of code points to glyph ids: the arithmetic of the slot a code point sits in, the bounds it answers zero for, the runs it reads out of the mapping, and the words it gives the format, platform and encoding of the subtable it came from. The maps here are built from slots written by hand, so each fact is read from a mapping whose shape is visible in the test; the map of a real font in format 12 is held by TTFontParserTest instead, which reads the font this repository carries.
"
Class {
	#name : 'VGCharacterMapTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-TrueType-Tests-Tests',
	#package : 'VectorGraphics-TrueType-Tests',
	#tag : 'Tests'
}

{ #category : 'fixtures' }
VGCharacterMapTest >> mapOfSlots: anArray [
	"A map over slots written by hand, named as the commonest subtable a desktop font carries.
	 The tests of the mapping itself say nothing about the subtable, so they all take this one."

	^ VGCharacterMap
		  mapping: anArray
		  format: TTCmapTableParser segmentMappingFormat
		  platform: TTCmapTableParser windowsPlatformId
		  encoding: TTCmapTableParser bmpEncodingId
]

{ #category : 'tests' }
VGCharacterMapTest >> testACodePointIsLabelledInHexadecimalOfAtLeastFourDigits [
	"How this reader writes a code point wherever one is shown to a reader: the way the Unicode
	 standard writes it, four digits at least and more where the code point needs them, which a
	 code point above the Basic Multilingual Plane does. The three-digit case is here because
	 nothing else in the suite reaches it, and it is the one case where the padding does real
	 work on both sides of the string."

	self assert: (VGCharacterMap codePointLabelOf: 65) equals: 'U+0041'.
	self assert: (VGCharacterMap codePointLabelOf: 16r2FF) equals: 'U+02FF'.
	self assert: (VGCharacterMap codePointLabelOf: 16r3042) equals: 'U+3042'.
	self assert: (VGCharacterMap codePointLabelOf: 16r1F600) equals: 'U+1F600'.
	self assert: (VGCharacterMap codePointLabelOf: 0) equals: 'U+0000'
]

{ #category : 'tests' }
VGCharacterMapTest >> testACodePointIsReadFromTheSlotAfterIt [
	"The mapping holds one slot per code point and code point zero is the first, so the glyph of
	 a code point sits one slot further on. Every caller of this project asked that arithmetic of
	 the Array itself before, in three places, and one of them had its own bounds check."

	| map |
	map := self mapOfSlots: #( 0 0 7 0 9 ).
	self assert: (map glyphIdAt: 2) equals: 7.
	self assert: (map glyphIdAt: 4) equals: 9.
	self assert: (map glyphIdAt: 0) equals: 0
]

{ #category : 'tests' }
VGCharacterMapTest >> testACodePointOutsideTheReachOfTheMapAnswersNoGlyph [
	"Glyph zero is the glyph every TrueType font keeps for a code point it does not cover, so a
	 code point past the last slot — or below the first, which no font has but a caller can ask —
	 answers zero rather than raising an index error on the caller."

	| map |
	map := self mapOfSlots: #( 0 5 ).
	self assert: (map glyphIdAt: 1) equals: 5.
	self assert: (map glyphIdAt: 2) equals: 0.
	self assert: (map glyphIdAt: 16rFFFF) equals: 0.
	self assert: (map glyphIdAt: -1) equals: 0
]

{ #category : 'tests' }
VGCharacterMapTest >> testAMapPrintsItsFormatAndHowMuchOfItsReachIsCovered [
	"The line a browser shows must say which of the two figures is which: a font covering 6619 of
	 65440 slots is a different thing from one covering 65440."

	self
		assert: (self mapOfSlots: #( 0 3 0 4 )) printString
		equals: 'a VGCharacterMap (format 4, 2 of 4 mapped)'
]

{ #category : 'tests' }
VGCharacterMapTest >> testAMapReachingAboveTheBasicMultilingualPlaneSaysSo [
	"Only a format 12 subtable can map a code point above U+FFFF, which is the whole reason that
	 format exists. The map answers the question from the code points it really covers, so a
	 subtable claiming format 12 and covering Latin alone does not claim the reach."

	| far near |
	far := Array new: 16r10001 withAll: 0.
	far at: 16r10000 + 1 put: 11.
	near := Array new: 16r10001 withAll: 0.
	near at: 16rFFFF + 1 put: 11.
	self assert: (self mapOfSlots: far) reachesBeyondTheBasicMultilingualPlane.
	self deny: (self mapOfSlots: near) reachesBeyondTheBasicMultilingualPlane
]

{ #category : 'tests' }
VGCharacterMapTest >> testAMapThatCoversCodePointZeroCountsItAmongItsRuns [
	"A font may map U+0000, and the scan of the slots starts there rather than at the first code
	 point a desktop font happens to carry. Every other fixture of this class leaves slot one
	 empty, so without this test a scan beginning at one would pass the whole suite."

	| map |
	map := self mapOfSlots: #( 7 8 0 ).
	self assert: map runs equals: { (VGCharacterMapRun from: 0 to: 1 glyphIdOfFirst: 7) }.
	self assert: map mappedCodePoints equals: #( 0 1 ).
	self assert: map mappedCount equals: 2.
	self assert: map lowestMappedCodePoint equals: 0.
	self assert: map highestMappedCodePoint equals: 1
]

{ #category : 'tests' }
VGCharacterMapTest >> testAMapThatCoversNothingSaysSoRatherThanAnswerAZerothCodePoint [
	"A map whose every slot is zero covers no code point, and the lowest and the highest of
	 nothing is nothing: answering zero there would name a code point the font does not have."

	| map |
	map := self mapOfSlots: #( 0 0 0 ).
	self assert: map mappedCount equals: 0.
	self assert: map mappedCodePoints equals: #(  ).
	self assert: map lowestMappedCodePoint isNil.
	self assert: map highestMappedCodePoint isNil.
	self assert: map runs equals: #(  ).
	self deny: map reachesBeyondTheBasicMultilingualPlane
]

{ #category : 'tests' }
VGCharacterMapTest >> testARunEndsWhereTheCodePointsOrTheGlyphsStopFollowingOneAnother [
	"A run is a stretch where both the code points and their glyphs rise by one — the shape a
	 format 12 subtable stores, and the shape a reader of thousands of mapped code points can
	 take in. A gap in the code points ends a run, and so does a glyph that does not follow its
	 neighbour, even where the code points are next to each other."

	| map |
	map := self mapOfSlots: #( 0 5 6 0 20 9 ).
	self assert: map runs equals: { 
			(VGCharacterMapRun from: 1 to: 2 glyphIdOfFirst: 5).
			(VGCharacterMapRun from: 4 to: 4 glyphIdOfFirst: 20).
			(VGCharacterMapRun from: 5 to: 5 glyphIdOfFirst: 9) }
]

{ #category : 'tests' }
VGCharacterMapTest >> testARunStatesItsFactsAsTheTableAReaderIsShown [
	"The facts a reader of one run is shown, which the run itself states so that a test reads
	 the same figures the inspector tab does: the span in hexadecimal, how many code points it
	 covers, and the glyph at each end of it."

	| run facts |
	run := VGCharacterMapRun from: 16r3042 to: 16r3044 glyphIdOfFirst: 26.
	facts := run summaryFacts.
	self assert: (facts collect: [ :each | each key ]) asArray equals: #( 
			'First code point'
			'Last code point'
			'Code points'
			'Glyph of the first'
			'Glyph of the last' ).
	self assert: (facts collect: [ :each | each value ]) asArray equals: #( 
			'U+3042'
			'U+3044'
			'3'
			'26'
			'28' )
]

{ #category : 'tests' }
VGCharacterMapTest >> testARunStatesItsSpanAndTheGlyphItsFirstCodePointIsDrawnBy [
	"A run is the stretch a format 12 subtable stores, and it answers the three facts that
	 shape holds: where it starts, where it ends, and the glyph its first code point is drawn
	 by. The code points it covers and how many there are follow from the span, so a reader
	 never computes them. Two runs of the same three facts are the same run, which is what lets
	 a test state the runs of a map as a literal."

	| map run |
	map := self mapOfSlots: #( 0 5 6 7 0 ).
	run := map runs first.
	self assert: run from equals: 1.
	self assert: run to equals: 3.
	self assert: run glyphIdOfFirst equals: 5.
	self assert: run codePointCount equals: 3.
	self assert: run codePoints asArray equals: #( 1 2 3 ).
	self assert: run equals: (VGCharacterMapRun from: 1 to: 3 glyphIdOfFirst: 5).
	self deny: run = (VGCharacterMapRun from: 1 to: 3 glyphIdOfFirst: 6).
	self
		assert: run hash
		equals: (VGCharacterMapRun from: 1 to: 3 glyphIdOfFirst: 5) hash
]

{ #category : 'tests' }
VGCharacterMapTest >> testASubtableOfNoNameIsPrintedByItsNumber [
	"A format, a platform or an encoding this reader has no word for is still shown, as the
	 number it is: a view that dropped it would tell a reader nothing about the font in hand."

	| map |
	map := VGCharacterMap
		       mapping: #( 0 5 )
		       format: 13
		       platform: 7
		       encoding: 9.
	self assert: map formatName equals: 'unknown'.
	self assert: map platformName equals: 'platform 7'.
	self assert: map encodingName equals: 'encoding 9'
]

{ #category : 'tests' }
VGCharacterMapTest >> testTheMapAnswersTheCodePointsItCoversAndNothingElse [
	"What the font covers is what a reader builds a glyph table from: the code points of a
	 non-zero slot, in order, and no other. A map of 65440 slots covering 6619 of them would
	 otherwise have the reader walk every slot of its own."

	| map |
	map := self mapOfSlots: #( 0 3 0 0 4 ).
	self assert: map mappedCodePoints equals: #( 1 4 ).
	self assert: map mappedCount equals: 2.
	self assert: map lowestMappedCodePoint equals: 1.
	self assert: map highestMappedCodePoint equals: 4.
	self assert: map slotCount equals: 5.
	self assert: map highestCodePoint equals: 4.
	self deny: (map mapsCodePoint: 2).
	self assert: (map mapsCodePoint: 4)
]

{ #category : 'tests' }
VGCharacterMapTest >> testTheMapNamesTheSubtableItCameFromInWords [
	"A reader of the map is told which subtable the font was read through, in the words of the
	 specification rather than as three numbers. The numbers are asked of TTCmapTableParser,
	 which is the object that dispatches on them."

	| map |
	map := VGCharacterMap
		       mapping: #( 0 5 )
		       format: TTCmapTableParser segmentedCoverageFormat
		       platform: TTCmapTableParser windowsPlatformId
		       encoding: TTCmapTableParser everyPlaneEncodingId.
	self assert: map formatName equals: 'segmented coverage'.
	self assert: map platformName equals: 'Windows'.
	self assert: map encodingName equals: 'Unicode, every plane'.
	self assert: (self mapOfSlots: #( 0 5 )) formatName equals: 'segment mapping'.
	self
		assert: (self mapOfSlots: #( 0 5 )) encodingName
		equals: 'Unicode, basic multilingual plane'
]

{ #category : 'tests' }
VGCharacterMapTest >> testTheSummaryFactsAreReadFromTheMapAndNotRestated [
	"The summary view shows these lines and nothing else, so each one is asked of the map here:
	 a figure a view wrote for itself could drift from the mapping behind it."

	| map facts |
	map := self mapOfSlots: #( 0 3 0 4 ).
	facts := Dictionary newFrom: map summaryFacts.
	self assert: (facts at: 'Format') equals: '4, segment mapping'.
	self assert: (facts at: 'Platform') equals: '3, Windows'.
	self
		assert: (facts at: 'Encoding')
		equals: '1, Unicode, basic multilingual plane'.
	self assert: (facts at: 'Slots') equals: '4'.
	self assert: (facts at: 'Code points mapped') equals: '2'.
	self assert: (facts at: 'Lowest mapped code point') equals: '0001'.
	self assert: (facts at: 'Highest mapped code point') equals: '0003'.
	self assert: (facts at: 'Runs') equals: '2'.
	self
		assert: (facts at: 'Reaches beyond the basic multilingual plane')
		equals: 'false'
]
