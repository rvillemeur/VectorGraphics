"
A scene root that remembers which kit measured its text, so that it can draw itself through that
kit later.

Bloc measures every text span during layout through BlHostRenderer preferableClass, and a span
keeps the scaled font of the kit that measured it. A span measured by a renderer of this project
holds a VGScaledFont over a VGFontFace, which Alexandrie cannot draw: its context asks the face
for tfPointerAddress, the FreeType handle, and the message is not understood. The inspector meets
this the moment a reader opens such a scene, because the Preview tab is BlElement >>
inspectionPreview:, which is asForm asMorph, and asForm draws through whichever kit the image has
posed. Before this class the tab was empty in any image that had not posed this project.

So asForm poses rendererClassForDrawing — the kit that measured me, or the posed one when nobody
stamped me — for the length of the drawing, and puts the posed kit back afterwards, because that
class is global state of Bloc. The Measurement view names all three kits, and printOn: names the
one that measured me.

VGFrameProfile builds its scene root as one of these, stamped with the class posed while the
scene is built, which withRendererClass:during: has already set. Nothing else about a profile
changes: both frames are timed by drawing on a canvas with aeFullDrawOn:, never through asForm.

    (VGFrameProfile new extent: 80 @ 40; cards: 1; yourself)
        sceneForRendererClass: VGRenderer
"
Class {
	#name : 'VGMeasuredScene',
	#superclass : 'BlElement',
	#instVars : [
		'rendererClass'
	],
	#category : 'VectorGraphics-Bloc-Elements',
	#package : 'VectorGraphics-Bloc',
	#tag : 'Elements'
}

{ #category : 'instance creation' }
VGMeasuredScene class >> measuredBy: aRendererClass [
	"A scene root whose text was measured through that renderer class, so that it can draw itself
	 through the same kit later, whatever the image has posed by then."

	^ self new
		  rendererClass: aRendererClass;
		  yourself
]

{ #category : 'converting' }
VGMeasuredScene >> asForm [
	"The inherited method sends `BlHostRenderer preferableClass newFormFrom: self`, so a scene
	 measured by one kit is drawn by whichever kit the image has posed. That is how the inspector
	 Preview tab showed nothing: Alexandrie read a VGFontFace and `tfPointerAddress` was not
	 understood. I pose the kit that measured me for the length of the drawing and put the posed
	 one back, because the class is global state of Bloc."

	| previous |
	previous := BlHostRenderer preferableClass.
	^ [
	  BlHostRenderer preferableClass: self rendererClassForDrawing.
	  super asForm ] ensure: [ BlHostRenderer preferableClass: previous ]
]

{ #category : 'inspector' }
VGMeasuredScene >> inspectorMeasurement: aBuilder [
	"Why the Preview tab shows what it shows: the kit that measured my text, the kit the image has
	 posed, and the kit `asForm` will draw me through, which is asked of
	 `rendererClassForDrawing` and not restated here. The rows are plain associations rather than
	 VGInspectorRow, because that class is in VectorGraphics-Bloc-Text and this package names
	 nothing of the cairo route."

	<inspectorPresentationOrder: 20 title: 'Measurement'>
	^ aBuilder newTable
		  items: { 
				  ('Measured by' -> self rendererClass).
				  ('Posed in this image' -> BlHostRenderer preferableClass).
				  ('Drawn through' -> self rendererClassForDrawing) };
		  addColumn: ((SpStringTableColumn
				    title: 'What'
				    evaluated: [ :each | each key ]) width: 200);
		  addColumn: (SpStringTableColumn
				   title: 'Kit'
				   evaluated: [ :each | each value printString ]);
		  yourself
]

{ #category : 'inspector' }
VGMeasuredScene >> inspectorMeasurementContext: aContext [
	"Every scene has a kit to name, so the view always applies."

	aContext active: true
]

{ #category : 'printing' }
VGMeasuredScene >> printOn: aStream [
	"Which kit measured me, which is what tells one scene of a profile from another. The
	 inherited method prints the identity hash, which says nothing about the drawing."

	aStream
		nextPutAll: self class name;
		nextPut: $(;
		nextPutAll: 'measured by ';
		nextPutAll:
			(rendererClass ifNil: [ 'nobody' ] ifNotNil: [ :each | each name ]);
		nextPut: $)
]

{ #category : 'accessing' }
VGMeasuredScene >> rendererClass [
	"The renderer class my text was measured through. Nil means nobody stamped me, and then I draw
	 as any element does."

	^ rendererClass
]

{ #category : 'accessing' }
VGMeasuredScene >> rendererClass: aRendererClass [
	"Record the renderer class my text was measured through."

	rendererClass := aRendererClass
]

{ #category : 'accessing' }
VGMeasuredScene >> rendererClassForDrawing [
	"The kit `asForm` draws me through: the one that measured me, or the posed one when nobody
	 stamped me. The view asks this rather than restating it, so the two cannot drift."

	^ rendererClass ifNil: [ BlHostRenderer preferableClass ]
]
