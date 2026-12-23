Extension { #name : 'TTFontDescription' }

{ #category : '*VectorGraphics-Text' }
TTFontDescription >> centreOffsetOf: aGlyphRecord utf8Bytes: aByteArray scale: aNumber [
	"How far from its origin a glyph has to move to be centred, in pixels. A mark that belongs to two
	 characters already sits between them, so it does not move."

	(self class isDoubleWidthMark: aByteArray) ifTrue: [ ^ 0 ].
	^ aGlyphRecord advanceWidth
	  - (aGlyphRecord boundsRight + aGlyphRecord boundsLeft
	     * (self class centringFactorForUtf8Bytes: aByteArray)) * aNumber
]

{ #category : '*VectorGraphics-Text' }
TTFontDescription class >> centringFactorForUtf8Bytes: aByteArray [
	"The share of the sum of its left and right bounds that puts a glyph over the middle of the
	 character it stands with. A grave leans one way and an acute the other, so the middle of the
	 outline is not where the eye puts either of them."

	aByteArray = self combiningGraveUtf8Bytes ifTrue: [ ^ 0.43 ].
	aByteArray = self combiningAcuteUtf8Bytes ifTrue: [ ^ 0.65 ].
	^ 0.51
]

{ #category : '*VectorGraphics-Text' }
TTFontDescription class >> combiningAcuteUtf8Bytes [
	"U+0301."

	^ #[ 204 129 ]
]

{ #category : '*VectorGraphics-Text' }
TTFontDescription class >> combiningGraveUtf8Bytes [
	"U+0300."

	^ #[ 204 128 ]
]

{ #category : '*VectorGraphics-Text' }
TTFontDescription >> formGlyphForUtf8Byte1: byte1 byte2: byte2OrNil byte3: byte3OrNil byte4: byte4OrNil pixelSize: pixelSize [
	"Needed only for BitBltCanvasEngine.

	Bridges VectorGraphics-TrueType, which defines TTFontDescription and FormGlyph, and
	VectorGraphics-Engine, which defines VectorCanvas: this is the only method of the font
	reader that rasterises a glyph through the canvas, so it belongs to neither package and
	lives in VectorGraphics-Text instead."

	| utf8Bytes record layout leftPixelOffset topPixelOffset toPixelsScale horizontalStrokesAtPixelCenter form canvas |
	utf8Bytes := ({ byte1. byte2OrNil. byte3OrNil. byte4OrNil } copyWithout: nil) asByteArray.
	record := self glyphRecordAt: (self
			           contourDataPositionForByte1: byte1
			           byte2: byte2OrNil
			           byte3: byte3OrNil
			           byte4: byte4OrNil).

	horizontalStrokesAtPixelCenter := 0.5.
	layout := self
		          computeGlyphLayoutForLeft: record boundsLeft
		          right: record boundsRight
		          top: record boundsTop
		          bottom: record boundsBottom
		          pixelSize: pixelSize.
	leftPixelOffset := layout first.
	topPixelOffset := layout second.
	toPixelsScale := layout fifth.

	form := Form extent: layout third @ layout fourth depth: 32.
	form fillColor: Color white.
	canvas := VectorCanvas onForm: form.
	canvas doSubPixelAntiAliasing.
	canvas engine
		displayUtf8: utf8Bytes
		at: leftPixelOffset negated
			@ (topPixelOffset - horizontalStrokesAtPixelCenter)
		trueTypeFont: self
		color: Color black
		scaleX: 1.0 * pixelSize
		scaleY: -1.0 * pixelSize.

	^ (FormGlyph
		   form: form
		   leftOffset: leftPixelOffset
		   topOffset: topPixelOffset
		   advanceWidth: record advanceWidth * toPixelsScale) deltaXToCenter:
		  (self centreOffsetOf: record utf8Bytes: utf8Bytes scale: toPixelsScale)
]

{ #category : '*VectorGraphics-Text' }
TTFontDescription class >> isDoubleWidthMark: aByteArray [
	"Whether these bytes are a mark that combines above two characters, U+035C to U+0363, as in o͢o."

	^ aByteArray size = 2 and: [
		  aByteArray first = 205 and: [ aByteArray second between: 156 and: 163 ] ]
]
