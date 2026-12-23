Extension { #name : 'VGFillEntry' }

{ #category : '*VectorGraphics-Vulkan' }
VGFillEntry >> isTiledFillEntry [
	"A fill carries a path, and its coverage is the walk over its own edges."

	^ true
]
