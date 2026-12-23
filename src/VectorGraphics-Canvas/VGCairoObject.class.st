"
I am the abstract root of the Cairo replacement classes: the context, the image surface and the pattern.

I answer the messages a caller written against Cairo sends to any of them: status, which succeeds unless a subclass holds a real one, isNull, and autoRelease and externallyFree, which do nothing because no subclass of mine holds an external resource. I hold no state.
"
Class {
	#name : 'VGCairoObject',
	#superclass : 'Object',
	#category : 'VectorGraphics-Canvas-Context',
	#package : 'VectorGraphics-Canvas',
	#tag : 'Context'
}

{ #category : 'resources' }
VGCairoObject >> autoRelease [
	"A no-op: I hold no external resource, so there is nothing for the finalisation registry to
	 free. The selector exists because a caller written against Cairo sends it."

	^ self
]

{ #category : 'resources' }
VGCairoObject >> externallyFree [
	"A no-op, for the same reason as autoRelease: my pixels are Pharo objects, or they belong to the
	 host window that lent them to me."

	^ self
]

{ #category : 'testing' }
VGCairoObject >> isNull [
	"A Cairo object answers whether its handle is a NULL pointer, and `AeCanvas >> isValid` asks it
	 of the context. Mine are Pharo objects, so there is no handle and nothing is ever NULL."

	^ false
]

{ #category : 'accessing' }
VGCairoObject >> status [
	"Cairo puts a status on every context and surface, and AeCanvas sends ensureIsSuccess to it.
	 Success is the answer for an object that cannot fail; a context and an image surface hold a
	 real status and override this."
	^ VGCairoStatus success
]
