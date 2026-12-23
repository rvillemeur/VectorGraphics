"
I hold what `VectorEngineAbstract` does with a stroke and a fill before any pixel is walked.

`strokeWidth:color:fillColor:do:` chooses between four drawings: the stroke alone, the fill alone, both in one pass, and the fill then the stroke when the stroke is thinner than the anti-aliasing width and of another colour. A colour that is nil or transparent, and a width of zero, each remove one of the two. The degenerate choices are compared with the message that asks for the remaining part directly.
"
Class {
	#name : 'VectorEngineStrokeAndFillTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Engine-Tests-Tests',
	#package : 'VectorGraphics-Engine-Tests',
	#tag : 'Tests'
}

{ #category : 'private' }
VectorEngineStrokeAndFillTest >> drawTriangleOn: anEngine [

	anEngine
		abs_MoveTo: 10 @ 10;
		abs_LineTo: 50 @ 10;
		abs_LineTo: 30 @ 45;
		do_ClosePath
]

{ #category : 'private' }
VectorEngineStrokeAndFillTest >> formDrawing: aBlock [

	| form |
	form := self newWhiteForm.
	aBlock value: (VectorEngineWholePixel onForm: form).
	^ form
]

{ #category : 'private' }
VectorEngineStrokeAndFillTest >> formStroking: aWidth color: aColor filling: aFillColor [

	^ self formDrawing: [ :engine |
		  engine
			  strokeWidth: aWidth
			  color: aColor
			  fillColor: aFillColor
			  do: [ self drawTriangleOn: engine ] ]
]

{ #category : 'private' }
VectorEngineStrokeAndFillTest >> newWhiteForm [

	| form |
	form := Form extent: 60 @ 60 depth: 32.
	form fillColor: Color white.
	^ form
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAFillClosesItsLastSubPathAndAStrokeDoesNot [

	| openPath stroke fill |
	openPath := [ :engine |
	            engine
		            abs_MoveTo: 10 @ 10;
		            abs_LineTo: 50 @ 10;
		            abs_LineTo: 50 @ 50 ].
	stroke := self formDrawing: [ :engine |
		          engine strokeWidth: 4 color: Color black do: [ openPath value: engine ] ].
	fill := self formDrawing: [ :engine |
		        engine fillColor: Color black do: [ openPath value: engine ] ].
	self assert: (stroke colorAt: 30 @ 30) equals: Color white.
	self assert: (fill colorAt: 45 @ 25) equals: Color black.
	self assert: (fill colorAt: 15 @ 40) equals: Color white.
	self assert: (fill colorAt: 57 @ 25) equals: Color white
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAFillThatShowsNothingLeavesTheStrokeAlone [

	| stroke |
	stroke := self formDrawing: [ :engine |
		          engine
			          strokeWidth: 4
			          color: Color red
			          do: [ self drawTriangleOn: engine ] ].
	self deny: stroke bits equals: self newWhiteForm bits.
	self assert: (self formStroking: 4 color: Color red filling: nil) bits equals: stroke bits.
	self
		assert: (self formStroking: 4 color: Color red filling: self transparentRed) bits
		equals: stroke bits
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAStrokeAndAFillKeepTheirOwnColors [

	| form |
	form := self formStroking: 4 color: Color red filling: Color blue.
	self assert: (form colorAt: 30 @ 10) equals: Color red.
	self assert: (form colorAt: 30 @ 25) equals: Color blue.
	self assert: (form colorAt: 30 @ 55) equals: Color white
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAStrokeThatShowsNothingLeavesTheFillAlone [

	| fill |
	fill := self formDrawing: [ :engine |
		        engine fillColor: Color blue do: [ self drawTriangleOn: engine ] ].
	self deny: fill bits equals: self newWhiteForm bits.
	self assert: (self formStroking: 4 color: nil filling: Color blue) bits equals: fill bits.
	self
		assert: (self formStroking: 4 color: self transparentRed filling: Color blue) bits
		equals: fill bits.
	self assert: (self formStroking: 0 color: Color red filling: Color blue) bits equals: fill bits
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAStrokeThinnerThanTheAntiAliasingWidthIsLighterAndNotNarrower [

	| thin full |
	full := self formDrawing: [ :engine |
		        engine
			        strokeWidth: engine antiAliasingWidth
			        color: Color black
			        do: [ self drawTriangleOn: engine ] ].
	thin := self formDrawing: [ :engine |
		        engine
			        strokeWidth: engine antiAliasingWidth / 2
			        color: Color black
			        do: [ self drawTriangleOn: engine ] ].
	self
		assert: (thin colorAt: 30 @ 10) luminance
		closeTo: 1 + (full colorAt: 30 @ 10) luminance / 2
		precision: 0.01.
	self assert: (thin colorAt: 30 @ 9) luminance < 1
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAThinStrokeOfAnotherColorIsDrawnOverTheFill [

	| form |
	form := self formStroking: 0.5 color: Color red filling: Color blue.
	self
		assert: form bits
		equals: (self formDrawing: [ :engine |
				 engine fillColor: Color blue do: [ self drawTriangleOn: engine ].
				 engine strokeWidth: 0.5 color: Color red do: [ self drawTriangleOn: engine ] ]) bits.
	self assert: (form colorAt: 30 @ 25) equals: Color blue
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAThinStrokeOfTheColorOfTheFillWidensIt [

	| fill both |
	fill := self formStroking: 0 color: Color blue filling: Color blue.
	both := self formStroking: 1 color: Color blue filling: Color blue.
	self assert: (both colorAt: 30 @ 25) equals: Color blue.
	self assert: (both colorAt: 30 @ 9) red < (fill colorAt: 30 @ 9) red
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testAThinStrokeOverAFillFollowsTheClosingLineToo [
	"The two are drawn in two passes, and the stroke has to go round the shape the fill closed."

	| draw openPath closedPath |
	openPath := [ :engine |
	            engine
		            abs_MoveTo: 10 @ 10;
		            abs_LineTo: 50 @ 10;
		            abs_LineTo: 50 @ 50 ].
	closedPath := [ :engine |
	              openPath value: engine.
	              engine do_ClosePath ].
	draw := [ :path |
	        self formDrawing: [ :engine |
		        engine
			        strokeWidth: 0.5
			        color: Color red
			        fillColor: Color blue
			        do: [ path value: engine ] ] ].
	self
		assert: (draw value: openPath) bits
		equals: (draw value: closedPath) bits
]

{ #category : 'tests' }
VectorEngineStrokeAndFillTest >> testNeitherStrokeNorFillDrawsNothing [

	{ nil. self transparentRed } do: [ :none |
		self
			assert: (self formStroking: 4 color: none filling: none) bits
			equals: self newWhiteForm bits ].
	self
		assert: (self formDrawing: [ :engine |
				 engine strokeWidth: 0 color: Color red do: [ self drawTriangleOn: engine ] ]) bits
		equals: self newWhiteForm bits
]

{ #category : 'private' }
VectorEngineStrokeAndFillTest >> transparentRed [

	^ Color red alpha: 0.0
]
