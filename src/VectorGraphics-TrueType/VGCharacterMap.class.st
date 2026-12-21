"
The character map a font carries: which glyph each Unicode code point is drawn by, together with the subtable that stated it — its format word, its platform and its encoding.

I replace the bare `Array` the cmap parser used to answer. The array is still how I store the mapping, one slot per code point from zero up, holding the glyph id or zero for a code point the font does not cover; what I add is a name for the question. `glyphIdAt:` is the only way in, so the `+ 1` that turns a code point into an index, and the bounds check that keeps a code point above the map from raising, are written once here instead of in each of the three places that used to do their own.

`TTCmapTableParser >> process` builds me, because it is the one object that knows all three facts of the subtable at once: `parseFormat` dispatched on the format word, and `process` chose the platform and encoding pair. I am never changed afterwards.

What a reader asks me: `glyphIdAt:` and `mapsCodePoint:` for one code point; `runs` for the coverage as the contiguous stretches a format 12 subtable actually stores, each one a `VGCharacterMapRun`; `mappedCodePoints`, `mappedCount`, `lowestMappedCodePoint` and `highestMappedCodePoint` for the same coverage read out of those runs, which is the one scan of the slots; and `formatName`, `platformName` and `encodingName`, which ask `TTCmapTableParser` for the word beside each number rather than restating them.

`TrueTypeExamples class >> characterMapOfAFormatTwelveFont` builds one from the font carried at `resources/fonts/DroidSansJapanese.ttf`, and my two inspector tabs are what make that example legible.
"
Class {
	#name : 'VGCharacterMap',
	#superclass : 'Object',
	#instVars : [
		'mapping',
		'format',
		'platform',
		'encoding'
	],
	#category : 'VectorGraphics-TrueType-Reading',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Reading'
}

{ #category : 'printing' }
VGCharacterMap class >> codePointLabelOf: aCodePoint [
	"A code point as the Unicode standard writes it, which is how every tab and every printString
	 of this reader shows one: U+ and hexadecimal, four digits at least. A code point above the
	 Basic Multilingual Plane takes the digits it needs, which is why the padding is written here
	 rather than left to printStringBase:nDigits:, whose answer is cut to the digits asked for."

	| digits |
	digits := aCodePoint printStringBase: 16.
	^ 'U+'
	  ,
		  (digits size < 4
			   ifTrue: [ (String new: 4 - digits size withAll: $0) , digits ]
			   ifFalse: [ digits ])
]

{ #category : 'instance creation' }
VGCharacterMap class >> mapping: anArray format: aFormatWord platform: aPlatformId encoding: anEncodingId [
	"The map an array of slots states, named by the subtable it was read from. The array holds
	 one slot per code point from zero up, each the glyph id or zero, which is how every format
	 of the table ends up stored whatever shape it had on disk."

	| map |
	map := self new.
	map
		setMapping: anArray
		format: aFormatWord
		platform: aPlatformId
		encoding: anEncodingId.
	^ map
]

{ #category : 'accessing' }
VGCharacterMap >> encoding [
	"The encoding id of the subtable this map was read from."

	^ encoding
]

{ #category : 'accessing' }
VGCharacterMap >> encodingName [
	"The encoding id in words, for the ids TTCmapTableParser names. An id it has no word for
	 is shown as the number it is."

	^ TTCmapTableParser encodingNames
		  at: encoding
		  ifAbsent: [ 'encoding ' , encoding printString ]
]

{ #category : 'accessing' }
VGCharacterMap >> format [
	"The format word of the subtable this map was read from: 0, 4, 6 or 12."

	^ format
]

{ #category : 'accessing' }
VGCharacterMap >> formatName [
	"The format word in words. The words are asked of TTCmapTableParser, which is the object
	 that dispatches on the numbers, so this cannot name a format the parser does not read."

	^ TTCmapTableParser formatNames at: format ifAbsent: [ 'unknown' ]
]

{ #category : 'querying' }
VGCharacterMap >> glyphIdAt: aCodePoint [
	"The glyph this map draws the code point with, or zero when it draws it with none: glyph
	 zero is the one every TrueType font keeps for a code point it does not cover. A code point
	 past the end of the map is not covered either, which is why asking is safe at any code point
	 and no caller has to check the length first."

	(aCodePoint between: 0 and: self highestCodePoint) ifFalse: [ ^ 0 ].
	^ mapping at: aCodePoint + 1
]

{ #category : 'querying' }
VGCharacterMap >> highestCodePoint [
	"The last code point this map has a slot for, covered or not. One less than the number of
	 slots, since the first slot is code point zero."

	^ mapping size - 1
]

{ #category : 'accessing' }
VGCharacterMap >> highestMappedCodePoint [
	"The last code point the font covers, or nil when it covers none. Lower than
	 highestCodePoint whenever the slots end in a stretch the font does not cover, which is where
	 the last run ends."

	^ self runs ifEmpty: [ nil ] ifNotEmpty: [ :runs | runs last to ]
]

{ #category : 'inspecting' }
VGCharacterMap >> inspectorRuns: aBuilder [
	<inspectorPresentationOrder: 20 title: 'Runs'>
	"One row per run of code points the font maps to consecutive glyphs — the shape a format 12
	 subtable stores and the shape a reader of 6619 mapped code points can take in. The runs are
	 asked of the mapping itself, so they hold whatever format the map came from, and each row
	 asks the run for its own facts rather than reading them out of slots."

	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'From'
				    evaluated: [ :each | each from printStringBase: 16 nDigits: 4 ])
				   width: 110);
		  addColumn: ((SpStringTableColumn
				    title: 'To'
				    evaluated: [ :each | each to printStringBase: 16 nDigits: 4 ])
				   width: 110);
		  addColumn: ((SpStringTableColumn
				    title: 'Code points'
				    evaluated: [ :each | each codePointCount printString ])
				   width: 110);
		  addColumn: (SpStringTableColumn
				   title: 'Glyph of the first'
				   evaluated: [ :each | each glyphIdOfFirst printString ]);
		  items: self runs;
		  yourself
]

{ #category : 'inspector' }
VGCharacterMap >> inspectorSummary: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Character map'>
	"What the map is and how much of its reach the font covers, as the two-column fact table.
	 Every figure is asked of the map itself, so none of them can drift from what a reader of
	 the mapping would find."

	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Fact'
				    evaluated: [ :each | each key ]) width: 240);
		  addColumn:
			  (SpStringTableColumn title: 'Value' evaluated: [ :each | each value ]);
		  items: self summaryFacts;
		  yourself
]

{ #category : 'accessing' }
VGCharacterMap >> lowestMappedCodePoint [
	"The first code point the font covers, or nil when it covers none. A font of one script
	 starts high: DroidSansJapanese.ttf starts at U+203E and holds no Latin at all. The runs
	 ascend, so the first of them starts where the coverage does."

	^ self runs ifEmpty: [ nil ] ifNotEmpty: [ :runs | runs first from ]
]

{ #category : 'accessing' }
VGCharacterMap >> mappedCodePoints [
	"Every code point the font covers, ascending. The caller that asks for them is building
	 something per code point, so the slots holding zero are left out here rather than tested
	 again at the far end. The runs already say which stretches are covered, so the coverage is
	 read out of them rather than found by a scan of its own."

	| codePoints |
	codePoints := OrderedCollection new.
	self runs do: [ :run | codePoints addAll: run codePoints ].
	^ codePoints asArray
]

{ #category : 'accessing' }
VGCharacterMap >> mappedCount [
	"How many code points the font covers. Always at most slotCount, and far less for a font of
	 one script, whose map reaches high and covers little. A run covers every code point of its
	 span, so the count is the spans added up."

	^ self runs inject: 0 into: [ :count :run | count + run codePointCount ]
]

{ #category : 'querying' }
VGCharacterMap >> mapsCodePoint: aCodePoint [
	"Does the font cover this code point with a glyph of its own?"

	^ (self glyphIdAt: aCodePoint) ~= 0
]

{ #category : 'accessing' }
VGCharacterMap >> platform [
	"The platform id of the subtable this map was read from."

	^ platform
]

{ #category : 'accessing' }
VGCharacterMap >> platformName [
	"The platform id in words, for the ids TTCmapTableParser accepts. A subtable of any other
	 platform names no Unicode map and never reaches a map at all, so it is shown as the
	 number it is."

	^ TTCmapTableParser platformNames
		  at: platform
		  ifAbsent: [ 'platform ' , platform printString ]
]

{ #category : 'printing' }
VGCharacterMap >> printOn: aStream [
	"What a map is, in the line a browser shows: the format it came from, how much of its reach
	 the font covers, and how far that reach goes."

	super printOn: aStream.
	aStream
		nextPutAll: ' (format ';
		print: format;
		nextPutAll: ', ';
		print: self mappedCount;
		nextPutAll: ' of ';
		print: self slotCount;
		nextPutAll: ' mapped)'
]

{ #category : 'querying' }
VGCharacterMap >> reachesBeyondTheBasicMultilingualPlane [
	"Does the font cover a code point above U+FFFF? Only a format 12 subtable can say yes, which
	 is the whole reason that format exists, and a reader of the map can check the claim here
	 rather than trust the format word."

	^ (self highestMappedCodePoint ifNil: [ 0 ]) > 16rFFFF
]

{ #category : 'private' }
VGCharacterMap >> runFrom: aCodePoint to: anotherCodePoint [
	"The run over these code points, the first of them drawn by the glyph the mapping gives
	 it. Every run the scan of #runs closes is built here."

	^ VGCharacterMapRun
		  from: aCodePoint
		  to: anotherCodePoint
		  glyphIdOfFirst: (self glyphIdAt: aCodePoint)
]

{ #category : 'accessing' }
VGCharacterMap >> runs [
	"The coverage as runs: one VGCharacterMapRun per stretch where the code points follow one
	 another and their glyphs do too. This is the shape a format 12 subtable stores on disk, so
	 reading it back out of the slots says what the font really declared, and a map of six
	 thousand code points reads as a few dozen rows. It is also the one scan of the slots:
	 mappedCodePoints, mappedCount, lowestMappedCodePoint and highestMappedCodePoint all read
	 their answer out of these runs."

	| runs start previousGlyph |
	runs := OrderedCollection new.
	start := nil.
	previousGlyph := nil.
	0 to: self highestCodePoint do: [ :codePoint |
		| glyph |
		glyph := self glyphIdAt: codePoint.
		glyph = 0
			ifTrue: [
				start ifNotNil: [
					runs add: (self runFrom: start to: codePoint - 1).
					start := nil ] ]
			ifFalse: [
				(start notNil and: [ glyph = (previousGlyph + 1) ]) ifFalse: [
					start ifNotNil: [ runs add: (self runFrom: start to: codePoint - 1) ].
					start := codePoint ].
				previousGlyph := glyph ] ].
	start ifNotNil: [
		runs add: (self runFrom: start to: self highestCodePoint) ].
	^ runs asArray
]

{ #category : 'private' }
VGCharacterMap >> setMapping: anArray format: aFormatWord platform: aPlatformId encoding: anEncodingId [
	mapping := anArray.
	format := aFormatWord.
	platform := aPlatformId.
	encoding := anEncodingId
]

{ #category : 'querying' }
VGCharacterMap >> slotCount [
	"How many slots the map holds, covered or not. A format 12 subtable makes this as long as
	 its highest code point, so the figure says how far the map reaches and not how much of it
	 the font covers; mappedCount says that."

	^ mapping size
]

{ #category : 'accessing' }
VGCharacterMap >> summaryFacts [
	"The facts the summary view shows, as an Association per line: what the subtable was and how
	 much of its reach the font covers. The view shows them and this answers them, so a test can
	 hold the figures without a presenter."

	| mapped |
	mapped := self mappedCount.
	^ {
		  ('Format' -> (format printString , ', ' , self formatName)).
		  ('Platform' -> (platform printString , ', ' , self platformName)).
		  ('Encoding' -> (encoding printString , ', ' , self encodingName)).
		  ('Slots' -> self slotCount printString).
		  ('Code points mapped' -> mapped printString).
		  ('Highest code point of the map'
		   -> (self highestCodePoint printStringBase: 16 nDigits: 4)).
		  ('Lowest mapped code point'
		   -> (self lowestMappedCodePoint
				    ifNil: [ 'none' ]
				    ifNotNil: [ :each | each printStringBase: 16 nDigits: 4 ])).
		  ('Highest mapped code point'
		   -> (self highestMappedCodePoint
				    ifNil: [ 'none' ]
				    ifNotNil: [ :each | each printStringBase: 16 nDigits: 4 ])).
		  ('Runs' -> self runs size printString).
		  ('Reaches beyond the basic multilingual plane'
		   -> self reachesBeyondTheBasicMultilingualPlane printString) }
]
