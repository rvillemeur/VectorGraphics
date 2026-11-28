"
I hold the declared hand-off list and the recorded fixture to the image, without recording
anything.

Every declared pair names a method this image really holds, the list is still one method
per layer crossing rather than a profile, every declared method carries its line of
explanation, and the fixture is a walkable route: its rows are in order, they name
declared methods alone, and no row is more than one layer deeper than the row before it.

Recording the run again and comparing it with the fixture is `VGFontRouteRecordingGateTest`,
which is slow and is run on its own.
"
Class {
	#name : 'VGFontRouteRecordingTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Documentation-Tests',
	#package : 'VectorGraphics-Documentation-Tests'
}

{ #category : 'fixture' }
VGFontRouteRecordingTest >> isTabOffered: aClass [
	"Whether a reader opening aClass is offered the Hand-offs tab, asked the way the inspector
	 asks it: through the gate, with a context of its own."

	| context |
	context := StInspectionContext new
		           inspectedObject: aClass;
		           methodSelector: #inspectorHandOffs:;
		           yourself.
	aClass inspectorHandOffsContext: context.
	^ context isActive
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testEveryDeclaredHandOffCarriesANoteSayingWhatTheCrossingIs [
	"A method name alone says where the route goes, not what happens there. Each declared
	 method carries one line, and a method declared without one is an unfinished entry
	 rather than a silent gap in the tab."

	| unexplained |
	unexplained := VGFontRouteRecording declaredHandOffPairs reject: [ :each |
		               (VGFontRouteRecording noteFor: each second) notNil ].
	self
		assert: unexplained isEmpty
		description: 'these hand-offs carry no note: '
			, unexplained asArray printString
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testEveryDeclaredHandOffIsARealMethodOfThisImage [
	"The declared list is the one place this documentation names methods of Bloc, of
	 Alexandrie and of this project at once. A name that has gone stale would quietly
	 shorten the recorded route, so each pair is resolved here and the class and selector
	 are reported when one does not resolve."

	| stale |
	stale := VGFontRouteRecording declaredHandOffPairs reject: [ :each |
		         | class |
		         class := Smalltalk globals at: each first ifAbsent: [ nil ].
		         class notNil and: [ class includesSelector: each second ] ].
	self
		assert: stale isEmpty
		description: 'these hand-offs name no method of this image: '
			, stale asArray printString
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testTheDeclaredListIsOneMethodPerLayerCrossingAndNoMore [
	"The list is a reading aid, not a profile. Between twelve and eighteen methods is what
	 was agreed: enough for one crossing of each layer of the route, few enough that a
	 reader can hold the whole picture."

	self assert: VGFontRouteRecording declaredHandOffPairs size >= 12.
	self assert: VGFontRouteRecording declaredHandOffPairs size <= 18
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testTheEngineOffersTheHandOffsTabBesideItsRouteTab [
	"A reader who opens the font engine sees two tabs: Route, which says what is posed right
	 now, and Hand-offs, which says in which order the layers of that route hand the work on.
	 The second is an extension installed by the documentation package, so the engine package
	 depends on nothing new."

	| context presenter rows |
	self
		assert: (VGFontEngine class >> #inspectorHandOffs:) protocol name
		equals: #'*VectorGraphics-Documentation'.
	context := StInspectionContext new
		           inspectedObject: VGFontEngine;
		           methodSelector: #inspectorHandOffs:;
		           yourself.
	presenter := context basicNewInspectionPresenter:
		             (SpPresenterBuilder newApplication: SpApplication new).
	rows := presenter items.
	self assert: rows size equals: VGFontRouteRecording recordedRoute size.
	self
		assert: (rows collect: [ :each | each selector ]) asArray
		equals: (VGFontRouteRecording recordedRoute collect: [ :each | each third ])
			asArray
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testTheFixtureIsAWalkableRouteThroughDeclaredMethodsAlone [
	"What the fixture has to be for the re-recording gate to mean anything: its rows are in
	 order from one, each names a declared method, and a row is never more than one layer
	 deeper than the row before it, because a step is nested in the call above it or in
	 one of its callers."

	| rows declared previousDepth |
	rows := VGFontRouteRecording recordedRoute.
	declared := (VGFontRouteRecording declaredHandOffPairs collect: [ :each |
		             each second ]) asSet.
	self assert: (rows collect: [ :each | each first ]) asArray equals: (1 to: rows size) asArray.
	previousDepth := -1.
	rows do: [ :each |
		self assert: (declared includes: each third).
		self assert: each second <= (previousDepth + 1).
		previousDepth := each second ]
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testTheHandOffsTabIsOfferedOnTheClassThatInstallsTheRoute [
	"The recorded route is the route this class poses, so the tab belongs to the class that
	 installs it and is not offered on a subclass, which would show a route it did not pose.
	 The rule is asked of the class, exactly as the Route tab beside it asks it."

	| subclass |
	self assert: (self isTabOffered: VGFontEngine).
	subclass := (VGFontEngine << #VGFontEngineOfTheHandOffsTabTest)
		            package: 'VectorGraphics-Documentation-Tests';
		            install.
	[ self deny: (self isTabOffered: subclass) ] ensure: [
		subclass removeFromSystem ]
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testTheHandOffsTabListsTheWholeRouteWithItsNotes [
	"The tab a reader opens on the recording: one row per hand-off, the nesting shown by
	 indenting the name, and the note of the crossing beside it. A column block only runs
	 per drawn row, so it is sent the item here."

	| recording context presenter rows |
	recording := VGFontRouteRecording fromFixture.
	context := StInspectionContext new
		           inspectedObject: recording;
		           methodSelector: #inspectorHandOffs:;
		           yourself.
	presenter := context basicNewInspectionPresenter:
		             (SpPresenterBuilder newApplication: SpApplication new).
	rows := presenter items.
	self assert: rows size equals: recording handOffs size.
	self assert: ((presenter columns second evaluation value: rows last)
			 includesSubstring: 'outlineOfGlyphAt:').
	self assert: ((presenter columns third evaluation value: rows first)
			 includesSubstring: 'family')
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testTheRecordingReadFromTheFixtureHasOneHandOffPerRecordedRow [
	"The object a reader opens: the kept rows, read back with no recording and no waiting,
	 each carrying the note of the method it crossed."

	| recording |
	recording := VGFontRouteRecording fromFixture.
	self
		assert: recording handOffs size
		equals: VGFontRouteRecording recordedRoute size.
	self assert: recording handOffs first depth equals: 0.
	recording handOffs do: [ :each |
		self assert: each note notNil.
		self assert: each selector notNil ]
]
