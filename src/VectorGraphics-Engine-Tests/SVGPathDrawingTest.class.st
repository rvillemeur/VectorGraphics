"
I hold the drawing of an SVG path to what the SVG specification says each command means.

`PathCommandParseTest` holds the parsing and `PathCommandRunOnTest` the message a command sends. Neither draws. Here a path string goes through `SVGPathParser`, `VectorCanvas` and an engine, and the pixels are compared with those of a second path that says the same thing in commands with nothing implicit: an absolute line for H and V, an explicit control point for S and T, absolute coordinates for a lowercase letter.

What a command leaves for the next one is half of the subject. The point it ends at, and the control point a smooth curve reflects, are state of the engine, and an error there shows only on the command after.

A few tests read a pixel instead, so that not every fact here is relative to another drawing.
"
Class {
	#name : 'SVGPathDrawingTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Engine-Tests-Tests',
	#package : 'VectorGraphics-Engine-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
SVGPathDrawingTest >> assertForm: aForm isDrawnLike: anotherForm [

	self deny: aForm bits equals: self newWhiteForm bits.
	self
		assert: aForm bits = anotherForm bits
		description: 'the two paths do not draw the same pixels'
]

{ #category : 'asserting' }
SVGPathDrawingTest >> assertPath: aPathString drawsLike: anotherPathString [

	self
		assertForm: (self formStroking: aPathString)
		isDrawnLike: (self formStroking: anotherPathString)
]

{ #category : 'private' }
SVGPathDrawingTest >> formStroking: aPathString [

	| canvas |
	canvas := VectorCanvas onForm: self newWhiteForm.
	canvas
		strokeWidth: 4
		color: Color black
		do: [ canvas runPathCommands: (SVGPathParser parse: aPathString) ].
	^ canvas form
]

{ #category : 'private' }
SVGPathDrawingTest >> newWhiteForm [

	| form |
	form := Form extent: 100 @ 100 depth: 32.
	form fillColor: Color white.
	^ form
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAClosedSubPathMakesTheNextRelativeCommandStartFromItsFirstPoint [

	self
		assertPath: 'M 10 10 L 50 10 L 50 40 Z l 0 50'
		drawsLike: 'M 10 10 L 50 10 L 50 40 L 10 10 L 10 60'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAHorizontalLineKeepsTheHeightOfTheCurrentPoint [

	| form |
	form := self formStroking: 'M 10 30 H 80'.
	self assert: (form colorAt: 45 @ 30) equals: Color black.
	self assert: (form colorAt: 45 @ 34) equals: Color white.
	self assert: (form colorAt: 85 @ 30) equals: Color white
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAQuadraticCurvePassesThroughItsMiddleAndNotThroughItsControlPoint [
	"At its middle the curve is at a quarter of each end plus half the control point."

	| form |
	form := self formStroking: 'M 10 80 Q 50 0 90 80'.
	self assert: (form colorAt: 50 @ 40) equals: Color black.
	self assert: (form colorAt: 50 @ 5) equals: Color white
]

{ #category : 'tests' }
SVGPathDrawingTest >> testARelativeArcMeasuresItsEndFromTheStartOfItsSegment [

	self
		assertPath: 'M 10 10 a 20 20 0 0 1 20 20 20 20 0 0 1 20 20'
		drawsLike: 'M 10 10 A 20 20 0 0 1 30 30 A 20 20 0 0 1 50 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testARelativeCurveMeasuresEveryPointFromTheStartOfItsSegment [

	self
		assertPath: 'M 10 50 c 0 -20 20 -20 20 0'
		drawsLike: 'M 10 50 C 10 30 30 30 30 50'.
	self
		assertPath: 'M 10 50 q 20 -40 40 0 20 40 40 0'
		drawsLike: 'M 10 50 Q 30 10 50 50 Q 70 90 90 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testARelativeMoveStartsFromTheCurrentPointAndDrawsLinesAfterItsFirstPoint [

	self
		assertPath: 'M 10 10 L 20 10 m 10 10 30 0 0 30'
		drawsLike: 'M 10 10 L 20 10 M 30 20 L 60 20 L 60 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testARelativeSmoothCurveMeasuresEveryPointFromTheStartOfItsSegment [

	self
		assertPath: 'M 10 50 C 10 30 30 30 30 50 s 20 20 20 0'
		drawsLike: 'M 10 50 C 10 30 30 30 30 50 C 30 70 50 70 50 50'.
	self
		assertPath: 'M 10 50 Q 20 30 30 50 t 20 0'
		drawsLike: 'M 10 50 Q 20 30 30 50 Q 40 70 50 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testASmoothCubicAfterALineStartsAtTheCurrentPoint [

	self
		assertPath: 'M 10 10 L 20 50 S 60 90 80 50'
		drawsLike: 'M 10 10 L 20 50 C 20 50 60 90 80 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testASmoothCubicAfterAQuadraticReflectsNothing [
	"SVG reflects a control point only of a curve of the same degree."

	self
		assertPath: 'M 10 50 Q 20 10 30 50 S 60 90 80 50'
		drawsLike: 'M 10 50 Q 20 10 30 50 C 30 50 60 90 80 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testASmoothQuadraticAfterACubicReflectsNothing [
	"SVG reflects a control point only of a curve of the same degree. A quadratic whose control
	point is its start is a line, walked at another pace, so the pixels are read here."

	| form |
	form := self formStroking: 'M 10 50 C 10 10 30 10 30 50 T 80 50'.
	self assert: (form colorAt: 55 @ 50) equals: Color black.
	self assert: (form colorAt: 55 @ 70) equals: Color white
]

{ #category : 'tests' }
SVGPathDrawingTest >> testASmoothQuadraticAfterALineStartsAtTheCurrentPoint [

	self
		assertPath: 'M 10 10 L 20 50 T 80 50'
		drawsLike: 'M 10 10 L 20 50 Q 20 50 80 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAStrokeLeavesAnOpenSubPathOpen [

	| form |
	form := self formStroking: 'M 10 10 L 50 10 L 50 50 M 60 60 L 90 60'.
	self assert: (form colorAt: 50 @ 30) equals: Color black.
	self assert: (form colorAt: 30 @ 30) equals: Color white
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAVerticalLineKeepsTheAbscissaOfTheCurrentPoint [

	| form |
	form := self formStroking: 'M 30 10 V 80'.
	self assert: (form colorAt: 30 @ 45) equals: Color black.
	self assert: (form colorAt: 34 @ 45) equals: Color white.
	self assert: (form colorAt: 30 @ 85) equals: Color white
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAnArcBecomesTheCurrentPointOfTheNextRelativeCommand [

	self
		assertPath: 'M 10 10 A 20 20 0 0 1 50 50 l 30 0'
		drawsLike: 'M 10 10 A 20 20 0 0 1 50 50 L 80 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAnArcGivesASmoothCurveNothingToReflect [

	self
		assertPath: 'M 10 50 C 10 20 20 20 30 50 A 10 10 0 0 1 50 50 S 80 80 80 50'
		drawsLike: 'M 10 50 C 10 20 20 20 30 50 A 10 10 0 0 1 50 50 C 50 50 80 80 80 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAnArcGivesItsEndToAHorizontalAndToAVerticalLine [

	self
		assertPath: 'M 10 10 A 20 20 0 0 1 50 50 H 80'
		drawsLike: 'M 10 10 A 20 20 0 0 1 50 50 L 80 50'.
	self
		assertPath: 'M 10 10 A 20 20 0 0 1 50 50 V 80'
		drawsLike: 'M 10 10 A 20 20 0 0 1 50 50 L 50 80'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testAnArcWithAZeroRadiusIsALine [

	self
		assertPath: 'M 10 10 A 0 20 0 0 1 80 50'
		drawsLike: 'M 10 10 L 80 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testEveryValueOfAHorizontalCommandIsDrawn [

	self
		assertPath: 'M 50 20 H 80 10'
		drawsLike: 'M 50 20 L 80 20 L 10 20'.
	self
		assertPath: 'M 50 20 h 30 -70'
		drawsLike: 'M 50 20 L 80 20 L 10 20'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testEveryValueOfAQuadraticCommandIsDrawn [

	self
		assertPath: 'M 10 50 Q 30 10 50 50 70 90 90 50'
		drawsLike: 'M 10 50 Q 30 10 50 50 Q 70 90 90 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testEveryValueOfASmoothCubicCommandReflectsTheOneBefore [

	self
		assertPath: 'M 10 50 C 10 30 30 30 30 50 S 50 70 50 50 70 30 70 50'
		drawsLike: 'M 10 50 C 10 30 30 30 30 50 C 30 70 50 70 50 50 C 50 30 70 30 70 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testEveryValueOfASmoothQuadraticCommandReflectsTheOneBefore [

	self
		assertPath: 'M 10 50 Q 20 30 30 50 T 50 50 70 50'
		drawsLike: 'M 10 50 Q 20 30 30 50 Q 40 70 50 50 Q 60 30 70 50'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testEveryValueOfAVerticalCommandIsDrawn [

	self
		assertPath: 'M 20 50 V 80 10'
		drawsLike: 'M 20 50 L 20 80 L 20 10'.
	self
		assertPath: 'M 20 50 v 30 -70'
		drawsLike: 'M 20 50 L 20 80 L 20 10'
]

{ #category : 'tests' }
SVGPathDrawingTest >> testMovingTheControlPointMovesTheDrawing [
	"What makes the comparisons of this class worth running: two paths that differ only by a
	control point do not draw the same pixels."

	self
		deny: (self formStroking: 'M 10 50 Q 30 10 50 50') bits
		equals: (self formStroking: 'M 10 50 Q 30 90 50 50') bits
]
