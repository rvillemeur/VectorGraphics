"
The facts of a glyph source whose outlines are Type 2 charstrings in one `CFF ` table. My font is the one `VGFontBytesFixture` assembles around a charstring, and the common facts of any source are my superclass's.
"
Class {
	#name : 'TTCffGlyphSourceTest',
	#superclass : 'TTGlyphSourceTest',
	#category : 'VectorGraphics-TrueType-Tests-Tests',
	#package : 'VectorGraphics-TrueType-Tests',
	#tag : 'Tests'
}

{ #category : 'fixtures' }
TTCffGlyphSourceTest >> subjectFontBytes [
	"A font whose one drawn glyph is the same square, said as a Type 2 charstring in one CFF
	 table and in no glyf table at all."

	^ VGFontBytesFixture cffFontBytes
]

{ #category : 'tests' }
TTCffGlyphSourceTest >> testTheCarriedOpenTypeFontReadsItsCharstrings [
	"The repository carries SourceSerif4-Regular.otf, whose outlines are Type 2 charstrings in a
	 CFF table and in no glyf table at all, so this reads a real font of that shape rather than
	 the bytes VGFontBytesFixture assembles. The figures are pinned: they change only if the
	 carried file changes. A checkout that has lost the file fails here rather than skipping."

	| path bytes directory source outline |
	path := TrueTypeExamples repositoryFontPathNamed: 'SourceSerif4-Regular.otf'.
	path ifNil: [
		^ self skip: 'There is no checkout of VectorGraphics in this image' ].
	self assert: path exists description: 'the checkout has lost ' , path pathString.
	bytes := path binaryReadStreamDo: [ :stream | stream contents ].
	directory := TTFontReader buildTableDirectory: bytes offset: 0.
	self assert: (directory includesKey: 'CFF ').
	self deny: (directory includesKey: 'CFF2').
	self deny: (directory includesKey: 'glyf').
	source := TrueTypeExamples glyphSourceForFontBytes: bytes.
	self assert: source class equals: TTCffGlyphSource.
	self assert: source glyphCount equals: 1464.
	outline := source outlineOfGlyphAt: 5.
	self assert: outline contours size equals: 2
]

{ #category : 'tests' }
TTCffGlyphSourceTest >> testTheGlyphsViewSaysWhichCharstringsAreDrawnAndDrawsNone [
	"The view a reader opens on the source of a CFF font says, of every glyph, whether its
	 charstring has been interpreted yet and the advance width hmtx filled in, which costs no
	 charstring. Opening the view must leave every glyph undrawn, or the inspector would
	 answer the question it is asked by changing the object it is showing. The columns are
	 named, because a column of figures nobody can name says nothing."

	| source builder presenter rows |
	source := self sourceForFontBytes: self subjectFontBytes.
	builder := SpPresenterBuilder newApplication: SpApplication new.
	presenter := (StInspectionContext new
		              inspectedObject: source;
		              methodSelector: #inspectorGlyphs:;
		              yourself) basicNewInspectionPresenter: builder.
	self
		assert: (presenter columns collect: [ :each | each title ]) asArray
		equals: #( 'Glyph' 'Drawn' 'Advance' ).
	rows := presenter items collect: [ :item |
		        presenter columns collect: [ :column |
			        column evaluation value: item ] ].
	self
		assert: (rows collect: [ :each | each asArray ]) asArray
		equals: {
				#( '0' 'no' '500' ).
				#( '1' 'no' '500' ) }.
	self
		assert: ((0 to: source glyphCount - 1) allSatisfy: [ :index |
				 (source glyphAt: index) isDrawn not ])
]
