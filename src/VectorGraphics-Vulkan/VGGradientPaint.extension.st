Extension { #name : 'VGGradientPaint' }

{ #category : '*VectorGraphics-Vulkan' }
VGGradientPaint >> isTiledFillPaint [
	"A gradient is the matrix and the geometry of its coefficient block together with its stops,
	 and the buffers carry both."

	^ true
]
