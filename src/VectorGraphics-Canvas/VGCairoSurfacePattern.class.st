"
I am a VGCairoPattern holding another surface used as a source, which is what an image background and an image paint need.

I answer the frozen paint format, which `doc/decisions/canvas-replaces-cairo.md` states.
"
Class {
	#name : 'VGCairoSurfacePattern',
	#superclass : 'VGCairoPattern',
	#category : 'VectorGraphics-Canvas-Pattern',
	#package : 'VectorGraphics-Canvas',
	#tag : 'Pattern'
}

{ #category : 'accessing' }
VGCairoSurfacePattern class >> paintClass [
	^ VGSurfacePaint
]

{ #category : 'instance creation' }
VGCairoSurfacePattern class >> surface: aSurface [
	^ (self new)
		  surface: aSurface;
		  yourself
]

{ #category : 'accessing' }
VGCairoSurfacePattern >> surface [
	^ paint surface
]

{ #category : 'accessing' }
VGCairoSurfacePattern >> surface: aSurface [
	paint surface: aSurface
]
