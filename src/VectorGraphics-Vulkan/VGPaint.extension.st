Extension { #name : 'VGPaint' }

{ #category : '*VectorGraphics-Vulkan' }
VGPaint >> isTiledFillPaint [
	"Whether the tiled rasteriser evaluates me. A solid colour is one pixel wherever it is asked
	 for; any other paint is refused until its own class answers for it. A mesh carries patches,
	 which are in neither a block, a stop list nor a run of pixels. Here and not in
	 VectorGraphics-Canvas because the subset is the tiled rasteriser's own."

	^ self isSolid
]

{ #category : '*VectorGraphics-Vulkan' }
VGPaint >> tiledSourceExtent [
	"The extent of the pixels the tiled rasteriser uploads for me, which is empty for every paint
	 but a surface. Here and not in VectorGraphics-Canvas because the pixel buffer is the tiled
	 rasteriser's own layout."

	^ 0 @ 0
]

{ #category : '*VectorGraphics-Vulkan' }
VGPaint >> writeTiledSourceInto: aWordArray at: anOffset [
	"I have no source pixels, so the run I own in that buffer is empty."
	
]
