"
One glyph in the flat contour data of a `TTFontDescription`: a position in that data, and the only knowledge of what the numbers from there on mean.

`TTGlyph >> addContourDataTo:` writes a record. It holds the advance width, the four bounds and the number of contours, then for every contour the number of its curves, its first point, and an end point and a control point for every curve. Every number is in font units, and a curve is relative to the end of the one before it.

A font keeps one `Float32Array` for all its glyphs, so a record is built when a glyph is read and is not kept.

## Key methods

- `advanceWidth`, `boundsLeft`, `boundsRight`, `boundsTop`, `boundsBottom`, `contourCount` read the header
- `contoursDo:curvesDo:` walks the outline
"
Class {
	#name : 'TTGlyphRecord',
	#superclass : 'Object',
	#instVars : [
		'contourData',
		'position'
	],
	#category : 'VectorGraphics-TrueType-Glyphs',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Glyphs'
}

{ #category : 'constants' }
TTGlyphRecord class >> headerSize [
	"The numbers a record holds before its first contour."

	^ 6
]

{ #category : 'instance creation' }
TTGlyphRecord class >> on: aFloat32Array at: aPosition [
	^ self new setContourData: aFloat32Array position: aPosition
]

{ #category : 'accessing' }
TTGlyphRecord >> advanceWidth [
	^ contourData at: position
]

{ #category : 'accessing' }
TTGlyphRecord >> boundsBottom [
	^ contourData at: position + 4
]

{ #category : 'accessing' }
TTGlyphRecord >> boundsLeft [
	^ contourData at: position + 1
]

{ #category : 'accessing' }
TTGlyphRecord >> boundsRight [
	^ contourData at: position + 2
]

{ #category : 'accessing' }
TTGlyphRecord >> boundsTop [
	^ contourData at: position + 3
]

{ #category : 'accessing' }
TTGlyphRecord >> contourCount [
	^ (contourData at: position + 5) asInteger
]

{ #category : 'enumerating' }
TTGlyphRecord >> contoursDo: startBlock curvesDo: curveBlock [
	"Walk my outline in font units. startBlock takes the first point of each contour, as x and y.
	 curveBlock then takes every curve of that contour: its end point and its control point, both
	 relative to the end of the curve before. The coordinates are handed over as numbers rather than
	 as points, because drawing a line of text walks this once per glyph and builds its own points."

	| index curveCount |
	index := position + self class headerSize.
	self contourCount timesRepeat: [
		curveCount := (contourData at: index) asInteger.
		startBlock
			value: (contourData at: index + 1)
			value: (contourData at: index + 2).
		index := index + 3.
		curveCount timesRepeat: [
			curveBlock
				value: (contourData at: index)
				value: (contourData at: index + 1)
				value: (contourData at: index + 2)
				value: (contourData at: index + 3).
			index := index + 4 ] ]
]

{ #category : 'initialization' }
TTGlyphRecord >> setContourData: aFloat32Array position: aPosition [
	contourData := aFloat32Array.
	position := aPosition
]
