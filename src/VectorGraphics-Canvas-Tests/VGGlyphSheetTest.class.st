"
I test `VGGlyphSheet`: the rows it builds over a font file, the fit of the font into the box, the cell it draws for one glyph, and the two tabs a reader opens.

Every figure here is read from the face embedded in this image, Source Sans Pro Regular, through `VGGlyphSheet class >> onDefaultFace`: 1942 glyphs, 1298 code points mapped, 644 glyphs no code point reaches, 1257 units of height per 1000 of em. The face comes from the sheet rather than from `VGFontFace`, because `VectorGraphics-Canvas-Tests` may not name `VectorGraphics-Canvas-Fonts`.

The view tests fill the first rows only. A cell costs about 5 ms, so filling all of them would be ten seconds for one assertion.
"
Class {
	#name : 'VGGlyphSheetTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Canvas-Tests-Tests',
	#package : 'VectorGraphics-Canvas-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
VGGlyphSheetTest >> testABiggerBoxDrawsBiggerGlyphsAndForgetsTheFontBuiltForTheOldOne [
	"The box is the sheet's one setting: a reader who wants bigger glyphs sets a bigger box, and
	 the size follows from the face's metrics again. The scaled font built for the old box is
	 dropped, so the cells are not drawn at the size the old box asked for."

	| sheet small big |
	sheet := VGGlyphSheet onDefaultFace.
	small := sheet pixelSize.
	sheet boxExtent: 64 @ 72.
	big := sheet pixelSize.
	self assert: big > ((small * 2) - 1).
	self assert: (sheet formOfGlyphAt: 2) extent equals: 64 @ 72.
	self assert: sheet scaledFont fontMatrix scaleFactors equals: big @ big
]

{ #category : 'tests' }
VGGlyphSheetTest >> testAGlyphIsDrawnIntoTheBoxAndAGlyphThatInksNothingLeavesItWhite [
	"One cell, drawn through this project's own rasteriser: the box extent whatever the glyph, the
	 glyph on white, and nothing but white for a glyph with no ink of its own, which is what the
	 space is. The letter cell holds 72 distinct pixel words, the blank one holds a single white."

	| sheet letter blank |
	sheet := VGGlyphSheet onDefaultFace.
	letter := sheet formOfGlyphAt: (sheet face glyphIndexForCodePoint: $A codePoint).
	blank := sheet formOfGlyphAt: (sheet face glyphIndexForCodePoint: Character space codePoint).
	self assert: letter extent equals: sheet boxExtent.
	self assert: blank extent equals: sheet boxExtent.
	self assert: letter bits asSet size > 1.
	self assert: blank bits asSet size equals: 1.
	self assert: (blank colorAt: sheet boxExtent // 2) equals: Color white
]

{ #category : 'tests' }
VGGlyphSheetTest >> testASheetAnswersEveryCodePointThatReachesAGlyphAndNoneForTheRest [
	"The sheet reads the face's own character map backwards: a glyph answers the code points that
	 reach it, in order, and a glyph no code point reaches answers an empty collection. 644 of the
	 1942 glyphs of the embedded face are of the second kind, glyph 0 among them."

	| sheet reached unreached |
	sheet := VGGlyphSheet onDefaultFace.
	reached := sheet face glyphIndexForCodePoint: $A codePoint.
	self assert: reached equals: 2.
	self assert: (sheet codePointsAt: reached) asArray equals: { $A codePoint }.
	self assert: (sheet codePointsAt: 0) isEmpty.
	unreached := sheet glyphIndexes select: [ :each | (sheet codePointsAt: each) isEmpty ].
	self assert: unreached size equals: 644
]

{ #category : 'tests' }
VGGlyphSheetTest >> testASheetHasOneRowPerGlyphOfItsFace [
	"Every graphical face of the font file, not only the ones a code point reaches: the embedded
	 Source Sans Pro Regular holds 1942 glyphs and its character map reaches 1298 of them. The row
	 of glyph 0 is there too, which is .notdef."

	| sheet |
	sheet := VGGlyphSheet onDefaultFace.
	self assert: sheet glyphIndexes size equals: sheet face glyphCount.
	self assert: sheet glyphIndexes size equals: 1942.
	self assert: sheet glyphIndexes first equals: 0.
	self assert: sheet glyphIndexes last equals: sheet face glyphCount - 1
]

{ #category : 'tests' }
VGGlyphSheetTest >> testASheetSaysWhichFontItIsASheetOf [
	"A reader looking at a list of sheets reads the font from the printString, and a sheet with no
	 face says that rather than raising."

	self
		assert: VGGlyphSheet onDefaultFace printString
		equals: 'VGGlyphSheet(Source Sans Pro Regular, 1942 glyphs)'.
	self assert: VGGlyphSheet new printString equals: 'VGGlyphSheet(no face)'
]

{ #category : 'tests' }
VGGlyphSheetTest >> testTheFaceItselfCarriesTheGlyphsTabAndBuildsItThroughASheet [
	"The tab a reader opens on a font file. It is an extension method this package owns, because
	 the face's own package may not name a surface, and it answers the same table the sheet does:
	 one row per glyph of that face."

	| face table |
	face := VGGlyphSheet onDefaultFace face.
	table := face inspectorGlyphs: (SpPresenterBuilder newApplication: SpApplication new).
	self assert: table items size equals: face glyphCount.
	self
		assert: (table columns collect: [ :each | each title ])
		equals: #( 'Glyph index' 'Picture' 'Code points' 'Character'
			   'Advance in font units' ).
	self assert: (face class includesSelector: #inspectorGlyphsContext:)
]

{ #category : 'tests' }
VGGlyphSheetTest >> testTheFitViewStatesBothFitsAndWhichOfThemTheSizeIs [
	"The size is the smaller of two fits, so the tab states both: a reader who sees 25 against 28
	 knows the height is what bound it, and which figure to change to make the glyphs bigger."

	| sheet rows |
	sheet := VGGlyphSheet onDefaultFace.
	rows := sheet fitRows.
	self
		assert: (rows detect: [ :each | each key = 'Fit from the height' ]) value
		equals: sheet fitFromHeight.
	self
		assert: (rows detect: [ :each | each key = 'Fit from the width' ]) value
		equals: sheet fitFromWidth.
	self assert: sheet fitFromHeight < sheet fitFromWidth.
	self assert: sheet pixelSize equals: sheet fitFromHeight
]

{ #category : 'tests' }
VGGlyphSheetTest >> testTheFitViewStatesTheBoxTheSizeAndTheMetricsTheSizeCameFrom [
	"The second tab: why the glyphs are the size they are. It asks the sheet for the same figures
	 the drawing asks for, so the tab cannot state a size the cells are not drawn at."

	| sheet table |
	sheet := VGGlyphSheet onDefaultFace.
	table := sheet inspectorFit: (SpPresenterBuilder newApplication: SpApplication new).
	self
		assert: (table items collect: [ :each | each key ])
		equals: #( 'Box' 'Margin' 'Fit from the height' 'Fit from the width' 'Pixel size'
			   'Baseline from the top' 'Units per em' 'Ascent in font units'
			   'Descent in font units' 'Glyphs' ).
	table items do: [ :item |
		table columns do: [ :column | self deny: (column evaluation value: item) isNil ] ].
	self assert: (table items detect: [ :each | each key = 'Glyphs' ]) value equals: 1942
]

{ #category : 'tests' }
VGGlyphSheetTest >> testTheFontIsScaledToFitTheBoxFromTheFacesOwnMetrics [
	"The box is fixed and the font is scaled into it: the height the face asks for, ascent less
	 descent, has to fit the box height less the margins, and the em square has to fit its width.
	 The smaller of the two scales wins. The embedded face asks for 1257 units of height, 984 of
	 ascent and 273 of descent, per 1000 of em, so a 32 by 36 box with a margin of 2 leaves 32
	 pixels of height and gives a size of 32 * 1000 / 1257, which is 25.46 and rounds to 25,
	 driven by the height and not by the width."

	| sheet |
	sheet := VGGlyphSheet onDefaultFace.
	self assert: sheet boxExtent equals: 32 @ 36.
	self assert: sheet margin equals: 2.
	self assert: sheet pixelSize rounded equals: 25.
	self assert: sheet pixelSize < 28.
	self
		assert: (sheet pixelSize * (sheet face ascent - sheet face descent)
				 / sheet face unitsPerEm) <= (sheet boxExtent y - (2 * sheet margin))
]

{ #category : 'tests' }
VGGlyphSheetTest >> testTheGlyphsViewGivesEachRowRoomForItsPicture [
	"FTTableMorph forces every cell to one row height, 20.33 px by default, which cuts a 36 px
	 picture at the top and the bottom. The view asks for the box it draws into, so the glyph is
	 whole. The ask has to wait for the widget: made before the build it is dropped silently."

	| sheet table height |
	sheet := VGGlyphSheet onDefaultFace.
	table := sheet inspectorGlyphs: (SpPresenterBuilder newApplication: SpApplication new).
	table build.
	height := nil.
	table withAdapterDo: [ :adapter | height := adapter widget rowHeight ].
	self assert: height equals: sheet boxExtent y + 4.
	self assert: height > sheet boxExtent y
]

{ #category : 'tests' }
VGGlyphSheetTest >> testTheGlyphsViewHasOneRowPerGlyphAndFillsEveryColumnOfItsFirstRows [
	"The tab a reader opens. One row per glyph of the face, five columns, and a column block that
	 runs only for a drawn row, which is what makes a sheet of 1942 glyphs open at once. The first
	 rows are filled here rather than all of them, because drawing every cell is seconds of work."

	| sheet table |
	sheet := VGGlyphSheet onDefaultFace.
	table := sheet inspectorGlyphs:
		         (SpPresenterBuilder newApplication: SpApplication new).
	self assert: table items size equals: sheet face glyphCount.
	self
		assert: (table columns collect: [ :each | each title ])
		equals: #( 'Glyph index' 'Picture' 'Code points' 'Character'
			   'Advance in font units' ).
	(table items first: 3) do: [ :item |
		table columns do: [ :column | self deny: (column evaluation value: item) isNil ] ].
	self
		assert: ((table columns detect: [ :each | each title = 'Picture' ]) evaluation
				 value: (table items at: 3)) extent
		equals: sheet boxExtent
]

{ #category : 'tests' }
VGGlyphSheetTest >> testTheRowsOfTheSheetAreGlyphsAndNotTheirNumbers [
	"A reader who clicks a row wants the glyph, not its index: an Integer item sends the inspector
	 to Integer, which answers in hex and octal and knows nothing of the font. So an item is a
	 glyph of this sheet, which carries the tabs that say what it is."

	| sheet rows |
	sheet := VGGlyphSheet onDefaultFace.
	rows := sheet rows.
	self assert: rows size equals: sheet face glyphCount.
	self assert: rows first class equals: VGGlyphSheetRow.
	self assert: rows first glyphIndex equals: 0.
	self assert: rows last glyphIndex equals: sheet face glyphCount - 1.
	self assert: (rows at: 3) sheet identicalTo: sheet.
	self assert: (rows at: 3) characters equals: 'A'
]
