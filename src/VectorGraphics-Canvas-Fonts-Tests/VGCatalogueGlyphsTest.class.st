"
I hold the gates of the Glyphs tab that VectorGraphics-Canvas adds to a catalogued face.

TTFontCatalogueEntry is read by the font reader, which knows no surface, so the tab that draws its glyphs cannot live in its own package. The two extension methods inspectorGlyphs: and inspectorGlyphsContext: live in VectorGraphics-Canvas and build a VGGlyphSheet over a VGFontFace read from the entry's own bytes. My tests state that the sheet is the face of that entry, and that an entry the scan refused offers no tab at all.
"
Class {
	#name : 'VGCatalogueGlyphsTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Canvas-Fonts-Tests-Tests',
	#package : 'VectorGraphics-Canvas-Fonts-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
VGCatalogueGlyphsTest >> entryOfTheEmbeddedFace [
	"A catalogue that has met the face every Pharo image carries, and the entry it made of it.
	 Nothing here touches the machine's font directories, so the figures are the same anywhere."

	^ TTFontCatalogue new addBytes: VGFontFace defaultBytes
]

{ #category : 'tests' }
VGCatalogueGlyphsTest >> testAnEntryTheScanRefusedOffersNoGlyphsTab [
	"A rejected file is kept with the reason it gave, and its bytes are not a font. Parsing them
	 would raise where a reader expects a tab, so the tab is not offered at all."

	| context |
	context := StInspectionContext new.
	self entryOfTheEmbeddedFace inspectorGlyphsContext: context.
	self assert: context isActive.
	context := StInspectionContext new.
	(TTFontCatalogue new addBytes: #[ 1 2 3 4 5 6 7 8 9 10 11 12 ])
		inspectorGlyphsContext: context.
	self deny: context isActive
]

{ #category : 'tests' }
VGCatalogueGlyphsTest >> testTheGlyphsViewOfAnEntryShowsTheGlyphsOfItsOwnFace [
	"A catalogued face knows its bytes and nothing else. This layer builds a VGFontFace from
	 them and hands it to the sheet, so a reader who has found a font on this machine can see
	 what it holds without naming a class."

	| entry builder presenter |
	entry := self entryOfTheEmbeddedFace.
	builder := SpPresenterBuilder newApplication: SpApplication new.
	presenter := (StInspectionContext new
		              inspectedObject: entry;
		              methodSelector: #inspectorGlyphs:;
		              yourself) basicNewInspectionPresenter: builder.
	self assert: presenter items first class equals: VGGlyphSheetRow.
	self
		assert: presenter items first face familyName
		equals: entry familyName.
	self assert: presenter items size > 100
]
