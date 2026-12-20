"
One stretch of a character map: the code points from `from` to `to`, drawn by consecutive glyphs starting at `glyphIdOfFirst`.

I am the shape a format 12 subtable stores on disk — a group — and the shape `VGCharacterMap >> runs` reads back out of any map, whatever format it came from. A run ends where the code points stop following one another, and also where the glyphs do: two neighbouring code points drawn by glyphs that are not neighbours are two runs.

I replace the `Array` of three the map used to answer, so that a reader of a run asks it `from`, `to`, `glyphIdOfFirst`, `codePoints` and `codePointCount` instead of indexing slots one, two and three. `VGCharacterMap` asks me for the coverage it reports: its mapped code points are the code points of its runs, and its lowest and highest mapped code point are the first run's `from` and the last run's `to`.

Two runs of the same three facts are equal, which is what lets a test state a map's runs as a literal.

`TrueTypeExamples class >> longestRunOfAFormatTwelveFont` builds the widest run of the font carried at `resources/fonts/DroidSansJapanese.ttf`.
"
Class {
	#name : 'VGCharacterMapRun',
	#superclass : 'Object',
	#instVars : [
		'from',
		'to',
		'glyphIdOfFirst'
	],
	#category : 'VectorGraphics-TrueType-Reading',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
VGCharacterMapRun class >> from: aCodePoint to: anotherCodePoint glyphIdOfFirst: aGlyphId [
	"The run over the code points from the first to the second, the first of them drawn by
	 this glyph and each following code point by the glyph after."

	^ self new setFrom: aCodePoint to: anotherCodePoint glyphIdOfFirst: aGlyphId
]

{ #category : 'comparing' }
VGCharacterMapRun >> = anObject [
	"Two runs of the same span and the same first glyph are the same run: a run carries no
	 identity of its own, it states a fact about a mapping."

	self class = anObject class ifFalse: [ ^ false ].
	^ from = anObject from and: [
		  to = anObject to and: [ glyphIdOfFirst = anObject glyphIdOfFirst ] ]
]

{ #category : 'accessing' }
VGCharacterMapRun >> codePointCount [
	"How many code points the run covers. A run of one code point counts one."

	^ to - from + 1
]

{ #category : 'accessing' }
VGCharacterMapRun >> codePoints [
	"The code points the run covers, as the interval they are."

	^ from to: to
]

{ #category : 'accessing' }
VGCharacterMapRun >> from [
	"The first code point of the run."

	^ from
]

{ #category : 'accessing' }
VGCharacterMapRun >> glyphIdOfFirst [
	"The glyph the first code point of the run is drawn by. The code point after it is drawn
	 by the glyph after, which is what makes the stretch one run."

	^ glyphIdOfFirst
]

{ #category : 'accessing' }
VGCharacterMapRun >> glyphIdOfLast [
	"The glyph the last code point of the run is drawn by. The glyphs rise with the code
	 points, which is what makes the stretch one run, so it follows from the span."

	^ glyphIdOfFirst + self codePointCount - 1
]

{ #category : 'comparing' }
VGCharacterMapRun >> hash [
	"The three facts #= compares, so that equal runs land in the same bucket of a set."

	^ (from hash bitXor: to hash) bitXor: glyphIdOfFirst hash
]

{ #category : 'inspecting' }
VGCharacterMapRun >> inspectorRun: aBuilder [
	<inspectorPresentationOrder: 10 title: 'Run'>
	"What the run covers and which glyphs draw it, as the two-column fact table. The rows are
	 asked of #summaryFacts, so the tab cannot show a figure the run does not state."

	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Fact'
				    evaluated: [ :each | each key ]) width: 240);
		  addColumn:
			  (SpStringTableColumn title: 'Value' evaluated: [ :each | each value ]);
		  items: self summaryFacts;
		  yourself
]

{ #category : 'printing' }
VGCharacterMapRun >> printOn: aStream [
	"The span in hexadecimal, as code points are written, and the glyph the first one is drawn
	 by: the three facts of the run on one line of a reader's list."

	super printOn: aStream.
	aStream
		nextPutAll: ' (U+';
		nextPutAll: (from printStringBase: 16 nDigits: 4);
		nextPutAll: '..U+';
		nextPutAll: (to printStringBase: 16 nDigits: 4);
		nextPutAll: ' from glyph ';
		print: glyphIdOfFirst;
		nextPut: $)
]

{ #category : 'initialization' }
VGCharacterMapRun >> setFrom: aCodePoint to: anotherCodePoint glyphIdOfFirst: aGlyphId [
	"The three facts of a run, given at creation. A run is never changed afterwards."

	from := aCodePoint.
	to := anotherCodePoint.
	glyphIdOfFirst := aGlyphId
]

{ #category : 'inspecting' }
VGCharacterMapRun >> summaryFacts [
	"The facts of the run, as the rows of the two-column table a reader is shown. Every figure
	 is asked of the run itself, so a test reads the same figures the inspector tab does."

	^ { 
		  ('First code point' -> ('U+' , (from printStringBase: 16 nDigits: 4))).
		  ('Last code point' -> ('U+' , (to printStringBase: 16 nDigits: 4))).
		  ('Code points' -> self codePointCount printString).
		  ('Glyph of the first' -> glyphIdOfFirst printString).
		  ('Glyph of the last' -> self glyphIdOfLast printString) }
]

{ #category : 'accessing' }
VGCharacterMapRun >> to [
	"The last code point of the run."

	^ to
]
