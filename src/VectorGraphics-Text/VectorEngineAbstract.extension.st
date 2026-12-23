Extension { #name : 'VectorEngineAbstract' }

{ #category : '*VectorGraphics-Text' }
VectorEngineAbstract >> displayUtf8: aByteArray at: aPoint trueTypeFont: aTTFontDescription color: aColor scaleX: ssx scaleY: ssy [
	"ssx and ssy to honor font pointSize.

	Bridges VectorGraphics-Engine, which defines VectorEngineAbstract, and
	VectorGraphics-TrueType, which defines TTFontDescription: this loop walks the contour data
	a font description holds, and asks that class where a code point it does not map lives, so
	it is the one method of the engine that names the font reader. It belongs to neither package
	and lives in VectorGraphics-Text, which leaves the engine able to load with no font code at
	all."
	| destX destY sx sy contourDataIndexes trueTypeScale baseIndex |
	trueTypeScale := 1.0 / aTTFontDescription letterMTopSideBearing.
	sx := ssx * trueTypeScale.
	sy := ssy * trueTypeScale.
	contourDataIndexes := aTTFontDescription contourDataIndexesByUtf8.
	self fillColor: aColor do: [
		destY := aPoint y.
		destX := aPoint x.
		baseIndex := 0.
		aByteArray do: [ :byte |
			| position |
			"The map holds a slot only for a code point the font maps, so a byte can have no entry.
			 Skipping the continuation bytes of such a code point keeps one unmapped character from
			 drawing one unknown glyph per byte, and a byte with no entry reads the unknown glyph's
			 position rather than position zero, which is outside the data."
			(baseIndex = 0 and: [ TTFontDescription isUtf8ContinuationByte: byte ]) ifFalse: [
				position := contourDataIndexes at: baseIndex + byte + 1.
				position = 0 ifTrue: [ position := TTFontDescription unknownGlyphContourDataPosition ].
				position < 0
					ifTrue: [ baseIndex := position negated ]
					ifFalse: [
						| record |
						record := aTTFontDescription glyphRecordAt: position.
						record
							contoursDo: [ :startX :startY |
								self abs_MoveTo: (startX * sx + destX) @ (startY * sy + destY) ]
							curvesDo: [ :endX :endY :controlX :controlY |
								self
									rel_QuadraticBezierTo: (endX * sx) @ (endY * sy)
									control: (controlX * sx) @ (controlY * sy) ].
						destX := destX + (record advanceWidth * sx).
						baseIndex := 0 ] ] ] ]
]
