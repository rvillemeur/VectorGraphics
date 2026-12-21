"
What the shaped-run tests state: that HarfBuzz places one glyph per letter of the sample word
without building an AeFTFace, that the picture is as wide as the last placement and inks that far,
that an empty run still has a picture with nothing on it, that a run prints its word, its size and
its family, and that the Glyphs view fills every cell and opens the glyph a row is about.

The fixture is a font carried in this image's memory, so no file is read and no machine font is
scanned.
"
Class {
	#name : 'VGShapedRunTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Bloc-Tests',
	#package : 'VectorGraphics-Bloc-Tests'
}

{ #category : 'fixture' }
VGShapedRunTest >> sampleEntry [
	"A catalogue entry over a font this project carries in memory, so no file is read and no
	 machine font is scanned."

	^ TTFontCatalogue new addBytes: AeSourceSansPro_Regular fontContentsData
]

{ #category : 'tests' }
VGShapedRunTest >> testARunOfNothingShapesNothingAndStillDrawsAPicture [
	"A run of the empty string places no glyph, and its picture is a sheet of the font's own line
	 height with nothing inked on it."

	| run form |
	run := VGShapedRun
		       entry: self sampleEntry
		       string: ''
		       pixelSize: 22.
	self assert: run glyphArray size equals: 0.
	form := run asForm.
	self assert: form height > 1.
	self assert: ((0 to: form width - 1) allSatisfy: [ :x |
			 (0 to: form height - 1) allSatisfy: [ :y |
				 (form colorAt: x @ y) = Color white ] ])
]

{ #category : 'tests' }
VGShapedRunTest >> testARunPrintsItsWordItsSizeAndTheFamilyItWasShapedThrough [
	"What a reader sees in a list of runs: the word, the pixel size and the family, so two runs
	 of one word at two sizes are told apart without opening either."

	| run |
	run := VGShapedRun
		       entry: self sampleEntry
		       string: 'Pharo'
		       pixelSize: 22.
	self assert: run printString equals: 'a VGShapedRun(''Pharo'' at 22 px in Source Sans Pro)'
]

{ #category : 'tests' }
VGShapedRunTest >> testTheGlyphsViewFillsEveryCellAndDivesIntoTheGlyphItself [
	"The Glyphs view states the placement of each glyph and opens the glyph, not the row: a
	 column block only runs for a drawn row, so the test runs each of them by hand. The dive is
	 checked by what it answers, not by identity: an AeCairoGlyphArray builds a fresh
	 AeCairoGlyph over the same memory on every access."

	| run table items opened |
	run := VGShapedRun
		       entry: self sampleEntry
		       string: 'Pharo'
		       pixelSize: 22.
	table := run inspectorGlyphs:
		         (SpPresenterBuilder newApplication: SpApplication new).
	items := table items.
	self assert: items size equals: 5.
	table columns do: [ :column |
		items do: [ :item |
			self deny: (column evaluation value: item) isEmptyOrNil ] ].
	opened := items first asInspectorModel inspectedObject.
	self assert: opened class equals: AeCairoGlyph.
	self assert: opened index equals: run glyphArray first index
]

{ #category : 'tests' }
VGShapedRunTest >> testTheRunDrawsItsWordAsFarAsHarfbuzzPlacedTheLastGlyph [
	"The picture is wide enough to hold the last glyph HarfBuzz placed and the advance of that
	 glyph, and it inks as far as that glyph. The drawing goes through this project's own context
	 and its own scaled font, so the pixels are the ones a draw of the same run makes."

	| run form lastX inkedColumns |
	run := VGShapedRun
		       entry: self sampleEntry
		       string: 'Pharo'
		       pixelSize: 22.
	form := run asForm.
	lastX := run glyphArray last x.
	self assert: form extent equals: run extent.
	self assert: form width isInteger.
	self assert: form height isInteger.
	self assert: form width > lastX.
	inkedColumns := (0 to: form width - 1) select: [ :x |
		                (0 to: form height - 1) anySatisfy: [ :y |
			                (form colorAt: x @ y) = Color black ] ].
	self deny: inkedColumns isEmpty.
	self assert: inkedColumns last > lastX truncated
]

{ #category : 'tests' }
VGShapedRunTest >> testTheRunShapesItsWordIntoOneGlyphPerCharacterWithoutFreeType [
	"The word of five letters gives five placed glyphs, each one an identifier the face knows,
	 and no AeFTFace is built on the way."

	| run glyphs facesBefore |
	facesBefore := AeFTFace allInstances size.
	run := VGShapedRun
		       entry: self sampleEntry
		       string: 'Pharo'
		       pixelSize: 22.
	glyphs := run glyphArray.
	self assert: glyphs size equals: 5.
	glyphs do: [ :each | self assert: each index > 0 ].
	self assert: AeFTFace allInstances size equals: facesBefore
]
