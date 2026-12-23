"
I hold every `PathCommand >> runOn:` to the message it sends the canvas.

A command carries no drawing code: it answers the canvas with one message naming the geometry it holds, and the engine behind the canvas does the work. So the fact to state per command is the selector, the relative flag as first argument, and the points after it — which is what each test here asserts against `RecordingCanvas`, a stub that remembers the last selector and arguments it was sent.

The move-to and quadratic tests build their command with its real constructor, which makes them the only place the constructors of those two classes are held to the points they store. The older tests set `coordinatesAreRelative` and the points with `instVarNamed:put:` instead, which pins the instance variable names as well as the behaviour; prefer the constructor when adding a test here.

I live in `VectorGraphics-Engine-Tests` rather than beside the commands because `RecordingCanvas` stands in for `VectorCanvas`, which is of the engine layer.
"
Class {
	#name : 'PathCommandRunOnTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Engine-Tests-Tests',
	#package : 'VectorGraphics-Engine-Tests',
	#tag : 'Tests'
}

{ #category : 'helpers' }
PathCommandRunOnTest >> canvas [

	^ RecordingCanvas new
]

{ #category : 'helpers' }
PathCommandRunOnTest >> makeAbsolute: aCommandClass points: anArray [

	| cmd |
	cmd := aCommandClass new.
	cmd instVarNamed: 'coordinatesAreRelative' put: false.
	^ cmd
]

{ #category : 'tests' }
PathCommandRunOnTest >> testARelativeConstructorBuildsARelativeCommand [

	| canvas |
	canvas := self canvas.
	(PathMoveToCommand toRelative: 5 @ 7) runOn: canvas.
	self assert: canvas lastSelector equals: #multiMoveTo:points:.
	self assert: canvas lastArguments first.
	self assert: canvas lastArguments second asArray equals: { 5 @ 7 }.
	(PathCurveToCommand toRelative: 5 @ 6 control1: 1 @ 2 control2: 3 @ 4) runOn: canvas.
	self
		assert: canvas lastSelector
		equals: #multiCurveTo:toPoints:control1Points:control2Points:.
	self assert: canvas lastArguments first.
	self
		assert: (canvas lastArguments allButFirst collect: [ :each | each asArray ]) asArray
		equals: { { 5 @ 6 }. { 1 @ 2 }. { 3 @ 4 } }
]

{ #category : 'tests' }
PathCommandRunOnTest >> testArcRunOn [

	| cmd canvas rs xr pts arcs inc |
	rs := OrderedCollection with: 10 @ 5.
	xr := OrderedCollection with: 0.
	pts := OrderedCollection with: 100 @ 200.
	arcs := OrderedCollection with: false.
	inc := OrderedCollection with: true.
	cmd := PathArcCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: false.
	cmd instVarNamed: 'rs' put: rs.
	cmd instVarNamed: 'xAxisRotations' put: xr.
	cmd instVarNamed: 'toPoints' put: pts.
	cmd instVarNamed: 'doLargerArcs' put: arcs.
	cmd instVarNamed: 'useIncreasingAngless' put: inc.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiArc:rs:xAxisRotations:toPoints:doLargerArcs:useIncreasingAngless:.
	self assert: (canvas lastArguments at: 1) equals: false.
	self assert: (canvas lastArguments at: 2) equals: rs.
	self assert: (canvas lastArguments at: 4) equals: pts
]

{ #category : 'tests' }
PathCommandRunOnTest >> testClosePathRunOn [

	| cmd canvas |
	cmd := PathCloseCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: false.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #closePath.
	self assert: canvas lastArguments isEmpty
]

{ #category : 'tests' }
PathCommandRunOnTest >> testCubicCurveToRunOn [

	| cmd canvas to c1 c2 |
	to := OrderedCollection with: 50 @ 60.
	c1 := OrderedCollection with: 10 @ 20.
	c2 := OrderedCollection with: 30 @ 40.
	cmd := PathCurveToCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: true.
	cmd instVarNamed: 'toPoints' put: to.
	cmd instVarNamed: 'control1Points' put: c1.
	cmd instVarNamed: 'control2Points' put: c2.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiCurveTo:toPoints:control1Points:control2Points:.
	self assert: (canvas lastArguments at: 1) equals: true.
	self assert: (canvas lastArguments at: 2) equals: to.
	self assert: (canvas lastArguments at: 3) equals: c1.
	self assert: (canvas lastArguments at: 4) equals: c2
]

{ #category : 'tests' }
PathCommandRunOnTest >> testHorizontalLineRunOn [

	| cmd canvas xs |
	xs := #( 10 20 30 ).
	cmd := PathLineToHCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: false.
	cmd instVarNamed: 'xs' put: xs.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiLineTo:xs:.
	self assert: (canvas lastArguments at: 1) equals: false.
	self assert: (canvas lastArguments at: 2) equals: xs
]

{ #category : 'tests' }
PathCommandRunOnTest >> testLineToRelativeRunOn [

	| cmd canvas |
	cmd := PathLineToCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: true.
	cmd instVarNamed: 'points' put: (Array with: 5 @ 5).
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: (canvas lastArguments at: 1) equals: true
]

{ #category : 'tests' }
PathCommandRunOnTest >> testLineToRunOn [

	| cmd canvas pts |
	pts := Array with: 10 @ 20 with: 30 @ 40.
	cmd := PathLineToCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: false.
	cmd instVarNamed: 'points' put: pts.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiLineTo:points:.
	self assert: (canvas lastArguments at: 1) equals: false.
	self assert: (canvas lastArguments at: 2) equals: pts
]

{ #category : 'tests' }
PathCommandRunOnTest >> testMoveToRelativeRunOn [

	| cmd canvas |
	cmd := PathMoveToCommand new toRelativePoint: 5 @ 7.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiMoveTo:points:.
	self assert: (canvas lastArguments at: 1) equals: true.
	self assert: (canvas lastArguments at: 2) asArray equals: { 5 @ 7 }
]

{ #category : 'tests' }
PathCommandRunOnTest >> testMoveToRunOn [

	| cmd canvas |
	cmd := PathMoveToCommand new toPoint: 30 @ 40.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiMoveTo:points:.
	self assert: (canvas lastArguments at: 1) equals: false.
	self assert: (canvas lastArguments at: 2) asArray equals: { 30 @ 40 }
]

{ #category : 'tests' }
PathCommandRunOnTest >> testQuadraticCurveSmoothRunOn [

	| cmd canvas pts |
	pts := OrderedCollection with: 40 @ 50.
	cmd := PathQuadraticCurveToSmoothCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: false.
	cmd instVarNamed: 'toPoints' put: pts.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiQuadraticCurveToSmooth:toPoints:.
	self assert: (canvas lastArguments at: 1) equals: false.
	self assert: (canvas lastArguments at: 2) equals: pts
]

{ #category : 'tests' }
PathCommandRunOnTest >> testQuadraticCurveToRelativeRunOn [

	| cmd canvas |
	cmd := PathQuadraticCurveToCommand new
		       toRelativePoints: { 3 @ 4 }
		       controlPoints: { 1 @ 2 }.
	canvas := self canvas.
	cmd runOn: canvas.
	self
		assert: canvas lastSelector
		equals: #multiQuadraticCurveTo:toPoints:controlPoints:.
	self assert: (canvas lastArguments at: 1) equals: true.
	self assert: (canvas lastArguments at: 2) asArray equals: { 3 @ 4 }.
	self assert: (canvas lastArguments at: 3) asArray equals: { 1 @ 2 }
]

{ #category : 'tests' }
PathCommandRunOnTest >> testQuadraticCurveToRunOn [

	| cmd canvas |
	cmd := PathQuadraticCurveToCommand new
		       toPoints: { 10 @ 20. 30 @ 40 }
		       controlPoints: { 5 @ 5. 15 @ 15 }.
	canvas := self canvas.
	cmd runOn: canvas.
	self
		assert: canvas lastSelector
		equals: #multiQuadraticCurveTo:toPoints:controlPoints:.
	self assert: (canvas lastArguments at: 1) equals: false.
	self
		assert: (canvas lastArguments at: 2) asArray
		equals: { 10 @ 20. 30 @ 40 }.
	self
		assert: (canvas lastArguments at: 3) asArray
		equals: { 5 @ 5. 15 @ 15 }
]

{ #category : 'tests' }
PathCommandRunOnTest >> testSmoothCubicCurveRunOn [

	| cmd canvas to c2 |
	to := OrderedCollection with: 70 @ 80.
	c2 := OrderedCollection with: 50 @ 60.
	cmd := PathCurveToSmoothCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: true.
	cmd instVarNamed: 'toPoints' put: to.
	cmd instVarNamed: 'control2Points' put: c2.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiCurveToSmooth:toPoints:control2Points:.
	self assert: (canvas lastArguments at: 1) equals: true.
	self assert: (canvas lastArguments at: 2) equals: to.
	self assert: (canvas lastArguments at: 3) equals: c2
]

{ #category : 'tests' }
PathCommandRunOnTest >> testVerticalLineRunOn [

	| cmd canvas ys |
	ys := #( 100 200 ).
	cmd := PathLineToVCommand new.
	cmd instVarNamed: 'coordinatesAreRelative' put: true.
	cmd instVarNamed: 'ys' put: ys.
	canvas := self canvas.
	cmd runOn: canvas.
	self assert: canvas lastSelector equals: #multiLineTo:ys:.
	self assert: (canvas lastArguments at: 1) equals: true.
	self assert: (canvas lastArguments at: 2) equals: ys
]
