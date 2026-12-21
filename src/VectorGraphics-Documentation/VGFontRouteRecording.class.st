"
I am the order of the font route, recorded from a real run.

The *Architecture* tabs of this documentation say what the classes of the route hold. They
cannot say in which order the layers hand the work on, because that is a fact about a run and
not about a declaration. I hold it: a declared list of the methods that are the crossings of
the route, one line saying what each crossing is for, and the rows of one real recording.

The recording is taken through meta-links, by `AlgoMetaLinkRecorder`, on the declared methods
alone. No production method is instrumented: the links go on, the run happens, and the links
come off again in an `ensure:` block. The route crosses Bloc and Alexandrie, which this
project may not edit, and this is what lets it be recorded all the same.

The rows are kept in `recordedRoute` as a fixture, so a reader opening the *Hand-offs* tab
instruments nothing and waits for nothing. The run they were taken from is
`VGAeRendererExamples spaceWithTextDrawnIntoAPixelBuffer`: a Bloc space of text drawn
headless into a pixel buffer, through this project's font engine. Which run is recorded is a
fact about the examples, so the block is the caller's and this package names no example.
`VGFontRouteRecordingGateTest` records that same run again and compares it with the fixture,
which is what keeps the fixture true; that gate recompiles sixteen methods of three projects
and draws a real frame, so it is slow and is run on its own.

```
VGFontRouteRecording fromFixture
VGFontRouteRecording fromLiveRecordingOf: [
	VGAeRendererExamples spaceWithTextDrawnIntoAPixelBuffer ]
```
"
Class {
	#name : 'VGFontRouteRecording',
	#superclass : 'Object',
	#instVars : [
		'handOffs'
	],
	#category : 'VectorGraphics-Documentation',
	#package : 'VectorGraphics-Documentation'
}

{ #category : 'declarations' }
VGFontRouteRecording class >> declarationOfHandOff: aSelector [
	"The declared crossing of this selector — class, selector and note — or nil when no
	 declaration names it. One lookup answers both the class a recorded hand-off sits on and
	 the note it carries, which a recording needs together."

	^ self declaredHandOffs
		  detect: [ :each | each second = aSelector ]
		  ifNone: [ nil ]
]

{ #category : 'recording' }
VGFontRouteRecording class >> declaredHandOffMethods [
	"The declared pairs resolved to the methods this image holds now. A pair that resolves
	 to nothing is left out rather than raising, because a route recorded in an image
	 missing a layer is still worth having; the gate is what states that none is
	 missing."

	^ self declaredHandOffPairs
		  select: [ :each |
			  | class |
			  class := Smalltalk globals at: each first ifAbsent: [ nil ].
			  class notNil and: [ class includesSelector: each second ] ]
		  thenCollect: [ :each |
		  (Smalltalk globals at: each first) >> each second ]
]

{ #category : 'declaring' }
VGFontRouteRecording class >> declaredHandOffPairs [
	"The declared crossings as class name and selector pairs, which is what a reader asking
	 which methods are recorded wants. Derived from #declaredHandOffs, so the pairs and the
	 notes cannot disagree."

	^ self declaredHandOffs collect: [ :each |
		  {
			  each first.
			  each second } ]
]

{ #category : 'declaring' }
VGFontRouteRecording class >> declaredHandOffs [
	"The crossings this documentation records, one per layer of the font route: the class, the
	 selector, and what the crossing is for. One list, because a class and a note kept in two
	 lists keyed by the same selector are two lists that can disagree — a crossing added to one
	 of them reads as a selector no class resolves, or as a row with no note.
	 They are named rather than searched for, because a search would quietly follow the route
	 into whatever else it happened to reach; and the class is a name rather than a compiled
	 method, because a method with a link on it is a recompiled copy, so the list is read afresh
	 each time it is installed. The note is kept once per method rather than once per recorded
	 row, because the same method is crossed as many times as there are glyphs.
	 The run crosses Bloc and Alexandrie, which this project may not edit. No production
	 method is instrumented: the links are put on and taken off again by the recorder."

	^ {
		  { #VGFontManager. #detectFamilyName:slant:weight:stretch:ifNone:.
		  'Bloc asks for a family by name, slant, weight and stretch; this project''s
		   manager answers instead of FreeType''s' }.
		  { #VGFontFace. #glyphIndexForCodePoint:.
		  'a character becomes a glyph index, read from the cmap of the file' }.
		  { #VGFontFace. #outlineOfGlyphAt:.
		  'the contours of one glyph, read from the font file and cached on the face' }.
		  { #VGScaledFont. #computeFontExtents.
		  'the ascent, descent and height a line of this font needs' }.
		  { #VGScaledFont. #glyphsOf:size:.
		  'a run of glyphs is turned into the array a draw walks' }.
		  { #VGScaledFont. #deviceContoursOfGlyphAt:underMatrix:at:.
		  'the contours of a glyph placed by the matrix, in device space' }.
		  { #VGScaledFont. #userSpaceContoursOfGlyphAt:.
		  'the contours of a glyph at the font size, before any placing' }.
		  { #VGGlyphAtlas. #maskForGlyph:phase:matrix:ifAbsentPut:.
		  'the atlas answers a rasterised mask, or rasterises one for this phase' }.
		  { #VGAeTextFont. #poseOnAeContext:.
		  'this project''s font takes the seat Alexandrie keeps for a scaled font' }.
		  { #VGAeTextFont. #showGlyphs:size:onAeContext:.
		  'the glyphs of a run are drawn onto the Cairo context, one mask each' }.
		  { #VGAeTextFont. #cairoMaskForGlyph:atPhase:underMatrix:onAeContext:.
		  'one glyph becomes a Cairo surface the draw can blit' }.
		  { #VGAeTextContext. #showGlyphs:size:.
		  'Alexandrie''s text context hands the run to the posed font' }.
		  { #VGAeTextContext. #getGlyphExtentsOf:size:into:.
		  'the geometry of a laid out run, which Bloc measures a paragraph with' }.
		  { #AeCanvas. #drawGlyphs:font:.
		  'the canvas draws a run of glyphs with a font' }.
		  { #BlTextElement. #aeDrawGeometryOn:.
		  'a text element of the scene graph draws itself' }.
		  { #BARenderer. #render:.
		  'Bloc renders the space, which is where a frame of this route starts' } }
]

{ #category : 'instance creation' }
VGFontRouteRecording class >> fromFixture [
	"The kept recording, read back with nothing recorded and nothing waited for. This is what
	 the Hand-offs tab of the font engine shows."

	^ self fromRoute: self recordedRoute
]

{ #category : 'instance creation' }
VGFontRouteRecording class >> fromLiveRecordingOf: aBlock [
	"The route recorded again, now, from aBlock. Sixteen methods of three projects are
	 recompiled by the links going on and off again, and a real frame of text is drawn, so
	 this takes seconds where #fromFixture takes none. It is what the gate compares the
	 fixture against."

	^ self fromRoute: (self routeOfATrace: (self recordTheRouteOf: aBlock))
]

{ #category : 'instance creation' }
VGFontRouteRecording class >> fromRoute: aCollection [
	"A recording over rows of order, depth and selector, whichever they came from: the
	 fixture or a live run. One route is read one way only, which is what lets the gate
	 compare the two.
	 The declaration of each selector is read once and gives the hand-off both its note and the
	 class it sits on, so that the hand-off can answer its own method without asking this class
	 again. A row whose selector is undeclared becomes a hand-off with neither."

	^ self new setHandOffs: (aCollection collect: [ :each |
			   | declaration handOff |
			   declaration := self declarationOfHandOff: each third.
			   handOff := VGFontHandOff
				              order: each first
				              depth: each second
				              selector: each third
				              note: (declaration ifNotNil: [ :one | one third ]).
			   handOff methodClassName:
					   (declaration ifNotNil: [ :one | one first ]).
			   handOff ])
]

{ #category : 'declaring' }
VGFontRouteRecording class >> handOffNotes [
	"What each crossing is for, keyed by selector, for the row that shows it. Derived from
	 #declaredHandOffs, so a crossing cannot be declared without its note."

	^ Dictionary newFrom: (self declaredHandOffs collect: [ :each |
			   each second -> each third ])
]

{ #category : 'declaring' }
VGFontRouteRecording class >> noteFor: aSelector [
	"What the crossing of this method is for, or nil when the method is not one of the
	 declared hand-offs."

	^ self handOffNotes at: aSelector ifAbsent: [ nil ]
]

{ #category : 'recording' }
VGFontRouteRecording class >> recordTheRouteOf: aBlock [
	"Record the route again, by running aBlock with meta-links on the declared methods. The
	 recorder takes every link off again whatever the run does, so no production method is
	 left changed.
	 The block is the caller''s because this package names no example: which run is
	 recorded is a fact about the examples, and the one the fixture was taken from is
	 named in my class comment and in the gate that re-records it."

	^ AlgoMetaLinkRecorder
		  record: aBlock
		  atMethods: self declaredHandOffMethods
		  subject: VGFontEngine
]

{ #category : 'fixture' }
VGFontRouteRecording class >> recordedRoute [
	"The hand-offs of one real run, in order: the order of the step, how deep it is
	 nested, and the method crossed. This is a recording of
	 `VGAeRendererExamples spaceWithTextDrawnIntoAPixelBuffer`, taken through meta-links
	 on the declared methods and kept here so that a reader never instruments anything.
	 `VGFontRouteRecordingGateTest` records the run again and compares it with these
	 rows, which is what keeps them true."

	^ {
		  #( 1 0 #detectFamilyName:slant:weight:stretch:ifNone: ).
		  #( 2 0 #glyphIndexForCodePoint: ).
		  #( 3 0 #outlineOfGlyphAt: ).
		  #( 4 0 #glyphIndexForCodePoint: ).
		  #( 5 0 #outlineOfGlyphAt: ).
		  #( 6 0 #glyphIndexForCodePoint: ).
		  #( 7 0 #outlineOfGlyphAt: ).
		  #( 8 0 #glyphIndexForCodePoint: ).
		  #( 9 0 #outlineOfGlyphAt: ).
		  #( 10 0 #glyphIndexForCodePoint: ).
		  #( 11 0 #outlineOfGlyphAt: ).
		  #( 12 0 #computeFontExtents ).
		  #( 13 0 #poseOnAeContext: ).
		  #( 14 0 #getGlyphExtentsOf:size:into: ).
		  #( 15 1 #glyphsOf:size: ).
		  #( 16 1 #outlineOfGlyphAt: ).
		  #( 17 1 #outlineOfGlyphAt: ).
		  #( 18 1 #outlineOfGlyphAt: ).
		  #( 19 1 #outlineOfGlyphAt: ).
		  #( 20 1 #outlineOfGlyphAt: ).
		  #( 21 1 #outlineOfGlyphAt: ).
		  #( 22 0 #render: ).
		  #( 23 1 #aeDrawGeometryOn: ).
		  #( 24 2 #drawGlyphs:font: ).
		  #( 25 3 #poseOnAeContext: ).
		  #( 26 3 #showGlyphs:size: ).
		  #( 27 4 #showGlyphs:size:onAeContext: ).
		  #( 28 5 #glyphsOf:size: ).
		  #( 29 5 #maskForGlyph:phase:matrix:ifAbsentPut: ).
		  #( 30 6 #cairoMaskForGlyph:atPhase:underMatrix:onAeContext: ).
		  #( 31 7 #deviceContoursOfGlyphAt:underMatrix:at: ).
		  #( 32 8 #userSpaceContoursOfGlyphAt: ).
		  #( 33 9 #outlineOfGlyphAt: ).
		  #( 34 5 #maskForGlyph:phase:matrix:ifAbsentPut: ).
		  #( 35 6 #cairoMaskForGlyph:atPhase:underMatrix:onAeContext: ).
		  #( 36 7 #deviceContoursOfGlyphAt:underMatrix:at: ).
		  #( 37 8 #userSpaceContoursOfGlyphAt: ).
		  #( 38 9 #outlineOfGlyphAt: ).
		  #( 39 5 #maskForGlyph:phase:matrix:ifAbsentPut: ).
		  #( 40 6 #cairoMaskForGlyph:atPhase:underMatrix:onAeContext: ).
		  #( 41 7 #deviceContoursOfGlyphAt:underMatrix:at: ).
		  #( 42 8 #userSpaceContoursOfGlyphAt: ).
		  #( 43 9 #outlineOfGlyphAt: ).
		  #( 44 5 #maskForGlyph:phase:matrix:ifAbsentPut: ).
		  #( 45 5 #maskForGlyph:phase:matrix:ifAbsentPut: ).
		  #( 46 6 #cairoMaskForGlyph:atPhase:underMatrix:onAeContext: ).
		  #( 47 7 #deviceContoursOfGlyphAt:underMatrix:at: ).
		  #( 48 8 #userSpaceContoursOfGlyphAt: ).
		  #( 49 9 #outlineOfGlyphAt: ) }
]

{ #category : 'recording' }
VGFontRouteRecording class >> routeOfATrace: aTrace [
	"A recorded trace read as the rows the fixture is written in, so a live recording and
	 the fixture are compared one way only."

	^ aTrace steps collect: [ :each |
		  { each index. each depth. each phase } ]
]

{ #category : 'inspector' }
VGFontRouteRecording >> handOffNoteIn: aBuilder for: aTable [
	"The note pane of the Hand-offs tab: a text that is not editable, holding the whole note of
	 the row selected in the table above it. Most notes are longer than the column shows, and a
	 Spec table activates per row and never per column, so the note needs a place of its own. A
	 row with no note, and no row at all, both read as empty."

	| note |
	note := aBuilder newText
		        beNotEditable;
		        text: '';
		        yourself.
	aTable whenSelectionChangedDo: [ :selection |
		note text: (selection selectedItem
				 ifNil: [ '' ]
				 ifNotNil: [ :handOff | handOff note ifNil: [ '' ] ]) ].
	^ note
]

{ #category : 'inspector' }
VGFontRouteRecording >> handOffTableIn: aBuilder [
	"The table of the Hand-offs tab: one row per method crossed, in the order one real frame of
	 text crossed them, the nesting shown by indenting the name, and the note saying what the
	 crossing is for. The rows are the kept recording, so building this records nothing. A row
	 dives into the method it names, which the hand-off itself decides."

	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Step'
				    evaluated: [ :each | each order printString ])
				   width: 44;
				   yourself);
		  addColumn: (SpStringTableColumn
				   title: 'Hand-off'
				   evaluated: [ :each | each indentedSelector ]);
		  addColumn: (SpStringTableColumn
				   title: 'What the crossing is for'
				   evaluated: [ :each | each note ]);
		  items: handOffs;
		  yourself
]

{ #category : 'accessing' }
VGFontRouteRecording >> handOffs [
	^ handOffs
]

{ #category : 'inspector' }
VGFontRouteRecording >> inspectorHandOffs: aBuilder [
	<inspectorPresentationOrder: 10 title: 'Hand-offs'>
	"The order of the route, read two ways. The table above holds one row per method crossed,
	 and opening a row opens that method, because a hand-off answers the model of its own
	 method. The text below holds the whole note of the selected row. The rows are the kept
	 recording, so opening this tab records nothing."

	| table |
	table := self handOffTableIn: aBuilder.
	^ aBuilder newPresenter
		  layout: (SpBoxLayout newTopToBottom
				   add: table;
				   add: (self handOffNoteIn: aBuilder for: table) height: 72;
				   yourself);
		  yourself
]

{ #category : 'inspector' }
VGFontRouteRecording >> inspectorHandOffsContext: aContext [
	"Nothing to show when nothing was recorded."

	aContext active: handOffs notEmpty
]

{ #category : 'printing' }
VGFontRouteRecording >> printOn: aStream [
	aStream
		nextPutAll: 'font route of ';
		print: handOffs size;
		nextPutAll: ' hand-offs'
]

{ #category : 'accessing' }
VGFontRouteRecording >> route [
	"My hand-offs as the rows the fixture is written in, so a recording and the fixture are
	 compared as like for like."

	^ handOffs collect: [ :each |
		  { each order. each depth. each selector } ]
]

{ #category : 'initialization' }
VGFontRouteRecording >> setHandOffs: aCollection [
	handOffs := aCollection asArray
]
