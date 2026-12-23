"
I hold the shapes of `VectorCanvas` to the pixels they cover.

`VectorCanvasTest` holds the canvas itself: the form it takes, the two engines, the measuring. Here every test draws one shape on a white form and reads pixels at places the geometry decides: a corner a radius cuts away, the middle of a side, the first pixel outside.

A rounded shape with a radius of zero is a rectangle, and a shape that is a shorter way to write a path is compared with that path.
"
Class {
	#name : 'VectorCanvasShapesTest',
	#superclass : 'TestCase',
	#instVars : [
		'form',
		'canvas'
	],
	#category : 'VectorGraphics-Engine-Tests-Tests',
	#package : 'VectorGraphics-Engine-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
VectorCanvasShapesTest >> assert: aBlock drawsLike: anotherBlock [

	| bits |
	bits := self bitsOf: aBlock.
	self deny: bits equals: self newWhiteForm bits.
	self
		assert: bits = (self bitsOf: anotherBlock)
		description: 'the two drawings do not cover the same pixels'
]

{ #category : 'asserting' }
VectorCanvasShapesTest >> assertBlackAt: points [

	points do: [ :each |
		self
			assert: (form colorAt: each) = Color black
			description: each printString , ' is not covered' ]
]

{ #category : 'asserting' }
VectorCanvasShapesTest >> assertWhiteAt: points [

	points do: [ :each |
		self
			assert: (form colorAt: each) = Color white
			description: each printString , ' is covered' ]
]

{ #category : 'private' }
VectorCanvasShapesTest >> bitsOf: aBlock [
	"The pixels a drawing on a canvas of its own leaves."

	| other |
	other := VectorCanvas onForm: self newWhiteForm.
	aBlock value: other.
	^ other form bits
]

{ #category : 'private' }
VectorCanvasShapesTest >> newWhiteForm [

	| newForm |
	newForm := Form extent: 60 @ 60 depth: 32.
	newForm fillColor: Color white.
	^ newForm
]

{ #category : 'running' }
VectorCanvasShapesTest >> setUp [

	super setUp.
	form := self newWhiteForm.
	canvas := VectorCanvas onForm: form
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testACircleIsAnEllipseWithEqualRadii [

	self
		assert: [ :c |
			c fillColor: Color black do: [ c engine abs_CircleCenter: 30 @ 30 radius: 18 ] ]
		drawsLike: [ :c |
			c fillColor: Color black do: [ c ellipseCenterX: 30 y: 30 rx: 18 ry: 18 ] ]
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testACubicBezierStartsAtItsFirstPointAndEndsAtItsFourth [

	self
		assert: [ :c |
			c strokeWidth: 3 color: Color black do: [
				c cubicBezier: { 10 @ 40. 10 @ 10. 50 @ 10. 50 @ 40 } ] ]
		drawsLike: [ :c |
			c strokeWidth: 3 color: Color black do: [
				c moveToX: 10 y: 40.
				c curveToX: 50 y: 40 control1X: 10 y: 10 control2X: 50 y: 10 ] ].
	canvas strokeWidth: 3 color: Color black do: [
		canvas cubicBezier: { 10 @ 40. 10 @ 10. 50 @ 10. 50 @ 40 } ].
	self assertBlackAt: { 10 @ 40. 50 @ 40 }.
	self assertWhiteAt: { 10 @ 10. 50 @ 10 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAFilledRectangleHoldsItsOriginAndNotItsCorner [
	"The Smalltalk-80 convention: the right column and the bottom row belong to the neighbour."

	canvas fillRectangle: (10 @ 20 corner: 40 @ 50) color: Color black.
	self assertBlackAt: { 11 @ 21. 38 @ 48. 25 @ 35 }.
	self assertWhiteAt: { 8 @ 35. 41 @ 35. 25 @ 18. 25 @ 51 }.
	self
		assert: (form colorAt: 10 @ 35)
		equals: (form colorAt: 39 @ 35).
	self
		assert: (form colorAt: 9 @ 35)
		equals: (form colorAt: 40 @ 35)
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAFrameStaysInsideItsRectangle [

	canvas
		frameRectangle: (10 @ 10 corner: 50 @ 50)
		borderWidth: 6
		color: Color black.
	self assertBlackAt: { 12 @ 30. 47 @ 30. 30 @ 12. 30 @ 47 }.
	self assertWhiteAt: { 8 @ 30. 51 @ 30. 30 @ 30. 18 @ 30 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAFramedAndFilledRectangleHasBothColors [

	canvas
		frameAndFillRectangle: (10 @ 10 corner: 50 @ 50)
		fillColor: Color red
		borderWidth: 6
		borderColor: Color black.
	self assertBlackAt: { 10 @ 30. 49 @ 30. 30 @ 10. 30 @ 49 }.
	self assertWhiteAt: { 4 @ 30. 55 @ 30 }.
	self assert: (form colorAt: 30 @ 30) equals: Color red
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testALineCoversItsWidthAndNoMore [

	canvas line: 10 @ 30 to: 50 @ 30 width: 6 color: Color black.
	self assertBlackAt: { 30 @ 28. 30 @ 30. 30 @ 32 }.
	self assertWhiteAt: { 30 @ 25. 30 @ 35. 5 @ 30. 55 @ 30 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAPartOfAnEllipseIsJoinedToTheCurrentPointByALine [
	"An angle grows downwards, as the ordinate does."

	canvas strokeWidth: 4 color: Color black do: [
		canvas moveToX: 30 y: 30.
		canvas engine
			abs_EllipseCenter: 30 @ 30
			radiusX: 20
			radiusY: 20
			rotationAngle: 0.0
			start: 0.0
			sweep: Float halfPi ].
	self assertBlackAt: { 40 @ 30. 50 @ 30. 44 @ 44. 30 @ 50 }.
	self assertWhiteAt: { 20 @ 30. 16 @ 16. 30 @ 10. 30 @ 40 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAPolyLineIsAMoveThenLines [

	self
		assert: [ :c |
			c strokeWidth: 3 color: Color black do: [ c polyLine: { 10 @ 10. 50 @ 10. 30 @ 50 } ] ]
		drawsLike: [ :c |
			c strokeWidth: 3 color: Color black do: [
				c moveToX: 10 y: 10; lineToX: 50 y: 10; lineToX: 30 y: 50 ] ]
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAPolyLineOfOnePointDrawsNothing [

	canvas strokeWidth: 3 color: Color black do: [ canvas polyLine: { 30 @ 30 } ].
	self assert: form bits equals: self newWhiteForm bits
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAQuadraticBezierStartsAtItsFirstPointAndEndsAtItsThird [
	"At its middle the curve is at a quarter of each end plus half the control point."

	canvas strokeWidth: 3 color: Color black do: [
		canvas quadraticBezier: { 10 @ 50. 30 @ 10. 50 @ 50 } ].
	self assertBlackAt: { 10 @ 50. 30 @ 30. 50 @ 50 }.
	self assertWhiteAt: { 30 @ 10. 30 @ 50 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testARectangleRoundedAtTheBottomKeepsItsTopCorners [

	canvas fillColor: Color black do: [
		canvas roundBottomRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: 15 ry: 15 ].
	self assertWhiteAt: { 12 @ 48. 48 @ 48 }.
	self assertBlackAt: { 12 @ 12. 48 @ 12. 30 @ 48. 30 @ 30 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testARectangleRoundedAtTheTopKeepsItsBottomCorners [

	canvas fillColor: Color black do: [
		canvas roundTopRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: 15 ry: 15 ].
	self assertWhiteAt: { 12 @ 12. 48 @ 12 }.
	self assertBlackAt: { 12 @ 48. 48 @ 48. 30 @ 12. 30 @ 30 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testARoundedCornerBulgesBeyondTheLineThatWouldCutIt [
	"A corner joined by a straight line covers none of these points."

	canvas fillColor: Color black do: [
		canvas roundTopRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: 15 ry: 15 ].
	self assertBlackAt: { 16 @ 16. 44 @ 16 }.
	canvas := VectorCanvas onForm: (form := self newWhiteForm).
	canvas fillColor: Color black do: [
		canvas roundBottomRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: 15 ry: 15 ].
	self assertBlackAt: { 16 @ 44. 44 @ 44 }.
	canvas := VectorCanvas onForm: (form := self newWhiteForm).
	canvas fillColor: Color black do: [
		canvas roundRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: 15 ry: 15 ].
	self assertBlackAt: { 16 @ 16. 44 @ 16. 16 @ 44. 44 @ 44 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testARoundedRectangleLosesItsFourCorners [

	canvas
		roundRect: (10 @ 10 corner: 50 @ 50)
		color: Color black
		radius: 15.
	self assertWhiteAt: { 11 @ 11. 48 @ 11. 11 @ 48. 48 @ 48 }.
	self assertBlackAt: { 11 @ 30. 48 @ 30. 30 @ 11. 30 @ 48. 30 @ 30 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testARoundedRectangleWithAZeroRadiusIsARectangle [
	"One radius is enough: a corner with no width or no height is square."

	{ 0 @ 8. 8 @ 0. 0 @ 0 } do: [ :radius |
		{
			[ :c | c roundRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: radius x ry: radius y ].
			[ :c | c roundTopRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: radius x ry: radius y ].
			[ :c | c roundBottomRectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 rx: radius x ry: radius y ] }
			do: [ :shape |
				self
					assert: [ :c | c fillColor: Color black do: [ shape value: c ] ]
					drawsLike: [ :c |
						c fillColor: Color black do: [
							c rectangleMinX: 10 maxX: 50 minY: 10 maxY: 50 ] ] ] ]
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAShapeOutsideTheClipRectangleDrawsNothing [

	canvas setClipRect: (20 @ 20 corner: 40 @ 40).
	canvas fillRectangle: (45 @ 45 corner: 55 @ 55) color: Color black.
	self assert: form bits equals: self newWhiteForm bits
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAnEllipseTouchesItsBoxAndNotTheCornersOfItsBox [

	canvas fillColor: Color black do: [
		canvas ellipseCenterX: 30 y: 30 rx: 25 ry: 12 ].
	self assertBlackAt: { 30 @ 30. 7 @ 30. 53 @ 30. 30 @ 20. 30 @ 40 }.
	self assertWhiteAt: { 3 @ 30. 57 @ 30. 30 @ 15. 30 @ 45. 8 @ 21. 52 @ 39 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAnEllipseTurnedByAQuarterSwapsItsRadii [

	canvas fillColor: Color black do: [
		canvas engine
			abs_EllipseCenter: 30 @ 30
			radiusX: 25
			radiusY: 8
			rotationAngle: Float halfPi ].
	self assertBlackAt: { 30 @ 30. 30 @ 8. 30 @ 52. 24 @ 30. 36 @ 30 }.
	self assertWhiteAt: { 10 @ 30. 50 @ 30. 18 @ 30 }
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testAnEllipseWithABorderHasBothColors [

	canvas
		ellipseCenterX: 30
		y: 30
		rx: 20
		ry: 15
		borderWidth: 6
		borderColor: Color black
		fillColor: Color red.
	self assertBlackAt: { 10 @ 30. 50 @ 30. 30 @ 15. 30 @ 45 }.
	self assertWhiteAt: { 5 @ 30. 55 @ 30. 30 @ 10. 30 @ 50 }.
	self assert: (form colorAt: 30 @ 30) equals: Color red
]

{ #category : 'tests' }
VectorCanvasShapesTest >> testNothingIsDrawnOutsideTheClipRectangle [

	canvas setClipRect: (20 @ 20 corner: 40 @ 40).
	canvas fillRectangle: (5 @ 5 corner: 55 @ 55) color: Color black.
	self assertBlackAt: { 20 @ 20. 39 @ 20. 20 @ 39. 39 @ 39. 30 @ 30 }.
	self assertWhiteAt: { 19 @ 30. 40 @ 30. 30 @ 19. 30 @ 40. 10 @ 10 }
]
