"
I hold the runnable examples of VGGlyphSheetRow: one glyph a reader can open, with its Picture and Detail tabs, from the font embedded in every Pharo image.

Each of my examples rebuilds its row on every call and asserts nothing.
"
Class {
	#name : 'VGGlyphSheetRowExamples',
	#superclass : 'Object',
	#category : 'VectorGraphics-Canvas-Examples-Examples',
	#package : 'VectorGraphics-Canvas-Examples',
	#tag : 'Examples'
}

{ #category : 'examples' }
VGGlyphSheetRowExamples class >> rowOfAGlyphNoCodePointReaches [
	<sampleInstance>
	"Glyph 0 of the embedded font, which no code point reaches: the sheet shows it because it is
	 in the file, and 644 of this font's 1942 glyphs are reachable only this way."

	^ VGGlyphSheet onDefaultFace rows first
]

{ #category : 'examples' }
VGGlyphSheetRowExamples class >> rowOfTheLetterA [
	<sampleInstance>
	"One glyph of the embedded font: the one the character A reaches. Its Picture tab draws it
	 over its em box, its baseline and its advance; its Detail tab states the numbers those lines
	 stand for."

	| sheet |
	sheet := VGGlyphSheet onDefaultFace.
	^ sheet rows at: (sheet face glyphIndexForCodePoint: $A codePoint) + 1
]
