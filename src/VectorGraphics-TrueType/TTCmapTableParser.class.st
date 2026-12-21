"
Parser for the TrueType `cmap` (Character Map) table. It scans the subtable directory for every Unicode character map the font carries, then reads them in the order of preference of `TTCmapTableParser class >> subtablePreferences` — Windows over every plane, then the Unicode platform, then Windows over the Basic Multilingual Plane — and answers the first one it can parse as an Array mapping code point indices to glyph indices.

Only formats 0, 4 and 6 are parsed, so a subtable in another format answers nothing and the next one in the order is tried. Nil means the font carries no Unicode subtable this parser can read: `VGFontFace >> readBytes:` and `TTFontReader` check for nil and reject the font on that, since a face that cannot turn a code point into a glyph is of no use to a drawing. A font of the Droid or Open Sans families carries a Windows subtable and no subtable of platform 0 at all, which is why the Windows platform is read here and not only the Unicode one.
"
Class {
	#name : 'TTCmapTableParser',
	#superclass : 'TTFontParser',
	#category : 'VectorGraphics-TrueType-Reading',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Reading'
}

{ #category : 'constants' }
TTCmapTableParser class >> bmpEncodingId [
	"The Windows encoding of Unicode over the Basic Multilingual Plane alone. The most common
	 character map a font on a desktop carries."

	^ 1
]

{ #category : 'constants' }
TTCmapTableParser class >> byteEncodingFormat [
	"cmap subtable format 0: one byte of glyph index per code point, 256 of them."

	^ 0
]

{ #category : 'constants' }
TTCmapTableParser class >> encodingNames [
	"The word for each encoding id these platforms carry, keyed by the id. What separates the
	 two Unicode encodings is the reach each one promises: the Basic Multilingual Plane alone,
	 or every plane."

	^ Dictionary newFrom: { 
			  self bmpEncodingId -> 'Unicode, basic multilingual plane'.
			  self everyPlaneEncodingId -> 'Unicode, every plane'.
			  self prcEncodingId -> 'PRC' }
]

{ #category : 'constants' }
TTCmapTableParser class >> everyPlaneEncodingId [
	"The Windows encoding of Unicode over every plane. It reaches the code points above the
	 Basic Multilingual Plane, which is why it is preferred over #bmpEncodingId."

	^ 10
]

{ #category : 'constants' }
TTCmapTableParser class >> formatNames [
	"The word for each subtable format this parser reads, keyed by the format word itself.
	 The words sit beside the numbers they name, so a format added to #parseFormat is shown
	 by its name as soon as it is named here, and a format absent from this table is one
	 VGCharacterMap has no word for."

	^ Dictionary newFrom: { 
			  self byteEncodingFormat -> 'byte encoding'.
			  self segmentMappingFormat -> 'segment mapping'.
			  self trimmedTableFormat -> 'trimmed table'.
			  self segmentedCoverageFormat -> 'segmented coverage' }
]

{ #category : 'constants' }
TTCmapTableParser class >> platformNames [
	"The word for each platform id this reader accepts, keyed by the id. A subtable of any
	 other platform names no Unicode map and never reaches a character map at all."

	^ Dictionary newFrom: { 
			  self unicodePlatformId -> 'Unicode'.
			  self windowsPlatformId -> 'Windows' }
]

{ #category : 'constants' }
TTCmapTableParser class >> prcEncodingId [
	"The Windows encoding of a Chinese code page. It is not Unicode, so #subtablePreferences
	 leaves it out: a font whose only Windows subtable carries this encoding maps no code
	 point this reader can follow."

	^ 3
]

{ #category : 'constants' }
TTCmapTableParser class >> segmentMappingFormat [
	"cmap subtable format 4: segments of the basic multilingual plane mapped by delta."

	^ 4
]

{ #category : 'constants' }
TTCmapTableParser class >> segmentedCoverageFormat [
	"cmap subtable format 12: groups of code points, the only format of this reader that
	 reaches above the basic multilingual plane."

	^ 12
]

{ #category : 'constants' }
TTCmapTableParser class >> subtablePreferences [
	"The platform and encoding pairs that name a Unicode character map, best first.
	 Platform 0 is Unicode itself, whatever its encoding; of the Windows platform only
	 encoding 10, every plane, and encoding 1, the Basic Multilingual Plane, are Unicode.
	 Encoding 10 comes first because it maps the code points that encoding 1 cannot reach,
	 and the Windows platform comes last of the Unicode maps because a font that carries
	 both platforms means the same thing by them."

	^ {
		  { self windowsPlatformId. self everyPlaneEncodingId }.
		  { self unicodePlatformId. nil }.
		  { self windowsPlatformId. self bmpEncodingId } }
]

{ #category : 'constants' }
TTCmapTableParser class >> trimmedTableFormat [
	"cmap subtable format 6: one run of code points, a glyph index per code point."

	^ 6
]

{ #category : 'constants' }
TTCmapTableParser class >> unicodePlatformId [
	"The platform of a character map that is Unicode by itself, whatever encoding it names."

	^ 0
]

{ #category : 'constants' }
TTCmapTableParser class >> windowsPlatformId [
	"The platform of the Microsoft character maps. Its encoding says whether the map is
	 Unicode: encoding 1 and encoding 10 are, encoding 0 is a symbol font's private area and
	 encoding 3 is a Chinese code page."

	^ 3
]

{ #category : 'accessing' }
TTCmapTableParser >> formatFourSegments [
	"The segments of the first format 4 subtable this table carries, or an empty collection when
	 it carries none. The subtable is found by walking the directory, so a reader of the table
	 need not know where it lies, and the parser is left where it was found."

	| initialOffset found |
	initialOffset := entry offset.
	found := #(  ).
	self subtableDirectoryDo: [ :platformId :encodingId :offset |
		found ifEmpty: [
			found := self formatFourSegmentsAt: initialOffset + offset ] ].
	entry offset: initialOffset.
	^ found
]

{ #category : 'accessing' }
TTCmapTableParser >> formatFourSegmentsAt: anOffset [
	"The segments the format 4 subtable at this offset states, or an empty collection when the
	 subtable there is of another format. The parse itself throws the segments away, so this is
	 how a reader of the table sees them."

	(self formatWordAt: anOffset) = self class segmentMappingFormat ifFalse: [
		^ #(  ) ].
	entry offset: anOffset + 2. "past the format word"
	^ self readFormatFourSegments
]

{ #category : 'private' }
TTCmapTableParser >> formatWordAt: anOffset [
	"The format word of the subtable at this offset, read without moving the entry: the parse
	 that follows reads the same word again from the start of the subtable, and a map has to be
	 able to name the format it came from."

	| subtable |
	subtable := entry copy.
	subtable offset: anOffset.
	^ subtable nextUShort
]

{ #category : 'parsing' }
TTCmapTableParser >> glyphOfFormatFourSegment: segment at: codePoint [
	"The glyph one code point of one segment is drawn by. A segment that maps by its delta alone
	 reads nothing. A segment that keeps glyphs reads the one of this code point, and a glyph of
	 zero there is a hole in the segment: it stays zero rather than taking the delta, which would
	 make a hole point at a glyph the font never meant."

	| glyph |
	segment mapsByDeltaAlone ifTrue: [ ^ codePoint + segment delta ].
	entry offset: (segment glyphPositionOf: codePoint).
	glyph := entry nextUShort.
	glyph = 0 ifTrue: [ ^ 0 ].
	^ glyph + segment delta
]

{ #category : 'parsing' }
TTCmapTableParser >> glyphsOfFormatFourSegments: segments [
	"The mapping the segments state, one slot per code point from zero to the highest code point
	 any segment ends at. Each segment knows where its own glyphs lie, so a code point is read
	 with no index arithmetic here."

	| characterMap |
	characterMap := Array
		                new: (segments inject: 0 into: [ :highest :segment |
					                 highest max: segment endCode ]) + 1
		                withAll: 0.
	segments do: [ :segment |
		segment codePoints do: [ :codePoint |
			characterMap
				at: codePoint + 1
				put: (self glyphOfFormatFourSegment: segment at: codePoint) ] ].
	^ characterMap
]

{ #category : 'inspector' }
TTCmapTableParser >> inspectorSubtables: aBuilder [

	<inspectorPresentationOrder: 10 title: 'Subtables'>
	"The subtable directory of the table this parser reads, as the parser itself sees it: the
	 platform and encoding of each subtable, where that pair stands in the order of preference,
	 and the format of the subtable. The row the parser would read is the one of best
	 preference whose format is 0, 4, 6 or 12, so this view shows why a font is read or
	 refused."

	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Platform'
				    evaluated: [ :each | (each at: 1) printString ]) width: 80);
		  addColumn: ((SpStringTableColumn
				    title: 'Encoding'
				    evaluated: [ :each | (each at: 2) printString ]) width: 80);
		  addColumn: ((SpStringTableColumn
				    title: 'Preference'
				    evaluated: [ :each |
					    (each at: 3)
						    ifNil: [ 'not Unicode' ]
						    ifNotNil: [ :rank | rank printString ] ]) width: 110);
		  addColumn: (SpStringTableColumn
				   title: 'Format'
				   evaluated: [ :each | (each at: 4) printString ]);
		  items: self subtableDescriptions;
		  yourself
]

{ #category : 'private' }
TTCmapTableParser >> mapOfSubtableAt: anOffset platform: aPlatformId encoding: anEncodingId [
	"The character map of the subtable at this offset, named by the subtable it came from, or
	 nil when the format is one this parser does not read. The format word is peeked before the
	 parse, because the parse consumes it and the map has to carry it."

	| formatWord mapping |
	formatWord := self formatWordAt: anOffset.
	entry offset: anOffset.
	mapping := self parseFormat.
	mapping ifNil: [ ^ nil ].
	^ VGCharacterMap
		  mapping: mapping
		  format: formatWord
		  platform: aPlatformId
		  encoding: anEncodingId
]

{ #category : 'parsing' }
TTCmapTableParser >> parseFormat [
	"The character map of the subtable at the current position of the entry, or nil when its
	 format is one this reader does not know. Each format reads the rest of its own header,
	 because the formats do not agree on it: 0, 4 and 6 carry a short length and a short
	 language, 12 a reserved short and long ones."

	| cmapFormat |
	cmapFormat := entry nextUShort.
	cmapFormat = self class byteEncodingFormat ifTrue: [ ^ self parseFormatZero ].
	cmapFormat = self class segmentMappingFormat ifTrue: [ ^ self parseFormatFour ].
	cmapFormat = self class trimmedTableFormat ifTrue: [ ^ self parseFormatSix ].
	cmapFormat = self class segmentedCoverageFormat ifTrue: [
		^ self parseFormatTwelve ].
	^ nil
]

{ #category : 'parsing' }
TTCmapTableParser >> parseFormatFour [
	"The subtable of format 4, segment mapping to delta values, read from just past its format
	 word: the segments of the Basic Multilingual Plane, each with an end code, a start code, a
	 delta and an offset to its glyphs, then the mapping those segments state."

	^ self glyphsOfFormatFourSegments: self readFormatFourSegments
]

{ #category : 'parsing' }
TTCmapTableParser >> parseFormatSix [
	"The subtable of format 6, trimmed table, read from just past its format word: one run of
	 code points, starting at a first code point, with a glyph index per code point."

	| firstCode entryCount characterMap |
	entry skip: 4. "length and language"
	firstCode := entry nextUShort.
	entryCount := entry nextUShort.
	characterMap := Array new: entryCount + firstCode withAll: 0.
	entryCount timesRepeat: [
		characterMap at: (firstCode := firstCode + 1) put: entry nextUShort ].
	^ characterMap
]

{ #category : 'parsing' }
TTCmapTableParser >> parseFormatTwelve [
	"The subtable of format 12, segmented coverage, read from just past its format word: a
	 count of groups, then one group of three long words per run of code points — the first
	 code point of the run, the last, and the glyph of the first, the glyphs of a run following
	 one another. It is the only format of this reader whose code points may lie above the
	 Basic Multilingual Plane, so the map it builds is as long as its highest code point.
	 A subtable of no group answers nothing rather than a map of nothing, so that
	 #process goes on to the next subtable the font carries."

	| groupCount groups highestCodePoint characterMap |
	entry skip: 10. "reserved, length and language"
	groupCount := entry nextULong.
	groupCount = 0 ifTrue: [ ^ nil ].
	groups := OrderedCollection new.
	groupCount timesRepeat: [
		groups add: {
				entry nextULong.
				entry nextULong.
				entry nextULong } ].
	highestCodePoint := groups inject: 0 into: [ :highest :group |
		                   highest max: group second ].
	characterMap := Array new: highestCodePoint + 1 withAll: 0.
	groups do: [ :group |
		group first to: group second do: [ :codePoint |
			characterMap
				at: codePoint + 1
				put: group third + codePoint - group first ] ].
	^ characterMap
]

{ #category : 'parsing' }
TTCmapTableParser >> parseFormatZero [
	"The subtable of format 0, byte encoded, read from just past its format word: a glyph index
	 per code point over the 256 code points of a single byte. A length that leaves no byte
	 after the header answers nothing, so #process tries the next subtable."

	| length characterMap |
	length := entry nextUShort - 6. "the header it counts: format, length and language"
	entry skip: 2. "language"
	length <= 0 ifTrue: [ ^ nil ].
	characterMap := Array new: length.
	entry nextBytes: length into: characterMap startingAt: entry offset.
	^ characterMap
]

{ #category : 'parsing' }
TTCmapTableParser >> preferenceOfPlatform: platformId encoding: encodingId [
	"Where a subtable of this platform and encoding stands in the order of preference, or
	 nil when the pair names no Unicode map at all. A nil encoding in the order matches
	 whatever encoding a subtable of that platform carries."

	^ self class subtablePreferences
		  detectIndex: [ :each |
			  each first = platformId and: [ each second isNil or: [ each second = encodingId ] ] ]
		  ifNone: [ nil ]
]

{ #category : 'parsing' }
TTCmapTableParser >> process [
	"Scan the subtable directory for every Unicode character map the font carries, then
	 parse them in the order of preference of #subtablePreferences and answer the first
	 one that reads, as a VGCharacterMap naming the subtable it came from. A subtable of a
	 format this parser does not know answers nothing, so the next one is tried: a font whose
	 preferred map is in format 12 and whose second map is in format 4 is read by the second.
	 Nil means the font maps no Unicode code point we can read, and the caller rejects the font
	 on that.
	 Each rank is held as the read it would make, rather than as the three numbers that read
	 needs, so that no subtable is parsed before its turn comes."

	| initialOffset readsByPreference |
	initialOffset := entry offset.
	readsByPreference := Dictionary new.
	self subtableDirectoryDo: [ :platformId :encodingId :offset |
		(self preferenceOfPlatform: platformId encoding: encodingId) ifNotNil: [ :preference |
			readsByPreference
				at: preference
				ifAbsentPut: [
					[ self
						  mapOfSubtableAt: initialOffset + offset
						  platform: platformId
						  encoding: encodingId ] ] ] ].
	readsByPreference keys asSortedCollection do: [ :preference |
		(readsByPreference at: preference) value ifNotNil: [ :map | ^ map ] ].
	^ nil
]

{ #category : 'parsing' }
TTCmapTableParser >> readFormatFourGlyphArrayPositionsInto: segments [
	"Read the range offset of each segment and tell each segment where its glyphs lie. A format 4
	 offset is counted from the position of the very slot it is read from, so the position of the
	 slot is kept before the read and the glyph of a segment's start code lies at that slot plus
	 the offset. A segment that maps by its delta alone keeps no glyphs, and the position it is
	 given is never read."

	| base |
	base := entry offset.
	segments withIndexDo: [ :segment :segmentIndex |
		segment rangeOffset: entry nextUShort.
		segment glyphArrayBase:
			base + (2 * (segmentIndex - 1)) + segment rangeOffset ].
	^ segments
]

{ #category : 'parsing' }
TTCmapTableParser >> readFormatFourSegmentCodes [
	"The segments of a format 4 subtable, read from just past its language field: the end code,
	 the start code and the delta of each, held in the four parallel arrays the format stores and
	 read in the order it stores them, with the reserved pad between the end codes and the start
	 codes. The range offset of each segment is left unset here and read by
	 readFormatFourRangeOffsetsInto:, because where the glyph array lies is itself part of the
	 glyph arithmetic."

	| segmentCount segments |
	segmentCount := entry nextUShort // 2.
	entry skip: 6. "searchRange, entrySelector, rangeShift"
	segments := (1 to: segmentCount) collect: [ :each |
		            TTCmapFormatFourSegment new ].
	segments do: [ :segment | segment endCode: entry nextUShort ].
	entry skip: 2. "reservedPad"
	segments do: [ :segment | segment startCode: entry nextUShort ].
	segments do: [ :segment | segment delta: entry nextShort ].
	^ segments
]

{ #category : 'parsing' }
TTCmapTableParser >> readFormatFourSegments [
	"The segments of a format 4 subtable, read from just past its format word, each one knowing
	 its codes, its delta and where its glyphs lie. The two steps are read in the order the
	 format stores them."

	entry skip: 4. "length and language"
	^ self readFormatFourGlyphArrayPositionsInto:
		  self readFormatFourSegmentCodes
]

{ #category : 'inspecting' }
TTCmapTableParser >> subtableDescriptions [
	"One Array per subtable of the table this parser reads: the platform, the encoding, the
	 rank of that pair in #subtablePreferences or nil when the pair is no Unicode map, and the
	 format word of the subtable itself. The ranks are asked of #preferenceOfPlatform:encoding:
	 rather than restated, so a reader of this list cannot be told an order the parser does not
	 follow. The directory is walked by #subtableDirectoryDo:, which reads a copy, so answering
	 this question changes nothing."

	| initialOffset descriptions |
	initialOffset := entry offset.
	descriptions := OrderedCollection new.
	self subtableDirectoryDo: [ :platformId :encodingId :offset |
		descriptions add: {
				platformId.
				encodingId.
				(self preferenceOfPlatform: platformId encoding: encodingId).
				(self formatWordAt: initialOffset + offset) } ].
	^ descriptions
]

{ #category : 'parsing' }
TTCmapTableParser >> subtableDirectoryDo: aBlock [
	"Walk the subtable directory, evaluating the block with the platform id, the encoding id
	 and the offset of each subtable, in the order the font wrote them. The offset counts from
	 the start of the table, so a caller adds the entry's own offset to it. The layout of the
	 directory — the version word, the count and the three fields of an entry — is written here
	 alone, because both the parse and the view of this table read it. The walk goes through a
	 copy of the directory entry, so asking it does not move the parser's position."

	| directory subtableCount |
	directory := entry copy.
	directory skip: 2. "skip table version"
	subtableCount := directory nextUShort.
	subtableCount timesRepeat: [
		| platformId encodingId |
		platformId := directory nextUShort.
		encodingId := directory nextUShort.
		aBlock
			value: platformId
			value: encodingId
			value: directory nextULong ]
]
