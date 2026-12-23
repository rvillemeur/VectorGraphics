"
The tests of `TTGlyphRecord`, the reader of one glyph in the flat contour data of a font description.

A record is read back from what `TTGlyph` writes, so that the writer and the reader cannot disagree about the order of the numbers, and from a position other than the first, because a record that ignored its position would still pass on the first glyph of a font.
"
Class {
	#name : 'TTGlyphRecordTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-TrueType-Tests-Tests',
	#package : 'VectorGraphics-TrueType-Tests',
	#tag : 'Tests'
}

{ #category : 'fixtures' }
TTGlyphRecordTest >> contourDataOf: aCollectionOfGlyphs [
	^ Float32Array streamContents: [ :stream |
		  aCollectionOfGlyphs do: [ :each | each addContourDataTo: stream ] ]
]

{ #category : 'fixtures' }
TTGlyphRecordTest >> glyphOfOneTriangle [
	"Three points and no control point, so each side is a straight segment: a curve whose control
	 point is its end point."

	| points |
	points := Int16PointArray new: 3.
	points
		at: 1 put: 10 @ 20;
		at: 2 put: 110 @ 20;
		at: 3 put: 60 @ 220.
	^ TTGlyph new
		  advanceWidth: 700;
		  contours: { (TTContourConstruction on: points) };
		  boundsLeft: 10 boundsRight: 110 boundsTop: 20 boundsBottom: 220;
		  yourself
]

{ #category : 'fixtures' }
TTGlyphRecordTest >> glyphWithNoContour [
	^ TTGlyph new
		  advanceWidth: 250;
		  contours: #(  );
		  boundsLeft: 0 boundsRight: 0 boundsTop: 0 boundsBottom: 0;
		  yourself
]

{ #category : 'fixtures' }
TTGlyphRecordTest >> stepsOf: aRecord [
	"What the walk of aRecord answers, in the order it answers it."

	| steps |
	steps := OrderedCollection new.
	aRecord
		contoursDo: [ :startX :startY | steps add: { #start. startX. startY } ]
		curvesDo: [ :endX :endY :controlX :controlY |
			steps add: { #curve. endX. endY. controlX. controlY } ].
	^ steps asArray
]

{ #category : 'tests' }
TTGlyphRecordTest >> testAContourStartsAtAnAbsolutePointAndItsCurvesAreRelativeToThePreviousEnd [
	"The closing side is written too: a contour states its first point once and comes back to it."

	| record |
	record := TTGlyphRecord
		          on: (self contourDataOf: { self glyphOfOneTriangle })
		          at: 1.
	self assert: (self stepsOf: record) equals: {
			{ #start. 10. 20 }.
			{ #curve. 100. 0. 100. 0 }.
			{ #curve. -50. 200. -50. 200 }.
			{ #curve. -50. -200. -50. -200 } }
]

{ #category : 'tests' }
TTGlyphRecordTest >> testAGlyphOfTwoContoursIsWalkedToItsLastCurve [
	| glyph record steps |
	glyph := self glyphOfOneTriangle.
	glyph contours: { glyph contours first. glyph contours first }.
	record := TTGlyphRecord on: (self contourDataOf: { glyph }) at: 1.
	steps := self stepsOf: record.
	self assert: record contourCount equals: 2.
	self assert: steps size equals: 8.
	self assert: (steps first: 4) equals: (steps last: 4)
]

{ #category : 'tests' }
TTGlyphRecordTest >> testAGlyphWithNoContourHasAWidthAndNothingToWalk [
	"A space is such a glyph."

	| record |
	record := TTGlyphRecord
		          on: (self contourDataOf: { self glyphWithNoContour })
		          at: 1.
	self assert: record advanceWidth equals: 250.
	self assert: (self stepsOf: record) isEmpty
]

{ #category : 'tests' }
TTGlyphRecordTest >> testARecordIsReadFromItsOwnPosition [
	| data record |
	data := self contourDataOf: { self glyphWithNoContour. self glyphOfOneTriangle }.
	record := TTGlyphRecord
		          on: data
		          at: (self contourDataOf: { self glyphWithNoContour }) size + 1.
	self assert: record advanceWidth equals: 700.
	self assert: (self stepsOf: record) size equals: 4
]

{ #category : 'tests' }
TTGlyphRecordTest >> testTheHeaderIsReadInTheOrderAGlyphWritesIt [
	| record |
	record := TTGlyphRecord
		          on: (self contourDataOf: { self glyphOfOneTriangle })
		          at: 1.
	self assert: record advanceWidth equals: 700.
	self assert: record boundsLeft equals: 10.
	self assert: record boundsRight equals: 110.
	self assert: record boundsTop equals: 20.
	self assert: record boundsBottom equals: 220.
	self assert: record contourCount equals: 1
]
