"
I am the gate that keeps the recorded font route true, by recording it again.

`VGFontRouteRecording` keeps the order of the hand-offs as a fixture, so that a reader opening
the *Hand-offs* tab instruments nothing. A fixture is a copy, and a copy can go stale: I
record the same run again and compare it row for row, I state that not one of the sixteen
instrumented methods is left linked when the run is over, and I state that the frame drawn
with the links on is the frame drawn without them, pixel for pixel.

I am run on my own, with nothing else touching the image. Each of my tests installs and
removes meta-links on methods of three projects — this one, Bloc and Alexandrie — which
recompiles every one of them, and draws a real frame of text through a headless host. A test
takes about 150 ms in this image, so it is the recompiling and not the clock that asks for
the image to itself. Commit before running me: a run interrupted part way is only safely
undone against a clean checkout.
"
Class {
	#name : 'VGFontRouteRecordingGateTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Documentation-Tests',
	#package : 'VectorGraphics-Documentation-Tests'
}

{ #category : 'tests' }
VGFontRouteRecordingGateTest >> testRecordingTheRouteChangesNothingThatIsDrawn [
	"A recording that changed the frame would document a route nobody else runs. The same run
	 is drawn twice, once with the links on and once without, and the pixels are compared:
	 the drawn form is what the whole route exists to produce.
	 That the frame has ink is stated first, because two blank frames are equal and would
	 make this gate pass while saying nothing. Five letters anti-aliased give this frame
	 about ninety distinct pixel values."

	| untraced traced |
	untraced := self theRunTheFixtureWasRecordedFrom value form.
	self assert: untraced bits asSet size > 2.
	traced := (VGFontRouteRecording recordTheRouteOf:
		           self theRunTheFixtureWasRecordedFrom) result form.
	self assert: traced extent equals: untraced extent.
	self assert: traced bits equals: untraced bits
]

{ #category : 'tests' }
VGFontRouteRecordingGateTest >> testTheFixtureIsWhatARealRunRecordsNow [
	"What keeps the kept recording true. The route is recorded again, now, and compared row
	 for row with the fixture: a layer that stops handing the work on where it did, or starts
	 handing it on somewhere new, fails here and nowhere else."

	| live |
	live := VGFontRouteRecording fromLiveRecordingOf:
		        self theRunTheFixtureWasRecordedFrom.
	self
		assert: live route asArray
		equals: VGFontRouteRecording recordedRoute asArray
]

{ #category : 'tests' }
VGFontRouteRecordingGateTest >> testTheRecordingLeavesNoDeclaredMethodLinked [
	"Recording instruments production methods of three projects, so the gate that matters most
	 is this one: when the run is over, not one of them is still linked. The recorder takes
	 the links off in an ensure: block, and the question is asked of the methods the image
	 holds now, because installing a link recompiles the method it is installed on."

	| linked |
	VGFontRouteRecording recordTheRouteOf: self theRunTheFixtureWasRecordedFrom.
	linked := VGFontRouteRecording declaredHandOffMethods select: [ :each |
		          | method |
		          method := each methodClass compiledMethodAt: each selector.
		          method ast hasMetalink ].
	self
		assert: linked isEmpty
		description: 'these methods are still linked: ' , linked asArray printString
]

{ #category : 'fixture' }
VGFontRouteRecordingGateTest >> theRunTheFixtureWasRecordedFrom [
	"The run every gate here drives: a Bloc space of text drawn headless into a pixel buffer
	 through this project''s font engine. The block is named here rather than in the
	 documentation package, because which run is recorded is a fact about the examples."

	^ [ VGAeRendererExamples spaceWithTextDrawnIntoAPixelBuffer ]
]
