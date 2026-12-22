"
I state what one glyph of a sheet answers: its code points and characters, its advance in font units, the rows of its Detail tab, the picture it draws over its guides, and how it prints.

Every fixture is the face embedded in this Pharo image, reached through VGGlyphSheet class >> onDefaultFace, so that the numbers I assert are the same in every image of this Pharo and no test depends on the machine's font directory.
"
Class {
	#name : 'VGGlyphSheetRowTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Canvas-Tests-Tests',
	#package : 'VectorGraphics-Canvas-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
VGGlyphSheetRowTest >> countOf: aColor inRow: anInteger of: aForm [
	"How many pixels of one row of the picture carry a colour, read with a tolerance because the
	 rasteriser blends an edge. A dashed guide inks some of its row and leaves the rest white, so
	 a count is the honest question, not a single probe."

	^ (0 to: aForm width - 1) count: [ :column |
		  | pixel |
		  pixel := aForm colorAt: column @ anInteger.
		  ((pixel red - aColor red) abs + ((pixel green - aColor green) abs)
		   + ((pixel blue - aColor blue) abs)) < 0.3 ]
]

{ #category : 'running' }
VGGlyphSheetRowTest >> rowOfTheLetterA [
	"The row of the glyph the character A reaches, in the face embedded in every Pharo image, so
	 the figures a test states are the same on every machine."

	| sheet |
	sheet := VGGlyphSheet onDefaultFace.
	^ sheet rows at: (sheet face glyphIndexForCodePoint: $A codePoint) + 1
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testALabelIsDrawnOnlyWhenTheFaceHoldsAGlyphForEveryCharacterOfIt [
	"The labels are drawn with the face itself, so a symbol font with no digits would print a row
	 of empty boxes. Such a label is left out and the guide is drawn bare."

	| row |
	row := self rowOfTheLetterA.
	self assert: (row canDrawLabel: row ascentLabel).
	self assert: (row canDrawLabel: row descentLabel).
	self deny: (row canDrawLabel: (String with: (Character codePoint: 16r4E00)))
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testARowPrintsAsTheGlyphItStandsFor [
	"A reader looking at a list of rows reads characters, not numbers. A glyph no code point
	 reaches has no character to show, so it prints as its index alone."

	| sheet |
	sheet := VGGlyphSheet onDefaultFace.
	self assert: self rowOfTheLetterA printString equals: 'VGGlyphSheetRow(2, A)'.
	self assert: sheet rows first printString equals: 'VGGlyphSheetRow(0)'.
	self assert: VGGlyphSheetRow new printString equals: 'VGGlyphSheetRow(no sheet)'
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testARowSaysTheAdvanceTheFontGivesItsGlyphInFontUnits [
	"The advance comes from the outline the face parsed, in font units, so a reader sees why a
	 glyph wider than the em square is clipped by the box. Drawing the cell parses that outline
	 anyway, so the column costs nothing on a row that is on screen."

	| sheet |
	sheet := VGGlyphSheet onDefaultFace.
	self assert: self rowOfTheLetterA advance equals: 544.
	self
		assert: (sheet rows at: (sheet face glyphIndexForCodePoint: Character space codePoint) + 1)
				advance
		equals: 200.
	self assert: sheet rows first advance equals: 653
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testARowSaysWhichCodePointsReachItsGlyphAndWhichCharactersThoseAre [
	"The two text columns of a row. The code points are written the way the Unicode standard
	 writes them, by the reader's own labelling, and the characters are the characters themselves,
	 which is the fastest way to recognise a glyph. A glyph no code point reaches says so in both
	 columns with an empty string."

	| sheet |
	self assert: self rowOfTheLetterA codePointLabel equals: 'U+0041'.
	self assert: self rowOfTheLetterA characters equals: 'A'.
	sheet := VGGlyphSheet onDefaultFace.
	self assert: sheet rows first codePointLabel equals: ''.
	self assert: sheet rows first characters equals: ''
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testEveryGuideOfThePictureIsLabelledWithTheMetricItStandsFor [
	"A line with no figure beside it tells a reader nothing. Each guide names the metric it
	 draws and states its value in font units, so the picture is read without the Detail tab."

	| row |
	row := self rowOfTheLetterA.
	self
		assert: row guideLabels
		equals: #( 'em 1000' 'ascent 984' 'baseline 0' 'descent -273' 'advance 544' )
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testTheAscentAndDescentGuidesAreDashedWhereTheFaceSaysTheyAre [
	"The two vertical metrics of the face, drawn dashed so that they read as the face's own
	 figures and not as part of the glyph. The ascent is above the baseline and the descent
	 below it, which is what their signs say in font units."

	| row form ascentRow descentRow |
	row := self rowOfTheLetterA.
	form := row pictureForm.
	ascentRow := row pictureYOfUnits: row face ascent.
	descentRow := row pictureYOfUnits: row face descent.
	self assert: ascentRow < row pictureOrigin y.
	self assert: descentRow > row pictureOrigin y.
	self
		assert: (self countOf: row verticalMetricColor inRow: ascentRow of: form) > 20.
	self
		assert: (self countOf: row verticalMetricColor inRow: descentRow of: form) > 20.
	self
		assert:
		(self countOf: Color white inRow: ascentRow of: form) > 20
		description: 'the guide is dashed, so its row is not inked end to end'
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testTheDetailOfARowStatesTheGlyphAndTheFaceItIsAGlyphOf [
	"The Detail tab. The glyph's own facts come from the outline the face parsed, and the three
	 face rows are there because a row opened on its own, out of the sheet, must still say which
	 font it is a glyph of and at what scale its numbers are read."

	| row detail |
	row := self rowOfTheLetterA.
	detail := Dictionary newFrom: row detailRows.
	self
		assert: (row detailRows collect: [ :each | each key ])
		equals: #( 'Glyph index' 'Code points' 'Characters' 'Advance in font units'
			   'Bounds in font units' 'Contours' 'Points' 'Inks anything' 'Family name'
			   'Style name' 'Units per em' ).
	self
		assert: (#( 'Glyph index' 'Code points' 'Characters' 'Advance in font units'
			     'Contours' 'Points' 'Inks anything' 'Family name' 'Style name'
			     'Units per em' ) collect: [ :each | detail at: each ])
		equals: { row glyphIndex. 'U+0041'. 'A'. 544. 2. row pointCount. true.
				'Source Sans Pro'. 'Regular'. 1000 }.
	self
		assert: (detail at: 'Bounds in font units')
		equals: row outline boundsRectangle
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testTheDetailViewFillsEveryCellOfEveryRow [
	"The tab a reader opens on a glyph. It asks #detailRows rather than restating the facts, so
	 the tab cannot drift from what the row answers."

	| table |
	table := self rowOfTheLetterA inspectorDetail:
		         (SpPresenterBuilder newApplication: SpApplication new).
	self assert: table items size equals: self rowOfTheLetterA detailRows size.
	table items do: [ :item |
		table columns do: [ :column | self deny: (column evaluation value: item) isNil ] ].
	self
		assert: (table columns collect: [ :each | each title ])
		equals: #( 'What' 'Value' )
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testTheLabelsAreSetInTheGutterTheGlyphNeverReaches [
	"The labels are drawn to the left of the em square, in a gutter the glyph cannot reach, so
	 that no figure is lost under a stem. The band read here lies between the ascent guide and
	 the baseline guide, so the only ink it can hold is the baseline label's own."

	| row form band |
	row := self rowOfTheLetterA.
	form := row pictureForm.
	band := 0.
	0 to: row pictureInsetTopLeft x - 1 do: [ :column |
		row baselineRow - 16 to: row baselineRow - 2 do: [ :line |
			(form colorAt: column @ line) = Color white ifFalse: [
				band := band + 1 ] ] ].
	self assert: band > 50 description: 'the baseline label inks the left gutter'
]

{ #category : 'tests' }
VGGlyphSheetRowTest >> testThePictureOfARowDrawsTheGlyphOverTheGuidesItIsMeasuredAgainst [
	"The Picture tab: the glyph large, over a baseline, the em box and the advance, so the numbers
	 of the Detail tab are visible as lines. A glyph that inks nothing still shows the guides,
	 which is how a reader sees that a space of 200 units is a space and not a missing drawing."

	| row sheet space |
	row := self rowOfTheLetterA.
	self assert: row pictureForm extent equals: row pictureExtent.
	self assert: row pictureForm bits asSet size > 2.
	sheet := VGGlyphSheet onDefaultFace.
	space := sheet rows
		         at: (sheet face glyphIndexForCodePoint: Character space codePoint) + 1.
	self deny: space inksAnything.
	self deny: space pictureForm bits asSet size equals: 1.
	self assert: (row columnOfTheAdvance between: 1 and: row pictureExtent x)
]
