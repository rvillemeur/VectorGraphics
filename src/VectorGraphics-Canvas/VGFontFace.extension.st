Extension { #name : 'VGFontFace' }

{ #category : '*VectorGraphics-Canvas' }
VGFontFace >> inspectorGlyphs: aBuilder [
	<inspectorPresentationOrder: 12 title: 'Glyphs'>
	"Every glyph of this file drawn, one to a row, with the code points that reach it. The table
	 is built by VGGlyphSheet, and this method is an extension VectorGraphics-Canvas owns: drawing
	 a glyph names a surface, and this face's own package is a leaf that may name nothing of this
	 project but the TrueType reader."

	^ (VGGlyphSheet onFace: self) inspectorGlyphs: aBuilder
]

{ #category : '*VectorGraphics-Canvas' }
VGFontFace >> inspectorGlyphsContext: aContext [
	"The same gate the sheet's own tab has, asked of a sheet over this face rather than restated,
	 so the two cannot drift."

	(VGGlyphSheet onFace: self) inspectorGlyphsContext: aContext
]
