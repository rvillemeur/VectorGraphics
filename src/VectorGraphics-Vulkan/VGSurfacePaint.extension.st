Extension { #name : 'VGSurfacePaint' }

{ #category : '*VectorGraphics-Vulkan' }
VGSurfacePaint >> isTiledFillPaint [
	"My pixels travel to the device as they stand, so they have to be of the one format a frame
	 is encoded for."

	^ surface format = VGTiledFillEncoding targetFormat
]

{ #category : '*VectorGraphics-Vulkan' }
VGSurfacePaint >> tiledSourceExtent [
	"The extent of my surface and not of the frame: a source smaller than the frame is what an
	 extend mode is for, and a larger one is sampled where it is asked for."

	^ surface width @ surface height
]

{ #category : '*VectorGraphics-Vulkan' }
VGSurfacePaint >> writeTiledSourceInto: aWordArray at: anOffset [
	"My pixels row by row from the top left and packed to my own width, whatever the stride of
	 the surface is. Each is asked of the surface itself, which drains a source that has not been
	 drawn yet, exactly as the software backend does when it samples one."

	| width |
	width := surface width.
	0 to: surface height - 1 do: [ :y |
		0 to: width - 1 do: [ :x |
			aWordArray
				at: anOffset + (y * width) + x + 1
				put: (surface pixelAtX: x y: y) ] ]
]
