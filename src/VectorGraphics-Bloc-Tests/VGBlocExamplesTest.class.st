"
I hold the Bloc backend to the same rules as the rest of the project: every example runs and
answers a fresh object, every example holder has a class comment, and every inspector view of
every example builds, fills its cells and carries a gate.
The rules themselves are inherited from `VGCairoExamplesTest`, and only the list of example
holders is mine, so a rule added there is asked of this package too.
One consequence of inheriting them: a run of the Cairo test package also runs those rules
against these holders, because Pharo builds a suite from the concrete subclasses as well.

"
Class {
	#name : 'VGBlocExamplesTest',
	#superclass : 'VGCairoExamplesTest',
	#instVars : [
		'previousRenderer'
	],
	#category : 'VectorGraphics-Bloc-Tests',
	#package : 'VectorGraphics-Bloc-Tests'
}

{ #category : 'accessing' }
VGBlocExamplesTest >> exampleHolders [
	^ {
		  VGAeCanvasExamples.
		  VGAeRendererExamples.
		  VGAeTextContextExamples.
		  VGAeTextFontExamples.
		  VGCanvasExamples.
		  VGDrawnFrameElementExamples.
		  VGFontManagerExamples.
		  VGFrameProfileExamples.
		  VGHarfbuzzShapingExamples.
		  VGRendererExamples }
]

{ #category : 'running' }
VGBlocExamplesTest >> setUp [
	"The examples of this package build elements that draw through this project, and one of
	 them, VGDrawnFrameElement, refuses a surface no canvas of this project built. A reader
	 opens such an element with this renderer posed; the gates below have to open it the same
	 way, or whether they pass depends on which renderer the test run before them left behind."

	super setUp.
	previousRenderer := BlHostRenderer preferableClass.
	BlHostRenderer preferableClass: VGRenderer
]

{ #category : 'running' }
VGBlocExamplesTest >> tearDown [
	"The renderer this image had before is put back, so a test of another suite reads the
	 image it was written against."

	BlHostRenderer preferableClass: previousRenderer.
	super tearDown
]
