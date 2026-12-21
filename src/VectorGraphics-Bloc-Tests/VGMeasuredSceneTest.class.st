"
Tests of VGMeasuredScene: the scene root that remembers which kit measured its text.

Four facts. A scene draws through the kit that measured it and puts the posed kit back. A scene
nobody stamped draws through the posed kit and poses nothing. A scene prints the kit that
measured it. The Measurement view names the measuring kit, the posed kit and the drawing kit,
fills every cell and opens the class a row names.

The bug these tests exist for is stated once more in VGFrameProfileTest >>
testASceneDrawsItselfThroughBlocWhateverRendererTheImageHasPosed, from the profile side.
"
Class {
	#name : 'VGMeasuredSceneTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Bloc-Tests',
	#package : 'VectorGraphics-Bloc-Tests'
}

{ #category : 'tests' }
VGMeasuredSceneTest >> testASceneDrawsThroughTheKitThatMeasuredItAndPutsThePosedOneBack [
	"The fact the class exists for. The text of this scene was measured by this project, so
	 Alexandrie cannot draw it, and `asForm` has to pose the kit that measured it. The posed class
	 is global state of Bloc, so it goes back when the drawing returns: the drawing answers the
	 form and the class posed at that moment together, because reading the class afterwards would
	 read the one the test put back."

	| scene drawing previous |
	scene := VGFrameProfile new
		         extent: 80 @ 40;
		         cards: 1;
		         sceneForRendererClass: VGRenderer.
	previous := BlHostRenderer preferableClass.
	drawing := [
	           BlHostRenderer preferableClass: BARenderer.
	           { 
		           scene asForm.
		           BlHostRenderer preferableClass } ] ensure: [
		           BlHostRenderer preferableClass: previous ].
	self assert: scene rendererClass equals: VGRenderer.
	self assert: drawing first extent equals: 80 @ 40.
	self assert: drawing first bits asSet size > 1.
	self assert: drawing second equals: BARenderer
]

{ #category : 'tests' }
VGMeasuredSceneTest >> testASceneNobodyStampedDrawsThroughThePosedRenderer [
	"A scene with no renderer class recorded is an element like any other: it draws through
	 whichever kit the image has posed, and poses nothing of its own. The layout is settled by
	 the drawing itself, which lays a detached element out before it walks it."

	| scene form previous |
	scene := VGMeasuredScene new
		         extent: 20 @ 10;
		         background: Color red;
		         yourself.
	previous := BlHostRenderer preferableClass.
	form := [
	        BlHostRenderer preferableClass: BARenderer.
	        scene asForm ] ensure: [
		        BlHostRenderer preferableClass: previous ].
	self assert: scene rendererClass isNil.
	self assert: form extent equals: 20 @ 10.
	self assert: (form colorAt: 10 @ 5) equals: Color red
]

{ #category : 'tests' }
VGMeasuredSceneTest >> testASceneSaysWhichKitMeasuredIt [
	"A reader of a list of elements tells one scene from another by what measured it, so the
	 printed form carries the renderer class and not only the class of the element. The shape
	 follows Bloc's own, which prints the class name without an article."

	self
		assert: (VGMeasuredScene measuredBy: VGRenderer) printString
		equals: 'VGMeasuredScene(measured by VGRenderer)'.
	self
		assert: VGMeasuredScene new printString
		equals: 'VGMeasuredScene(measured by nobody)'
]

{ #category : 'tests' }
VGMeasuredSceneTest >> testTheMeasurementViewNamesBothKitsAndFillsEveryCell [
	"The Measurement view answers why the Preview tab shows what it shows: which kit measured the
	 scene, which one the image has posed, and which one the drawing will go through. A column
	 block only runs for a drawn row, so the test runs each of them by hand."

	| scene table items kits |
	scene := VGMeasuredScene measuredBy: VGRenderer.
	table := scene inspectorMeasurement:
		         (SpPresenterBuilder newApplication: SpApplication new).
	items := table items.
	self deny: items isEmpty.
	table columns do: [ :column |
		items do: [ :item |
			self deny: (column evaluation value: item) isEmptyOrNil ] ].
	kits := items collect: [ :each | each value ].
	self assert: (kits includes: VGRenderer).
	self assert: (kits includes: BlHostRenderer preferableClass).
	self
		assert: (items collect: [ :each | each key ]) asArray
		equals: #( 'Measured by' 'Posed in this image' 'Drawn through' )
]
