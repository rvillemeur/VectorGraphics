"
I hold the engine that samples red, green and blue at three places of a pixel.

The red sample is a quarter of a pixel to the left of the centre and the blue one a quarter to the right. So a shape whose left edge crosses a pixel covers its blue more than its green and its green more than its red, and its right edge the other way round. That order is the fact worth testing: an engine that swapped two channels would still draw a plausible shape.

An edge is put at three places inside a pixel, because the count of the edges is written to one word or shared between two according to where the three samples fall.

Away from an edge, and along a horizontal one, the three channels agree and the drawing is the one the whole-pixel engine makes.
"
Class {
	#name : 'VectorEngineSubPixelTest',
	#superclass : 'TestCase',
	#instVars : [
		'form',
		'engine'
	],
	#category : 'VectorGraphics-Engine-Tests-Tests',
	#package : 'VectorGraphics-Engine-Tests',
	#tag : 'Tests'
}

{ #category : 'asserting' }
VectorEngineSubPixelTest >> assertBlueCoveredFirstAt: aPoint [
	"On white, a black shape leaves less light in the channel it covers more."

	| color |
	color := form colorAt: aPoint.
	self assert: color blue < color green.
	self assert: color green < color red
]

{ #category : 'asserting' }
VectorEngineSubPixelTest >> assertRedCoveredFirstAt: aPoint [

	| color |
	color := form colorAt: aPoint.
	self assert: color red < color green.
	self assert: color green < color blue
]

{ #category : 'private' }
VectorEngineSubPixelTest >> drawRectangle: aRectangle [

	engine
		abs_MoveTo: aRectangle topLeft;
		abs_LineTo: aRectangle topRight;
		abs_LineTo: aRectangle bottomRight;
		abs_LineTo: aRectangle bottomLeft;
		do_ClosePath
]

{ #category : 'private' }
VectorEngineSubPixelTest >> edgeOffsets [
	"Where an edge falls inside its pixel: near the left, in the middle, near the right."

	^ #( 0.1 0.5 0.9 )
]

{ #category : 'running' }
VectorEngineSubPixelTest >> setUp [

	super setUp.
	form := Form extent: 60 @ 60 depth: 32.
	form fillColor: Color white.
	engine := VectorEngineSubPixel onForm: form
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testADrawingLeavesTheTwoBuffersEmpty [
	"The next drawing starts from them, so what stays there is painted later in its colour. They
	are read with instVarNamed: because the engine gives no access to them."

	engine strokeWidth: 3 color: Color red fillColor: Color blue do: [
		self drawRectangle: (10.3 @ 10 corner: 50.6 @ 50) ].
	engine fillColor: Color blue do: [ self drawRectangle: (-5 @ -5 corner: 70 @ 70) ].
	engine strokeWidth: 3 color: Color red do: [
		self drawRectangle: (-5 @ 10 corner: 30 @ 70) ].
	#( alphaMask edgeCounts ) do: [ :name |
		self
			assert: ((engine instVarNamed: name) allSatisfy: [ :each | each = 0 ])
			description: name , ' is not empty' ]
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testAHorizontalEdgeHasNoFringe [

	| color |
	engine fillColor: Color black do: [
		self drawRectangle: (10 @ 20 corner: 50 @ 40) ].
	color := form colorAt: 30 @ 20.
	self deny: color equals: Color white.
	self deny: color equals: Color black.
	self assert: color red equals: color green.
	self assert: color green equals: color blue
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testALeftEdgeCoversBlueThenGreenThenRed [

	self edgeOffsets do: [ :offset |
		self setUp.
		engine fillColor: Color black do: [
			self drawRectangle: (10 + offset @ 10 corner: 40.5 @ 50) ].
		self assertBlueCoveredFirstAt: (10 + offset) rounded @ 30.
		self assert: (form colorAt: 13 @ 30) equals: Color black.
		self assert: (form colorAt: 8 @ 30) equals: Color white ]
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testARightEdgeCoversRedThenGreenThenBlue [

	self edgeOffsets do: [ :offset |
		self setUp.
		engine fillColor: Color black do: [
			self drawRectangle: (10.5 @ 10 corner: 40 + offset @ 50) ].
		self assertRedCoveredFirstAt: (40 + offset) rounded @ 30.
		self assert: (form colorAt: 38 @ 30) equals: Color black.
		self assert: (form colorAt: 43 @ 30) equals: Color white ]
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testAStrokeAndAFillMeetWithoutTheBackground [
	"Between a red stroke and a blue fill no green of the white background is left."

	engine strokeWidth: 6 color: Color red fillColor: Color blue do: [
		self drawRectangle: (10 @ 10 corner: 50 @ 50) ].
	self assert: (form colorAt: 10 @ 30) equals: Color red.
	self assert: (form colorAt: 30 @ 30) equals: Color blue.
	self assert: (form colorAt: 4 @ 30) equals: Color white.
	10 to: 30 do: [ :x | self assert: (form colorAt: x @ 30) green equals: 0 ]
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testATranslucentFillLetsTheBackgroundThrough [

	| color |
	engine fillColor: (Color black alpha: 0.5) do: [
		self drawRectangle: (10 @ 10 corner: 50 @ 50) ].
	color := form colorAt: 30 @ 30.
	self assert: color red closeTo: 0.5 precision: 0.01.
	self assert: color green closeTo: 0.5 precision: 0.01.
	self assert: color blue closeTo: 0.5 precision: 0.01
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testAnEdgeLeftOfTheClipRectangleStillFillsInsideIt [
	"The count of an edge left of the clip is kept on the first column inside it."

	engine clipRect: (20 @ 20 corner: 40 @ 40).
	engine fillColor: Color black do: [
		self drawRectangle: (5 @ 5 corner: 55 @ 55) ].
	{ 20 @ 20. 39 @ 39. 30 @ 30 } do: [ :each |
		self assert: (form colorAt: each) equals: Color black ].
	{ 19 @ 30. 40 @ 30. 30 @ 19. 30 @ 40 } do: [ :each |
		self assert: (form colorAt: each) equals: Color white ]
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testTheBuffersHaveOneWordForEachPixel [

	#( alphaMask edgeCounts ) do: [ :name |
		self assert: (engine instVarNamed: name) size equals: 60 * 60 ]
]

{ #category : 'tests' }
VectorEngineSubPixelTest >> testTheTwoSidesOfAVerticalStrokeHaveOppositeFringes [

	engine strokeWidth: 6 color: Color black do: [
		engine abs_MoveTo: 30 @ 10; abs_LineTo: 30 @ 50 ].
	self assertBlueCoveredFirstAt: 27 @ 30.
	self assertRedCoveredFirstAt: 33 @ 30.
	self assert: (form colorAt: 30 @ 30) equals: Color black
]
