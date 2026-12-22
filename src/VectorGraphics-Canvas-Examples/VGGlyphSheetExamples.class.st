"
I hold the runnable examples of `VGGlyphSheet`: a sheet of every glyph of the font this image embeds, and the same sheet in a bigger box.

Click one and open the Glyphs tab to see what a font file holds, including the glyphs no code point reaches. The cells are drawn as the table draws its rows, so the tab opens at once however many glyphs the font has.
"
Class {
	#name : 'VGGlyphSheetExamples',
	#superclass : 'Object',
	#category : 'VectorGraphics-Canvas-Examples-Examples',
	#package : 'VectorGraphics-Canvas-Examples',
	#tag : 'Examples'
}

{ #category : 'examples' }
VGGlyphSheetExamples class >> sheetOfTheEmbeddedFont [
	<sampleInstance>
	"Every glyph of the font this image embeds, drawn and labelled. Open the Glyphs tab: one row
	 per glyph index, the glyph in a 32 by 36 box, the code points that reach it and the advance
	 the font gives it. 644 of the 1942 glyphs are reached by no code point at all, and those rows
	 show a drawn glyph with both text columns empty.

	 VGGlyphSheetExamples sheetOfTheEmbeddedFont inspect"

	^ VGGlyphSheet onDefaultFace
]

{ #category : 'examples' }
VGGlyphSheetExamples class >> sheetWithABiggerBox [
	<sampleInstance>
	"The same glyphs in a box twice the size. The font is scaled to the box from the face's own
	 metrics, so the glyphs grow with it and nothing is clipped that was not clipped before. Open
	 the Fit tab to read the size the box gave and the metrics it came from.

	 VGGlyphSheetExamples sheetWithABiggerBox inspect"

	^ VGGlyphSheet onDefaultFace
		  boxExtent: 64 @ 72;
		  yourself
]
