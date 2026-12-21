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

{ #category : 'running' }
VGFontRouteRecordingTest >> presenterOfTheHandOffsTabOn: anObject [
	"The Hand-offs tab built the way the inspector builds it, through a context and the presenter
	 builder, which is what Pharo 13 and later require of a view."

	| context |
	context := StInspectionContext new
		           inspectedObject: anObject;
		           methodSelector: #inspectorHandOffs:;
		           yourself.
	^ context basicNewInspectionPresenter:
		  (SpPresenterBuilder newApplication: SpApplication new)
]

{ #category : 'running' }
VGFontRouteRecordingTest >> tableOfTheHandOffsTabOn: anObject [
	"The table inside the Hand-offs tab. The tab is a table above a note text, so the rows are
	 one presenter down from the tab itself."

	^ (self presenterOfTheHandOffsTabOn: anObject) presenters detect: [ :each |
		  each isKindOf: SpTablePresenter ]
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testAHandOffNamesTheCompiledMethodItWasRecordedOn [
	"A recorded hand-off carries a selector alone, because that is what a meta-link answers. The
	 class is read back from the declared pairs, which name exactly one class per selector, so a
	 reader can open the method the route crossed. A selector no declaration mentions answers
	 nil, so a recording made by another version shows nothing rather than a wrong method. The
	 classes are named here by symbol: this package may not name the Bloc half of the route."

	| handOffs |
	handOffs := VGFontRouteRecording fromFixture handOffs.
	self assert: handOffs first method methodClass name equals: #VGFontManager.
	self
		assert: handOffs first method selector
		equals: #detectFamilyName:slant:weight:stretch:ifNone:.
	self assert: handOffs last method methodClass name equals: #VGFontFace.
	self assert: handOffs last method selector equals: #outlineOfGlyphAt:.
	self
		assert: (VGFontHandOff order: 1 depth: 0 selector: #zork note: nil) method
		equals: nil
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testDivingIntoAHandOffOpensTheMethodItNames [
	"What a reader gets when a row of the Hand-offs tab is opened. The inspector dives into
	 selectedItem asInspectorModel and a view cannot change that, so the hand-off answers the
	 model of its own method: the reader lands on the code the route crossed, not on the row
	 object. A hand-off naming no method of this image opens itself, so the dive always reaches
	 something."

	| handOff orphan |
	handOff := VGFontRouteRecording fromFixture handOffs first.
	self
		assert: handOff asInspectorModel inspectedObject
		identicalTo: handOff method.
	self assert: handOff method methodClass name equals: #VGFontManager.
	orphan := VGFontHandOff order: 1 depth: 0 selector: #zork note: nil.
	self assert: orphan asInspectorModel inspectedObject identicalTo: orphan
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

	| table rows |
	self
		assert: (VGFontEngine class >> #inspectorHandOffs:) protocol name
		equals: #'*VectorGraphics-Documentation'.
	table := self tableOfTheHandOffsTabOn: VGFontEngine.
	rows := table items.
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

	| recording table rows |
	recording := VGFontRouteRecording fromFixture.
	table := self tableOfTheHandOffsTabOn: recording.
	rows := table items.
	self assert: rows size equals: recording handOffs size.
	self assert: ((table columns second evaluation value: rows last)
			 includesSubstring: 'outlineOfGlyphAt:').
	self assert: ((table columns third evaluation value: rows first)
			 includesSubstring: 'family')
]

{ #category : 'tests' }
VGFontRouteRecordingTest >> testTheHandOffsTabShowsTheWholeNoteOfTheSelectedRowUnderTheTable [
	"Thirty-five of the forty-nine notes are longer than sixty characters, so the column cuts
	 them. The tab therefore holds a table above and a text below, and selecting a row writes
	 that row's whole note into the text. A Spec table activates per row and never per column,
	 so this is the only way the note can be read in full."

	| presenter table note |
	presenter := self presenterOfTheHandOffsTabOn: VGFontRouteRecording fromFixture.
	table := presenter presenters detect: [ :each | each isKindOf: SpTablePresenter ].
	note := presenter presenters detect: [ :each | each isKindOf: SpTextPresenter ].
	self deny: note isEditable.
	self assert: note text equals: ''.
	table selectIndex: 1.
	self assert: note text equals: table items first note.
	self assert: (note text includesSubstring: 'Bloc asks for a family by name')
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
