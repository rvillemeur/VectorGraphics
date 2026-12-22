Extension { #name : 'TTFontCatalogueEntry' }

{ #category : '*VectorGraphics-Canvas' }
TTFontCatalogueEntry >> inspectorGlyphs: aBuilder [
	"Every glyph of this catalogued face drawn, one to a row. A catalogue entry holds bytes and
	 the few figures the scan read from them, so the face is parsed here, on the first look and
	 not before. Like the one on VGFontFace, this method is an extension VectorGraphics-Canvas
	 owns: drawing a glyph names a surface, which the TrueType package may not."

	<inspectorPresentationOrder: 30 title: 'Glyphs'>
	^ (VGGlyphSheet onFace: (VGFontFace newForBytes: self bytes)) inspectorGlyphs:
		  aBuilder
]

{ #category : '*VectorGraphics-Canvas' }
TTFontCatalogueEntry >> inspectorGlyphsContext: aContext [
	"A refused file is kept with the reason it gave, and its bytes are not a font, so no sheet
	 can be built over them."

	aContext active: self isRejected not
]
