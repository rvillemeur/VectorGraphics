"
One recorded frame of the tiled fill subset, written out as the flat buffers a dispatch uploads: one buffer a binding of `VGTiledFillKernel`, held by `VGTiledFillBuffers`, which knows how large each of them is and nothing of what a record inside one holds. The words and the floats are kept in buffers of their own so that a kernel never bitcasts one into the other. The layout is class-side and nowhere else — one method a stride, one method a field — so the kernel of the next step and the writer here read the same names. Coordinates narrow to single floats here, because that is what the device computes in.

My `decoder` reads the buffers back, and its inspector tabs show what they hold. `grid`, `touchedTileIndexes`, `touchedTileCount`, `binnedEntryCount` and `entriesOfTileAt:` are the five messages `VGTiledFillRasteriser` sends whatever it draws; the last is answered by the decoder, which rebuilds the entries out of the buffers alone, as `VGFillEntry` holding a `VGPixelPaint`. So the rasteriser of the first step draws a frame from the encoding and from nothing else, and a test holds the layout against the same frame narrowed to single floats before any kernel exists. A header carries the premultiplied source pixel, the operator code, the fill rule code, the aliased flag, the alpha byte and the window of edges; a tile record carries the tile, its corner in whole pixels and the window of entry references, in tile order, so a row is found by a halving search here and handed to a workgroup there.

The frame is encoded for one surface format, which `targetFormat` names: the source pixel and the alpha byte are quantised while they are written.
"
Class {
	#name : 'VGTiledFillEncoding',
	#superclass : 'Object',
	#traits : 'TVGStageRecording',
	#classTraits : 'TVGStageRecording classTrait',
	#instVars : [
		'grid',
		'buffers',
		'decoder',
		'bands',
		'sources'
	],
	#category : 'VectorGraphics-Vulkan-Tiles',
	#package : 'VectorGraphics-Vulkan',
	#tag : 'Tiles'
}

{ #category : 'codes' }
VGTiledFillEncoding class >> aliasedName [
	"Cairo's #none mode, which is the only antialiasing mode that changes what the rasteriser
	 does: the other six ask for antialiasing of one quality or another."
	^ #none
]

{ #category : 'codes' }
VGTiledFillEncoding class >> antialiasAtFlag: aFlag [
	^ aFlag = (self flagForAliased: true)
		  ifTrue: [ self aliasedName ]
		  ifFalse: [ self antialiasedName ]
]

{ #category : 'codes' }
VGTiledFillEncoding class >> antialiasedName [
	"The mode every entry that is not aliased is decoded under. The six antialiasing modes are
	 sampled the same way, so the buffer carries the distinction the rasteriser makes and not
	 the one Cairo's enumeration makes."
	^ #default
]

{ #category : 'codes' }
VGTiledFillEncoding class >> codeForFillRule: aSymbol [
	^ self fillRuleNames indexOf: aSymbol
]

{ #category : 'codes' }
VGTiledFillEncoding class >> codeForOperator: anOperator [
	^ (self operatorTable detect: [ :each | each value = anOperator ]) key
]

{ #category : 'codes' }
VGTiledFillEncoding class >> fillRuleAtCode: aCode [
	^ self fillRuleNames at: aCode
]

{ #category : 'codes' }
VGTiledFillEncoding class >> fillRuleNames [
	"The two rules a fill can be drawn under, and the order is the order of their codes."
	^ #( #winding #evenOdd )
]

{ #category : 'codes' }
VGTiledFillEncoding class >> flagForAliased: aBoolean [
	^ aBoolean asBit
]

{ #category : 'codes' }
VGTiledFillEncoding class >> fullAlphaByte [
	"The alpha byte of a fill faded by nothing at all, and the divisor that reads a byte back as
	 the alpha it stands for. The format keeps a channel as a sixteen-bit short and stores its
	 top byte, so two hundred and fifty-seven times a byte, shifted down by eight, is that byte
	 again: a byte read back this way quantises to itself."
	^ 255
]

{ #category : 'layout' }
VGTiledFillEncoding class >> gradientClassAtTag: aCode [
	"The gradient paint class that goes by that tag, asked of the classes themselves rather than
	 read from a table of mine, so a gradient added to the hierarchy needs no edit here."

	^ VGGradientPaint allSubclasses detect: [ :each | each paintTag = aCode ]
]

{ #category : 'instance creation' }
VGTiledFillEncoding class >> of: aDisplayList extent: anExtent [
	"The frame of a surface of that extent, binned over a grid of the default tile size and
	 encoded. The binning is built inside the encoding so that a caller which asked for the
	 phases is charged for it as the bin phase."

	^ self new encode: aDisplayList extent: anExtent
]

{ #category : 'instance creation' }
VGTiledFillEncoding class >> of: aDisplayList grid: aGrid [
	^ self new encode: aDisplayList grid: aGrid
]

{ #category : 'instance creation' }
VGTiledFillEncoding class >> on: aBinning [
	"The frame a binning holds, written out as buffers."
	^ self new setBinning: aBinning
]

{ #category : 'codes' }
VGTiledFillEncoding class >> operatorAtCode: aCode [
	^ (self operatorTable detect: [ :each | each key = aCode ]) value
]

{ #category : 'codes' }
VGTiledFillEncoding class >> operatorTable [
	"The code each operator of the subset goes by. The operators are the rasteriser's own list,
	 so the subset is stated in one place, and the codes run from one, which leaves zero
	 standing for a word never written."
	^ VGTiledFillRasteriser supportedOperators withIndexCollect: [ :each :index |
		  index -> each ]
]

{ #category : 'accessing' }
VGTiledFillEncoding class >> stageNames [
	"The phases the host half of a frame is paid in, in the order it pays them, which is the
	 order the encoding wraps them in and the order a report shows them in. This table is the
	 only place that names a phase: a report reads it and a test reads the source against it, so
	 a phase cannot be timed under a name no report shows. The dispatch's own table,
	 VGTiledFillDispatch class >> stageNames, is the device half and starts where this one ends.
	 The first two are paid before an encoding exists. The display list is built by a caller
	 drawing on a surface, and the binning is built by my own of:extent:, so each is timed
	 around the build rather than inside it; a caller that already holds a binning and sends
	 on: pays neither."

	^ #( #displayList #bin #entriesAsFills #bands #sources #offsets #allocate
	     #writeEntries #writeSourcePixels #writeBandBlocks #writeTiles )
]

{ #category : 'codes' }
VGTiledFillEncoding class >> targetFormat [
	"The one surface format a frame is encoded for. The source pixel and the alpha byte of a
	 header are quantised here, so a target of any other format belongs to the software backend,
	 which is what the backend checks before it hands a frame to a device."
	^ VGCairoSurfaceFormat argb32
]

{ #category : 'writing' }
VGTiledFillEncoding >> allocateBuffersFor: aCollection offsets: aDictionary [
	"The buffers one frame rides to the device in, sized by the entries it holds and by the
	 totals the offsets end in. How large each of them is for those counts belongs to
	 VGTiledFillBuffers, which knows their sizes and nothing of what a record holds; what goes
	 inside one is mine. The shape and the edge buffer carry the band blocks after the whole
	 shapes, so the bands are told where theirs begin."

	buffers := VGTiledFillBuffers new.
	buffers
		allocateForEntries: aCollection size
		edges: (aDictionary at: #edges) last + bands edgeCount
		stops: (aDictionary at: #stops) last
		masks: (aDictionary at: #maskBytes) last.
	buffers allocateForShapes:
		(aDictionary at: #shapes) last + bands blockCount.
	buffers allocateForPixels: (aDictionary at: #sourcePixels) last.
	bands shapeBase: (aDictionary at: #shapes) last.
	decoder := VGTiledFillDecoder on: buffers
]

{ #category : 'tiles' }
VGTiledFillEncoding >> binnedEntryCount [
	^ buffers entryRefs size
]

{ #category : 'accessing' }
VGTiledFillEncoding >> clips [
	^ buffers clips
]

{ #category : 'accessing' }
VGTiledFillEncoding >> decoder [
	"The reader of the buffers I wrote. What a record holds is stated once on each side: I know
	 where every field goes and it knows how to read one back."

	^ decoder
]

{ #category : 'accessing' }
VGTiledFillEncoding >> edgeCount [
	^ buffers edges size / VGTiledFillLayout edgeFloats
]

{ #category : 'accessing' }
VGTiledFillEncoding >> edges [
	^ buffers edges
]

{ #category : 'encoding' }
VGTiledFillEncoding >> encode: aDisplayList extent: anExtent [
	"The frame of a surface of that extent, binned over a grid of the default tile size and
	 written out, with every phase of the work timed where recordStages asked for it."

	^ self encodeBinnedBy: [ VGTileBinning of: aDisplayList extent: anExtent ]
]

{ #category : 'encoding' }
VGTiledFillEncoding >> encode: aDisplayList grid: aGrid [
	"The frame of that display list over a grid given rather than derived, written out, with
	 every phase timed where recordStages asked for it."

	^ self encodeBinnedBy: [ VGTileBinning of: aDisplayList grid: aGrid ]
]

{ #category : 'encoding' }
VGTiledFillEncoding >> encodeBinnedBy: aBlock [
	"The binning the block builds, timed as the bin phase, and then the frame it holds written
	 out. The binning is built here and not by my caller so that its cost is one phase of the
	 host half of a frame rather than a figure nothing reads."

	^ self setBinning: (self timeStage: #bin during: aBlock)
]

{ #category : 'tiles' }
VGTiledFillEncoding >> entriesOfTileAt: anIndex [
	^ decoder entriesOfTileAt: anIndex
]

{ #category : 'decoding' }
VGTiledFillEncoding >> entryAt: anIndex [
	^ decoder entryAt: anIndex
]

{ #category : 'accessing' }
VGTiledFillEncoding >> entryCount [
	^ buffers headers size / VGTiledFillLayout entryHeaderWords
]

{ #category : 'accessing' }
VGTiledFillEncoding >> entryRefs [
	^ buffers entryRefs
]

{ #category : 'accessing' }
VGTiledFillEncoding >> grid [
	^ grid
]

{ #category : 'accessing' }
VGTiledFillEncoding >> headers [
	^ buffers headers
]

{ #category : 'inspector' }
VGTiledFillEncoding >> inspectorPhases: aBuilder [
	<inspectorPresentationOrder: 16 title: 'Phases'>
	"Where the milliseconds of this encoding went: every phase of
	 VGTiledFillEncoding class >> stageNames the build reached, its microseconds, and its share
	 of the ones measured. The order is the table's own, so a phase cannot be shown under a name
	 no report has, and the share is computed from the rows beside it rather than from a figure
	 of my own, which is why it reads as a share of what was timed and not of the frame.
	 The tab is inactive on an encoding built without recordStages, which is every encoding a
	 running tool makes."

	| measured total |
	measured := self stageMicroseconds.
	total := measured values inject: 0 into: [ :sum :each | sum + each ].
	^ aBuilder newTable
		  addColumn: (SpStringTableColumn
				   title: 'Phase'
				   evaluated: [ :each | each key asString ]);
		  addColumn: (SpStringTableColumn
				   title: 'Microseconds'
				   evaluated: [ :each | each value printString ]);
		  addColumn: (SpStringTableColumn
				   title: 'Share'
				   evaluated: [ :each |
					   (each value * 100 / total) asFloat printShowingDecimalPlaces: 1 ]);
		  items: ((self class stageNames select: [ :each |
					    measured includesKey: each ]) collect: [ :each |
				   each -> (measured at: each) ]);
		  yourself
]

{ #category : 'inspecting' }
VGTiledFillEncoding >> inspectorPhasesContext: aContext [
	aContext active: self isRecordingStages
]

{ #category : 'writing' }
VGTiledFillEncoding >> maskByteCountOf: anEntry [
	"The alpha bytes the mask of an entry takes, which an entry that is not a blit has none of."

	^ anEntry tiledMaskBytes size
]

{ #category : 'accessing' }
VGTiledFillEncoding >> maskBytes [
	^ buffers maskBytes
]

{ #category : 'accessing' }
VGTiledFillEncoding >> maskRects [
	^ buffers maskRects
]

{ #category : 'initialization' }
VGTiledFillEncoding >> offsetsFor: aCollection by: aBlock [
	"The running total of aBlock over the entries: where each entry starts in the buffer that
	 holds that thing. It answers one number more than there are entries, the last being the
	 total, which is the size the buffer is allocated at."

	| offsets total |
	offsets := Array new: aCollection size + 1.
	total := 0.
	aCollection withIndexDo: [ :each :index |
		offsets at: index put: total.
		total := total + (aBlock value: each) ].
	offsets at: aCollection size + 1 put: total.
	^ offsets
]

{ #category : 'writing' }
VGTiledFillEncoding >> offsetsOf: aCollection [
	"Where every entry starts in each of the buffers whose records are counted over the whole
	 frame and not one an entry, by the name of that buffer. Each answer holds one number more
	 than there are entries, the last being the total the buffer is allocated at. The pixels of
	 the sources are counted by VGTiledFillSources, which writes them too."

	^ Dictionary newFrom: {
		  (#edges -> (self offsetsFor: aCollection by: [ :each |
			    self totalEdgeCountOf: each ])).
		  (#shapes -> (self offsetsFor: aCollection by: [ :each |
			    self shapeCountOf: each ])).
		  (#stops -> (self offsetsFor: aCollection by: [ :each |
			    self stopCountOf: each ])).
		  (#maskBytes -> (self offsetsFor: aCollection by: [ :each |
			    self maskByteCountOf: each ])).
		  (#sourcePixels -> sources offsets) }
]

{ #category : 'accessing' }
VGTiledFillEncoding >> paints [
	^ buffers paints
]

{ #category : 'printing' }
VGTiledFillEncoding >> printOn: aStream [
	aStream
		nextPutAll: self class name;
		nextPut: $(;
		print: self entryCount;
		nextPutAll: ' entries, ';
		print: self edgeCount;
		nextPutAll: ' edges, ';
		print: self touchedTileCount;
		nextPutAll: ' tiles)'
]

{ #category : 'accessing' }
VGTiledFillEncoding >> refShapes [
	^ buffers refShapes
]

{ #category : 'tiles' }
VGTiledFillEncoding >> rowOfTileAt: anIndex [
	^ decoder rowOfTileAt: anIndex
]

{ #category : 'private' }
VGTiledFillEncoding >> setBinning: aBinning [
	"Read the frame the binning holds: every entry as the fill it is drawn as, which for a blit
	 is a fill of its own narrowed clip carrying the alpha of its mask, so the buffers describe
	 one kind of entry and the kernel reads one kind; the bands those fills fall in; the sources
	 they paint out of; where each of them lands in the buffers; and the buffers themselves.
	 The entries are the binning's own copy of the display list, so nothing here reads a frame
	 that has already drained. Writing them out is writeBuffersOf:fills:offsets:.
	 Each step is one phase of VGTiledFillEncoding class >> stageNames, timed where a caller
	 asked for the phases and free where it did not."

	| entries offsets |
	grid := aBinning grid.
	entries := self timeStage: #entriesAsFills during: [
		           aBinning entries collect: [ :each | each asTiledFill ] ].
	bands := self timeStage: #bands during: [
		         VGTiledFillBands binning: aBinning fills: entries ].
	sources := self timeStage: #sources during: [
		           VGTiledFillSources of: entries ].
	offsets := self timeStage: #offsets during: [ self offsetsOf: entries ].
	self timeStage: #allocate during: [
		self allocateBuffersFor: entries offsets: offsets ].
	self writeBuffersOf: aBinning fills: entries offsets: offsets
]

{ #category : 'writing' }
VGTiledFillEncoding >> shapeCountOf: anEntry [
	^ (VGTiledFillBands shapesOf: anEntry) size
]

{ #category : 'accessing' }
VGTiledFillEncoding >> shapes [
	^ buffers shapes
]

{ #category : 'accessing' }
VGTiledFillEncoding >> sourcePixels [
	^ buffers sourcePixels
]

{ #category : 'accessing' }
VGTiledFillEncoding >> stopCount [
	^ buffers stops size / VGTiledFillLayout stopFloats
]

{ #category : 'initialization' }
VGTiledFillEncoding >> stopCountOf: anEntry [
	"The stops of a fill''s paint, which a paint that is not a gradient has none of."

	^ anEntry paint hasStops
		  ifTrue: [ anEntry paint stops size ]
		  ifFalse: [ 0 ]
]

{ #category : 'accessing' }
VGTiledFillEncoding >> stops [
	^ buffers stops
]

{ #category : 'accessing' }
VGTiledFillEncoding >> targetByteCount [
	"The bytes the destination pixels of this frame hold: my extent in the format my kernel
	 writes. A caller that allocates them asks me rather than multiplying it out itself, which
	 is how the format stays one decision."

	^ grid extent x * grid extent y * self class targetFormat bytesPerPixel
]

{ #category : 'accessing' }
VGTiledFillEncoding >> tileTable [
	^ buffers tileTable
]

{ #category : 'tiles' }
VGTiledFillEncoding >> tileTableRows [
	^ decoder tileTableRows
]

{ #category : 'writing' }
VGTiledFillEncoding >> totalEdgeCountOf: anEntry [
	"The edges of every shape of an entry, which is the room its run of the edge buffer takes.
	 The edges of the fill come first, so the offset of the entry is the offset of its fill too."

	^ (VGTiledFillBands shapesOf: anEntry) inject: 0 into: [ :total :shape |
		  total + (shape segments size / VGTiledFillLayout edgeFloats) ]
]

{ #category : 'tiles' }
VGTiledFillEncoding >> touchedTileCount [
	^ decoder touchedTileCount
]

{ #category : 'tiles' }
VGTiledFillEncoding >> touchedTileIndexes [
	^ decoder touchedTileIndexes
]

{ #category : 'testing' }
VGTiledFillEncoding >> touchesNoTile [
	"Nothing of this frame lands in any tile, so there is nothing for a kernel to run over and
	 nothing for a copy to move. A dispatch asks me instead of comparing my count to zero in
	 each of the places it decides that."

	^ self touchedTileCount = 0
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeBandBlocksAt: aDictionary [
	"The band blocks: one block of shape records for every row of tiles an entry reaches, each
	 record naming only the edges of that shape which reach the rows of that row, and those
	 edges copied after the whole shapes in the edge buffer. An edge lying in two rows of tiles
	 is written in both of them, which is what buys the kernel a short run: an edge whose own
	 rows miss the rows of a tile cannot cross a sub-row of it, so a tile reading its own row
	 reads fewer edges for the same coverage. The blocks are written in the order
	 VGTiledFillBands lays them out, so a reference finds one by arithmetic and not by a search."

	| record cursor edges floats |
	record := (aDictionary at: #shapes) last.
	cursor := (aDictionary at: #edges) last.
	edges := buffers edges.
	floats := VGTiledFillLayout edgeFloats.
	bands blocksDo: [ :index :row |
		(bands shapesOfEntry: index) withIndexDo: [ :shape :ordinal |
			| indexes segments |
			indexes := bands
				           edgeIndexesOfEntry: index
				           shape: ordinal
				           inRow: row.
			segments := shape segments.
			self
				writeShapeRecordAt: record
				for: shape
				edgeOffset: cursor
				count: indexes size.
			indexes do: [ :offset |
				1 to: floats do: [ :each |
					edges
						at: cursor * floats + each
						put: (segments at: offset + each - 1) ].
				cursor := cursor + 1 ].
			record := record + 1 ] ]
]

{ #category : 'private' }
VGTiledFillEncoding >> writeBuffersOf: aBinning fills: aCollection offsets: anOffsetTable [
	"Write the frame out: a header, a clip rectangle, a mask rectangle, a paint block, a run of
	 shapes, a run of edges, a run of stops and a run of mask bytes for every fill, then the
	 pixels of every source the frame paints out of, then the blocks of shape records its rows
	 of tiles read, then the table of the tiles it touches and the references into it. The tiles
	 are written from the binning itself, which knows the entries it binned and not the fills
	 they became.
	 Each step is one phase of VGTiledFillEncoding class >> stageNames. The source pixel buffer
	 is fetched before its phase rather than inside it, because a buffer is never fetched inside
	 a block here: see
	 VGTiledFillTest >> testEveryBufferAnEncodingWritesIsFetchedOnceAndNotOncePerElement."

	| pixels |
	self timeStage: #writeEntries during: [
		aCollection withIndexDo: [ :each :index |
			self writeEntry: each at: index offsets: anOffsetTable ] ].
	pixels := buffers sourcePixels.
	self timeStage: #writeSourcePixels during: [ sources writeInto: pixels ].
	self timeStage: #writeBandBlocks during: [
		self writeBandBlocksAt: anOffsetTable ].
	self timeStage: #writeTiles during: [ self writeTilesOf: aBinning ]
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeClipOf: anEntry at: anIndex [
	"The clip of a fill in this subset is a rectangle, so its four sides are all of it."

	| base bounds clips |
	base := (anIndex - 1) * VGTiledFillLayout clipFloats.
	bounds := anEntry clip bounds.
	clips := buffers clips.
	clips at: base + VGTiledFillLayout clipLeftField put: bounds left.
	clips at: base + VGTiledFillLayout clipTopField put: bounds top.
	clips at: base + VGTiledFillLayout clipRightField put: bounds right.
	clips at: base + VGTiledFillLayout clipBottomField put: bounds bottom
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeEdgesOf: anEntry at: anOffset [
	"The coordinates of every shape of the entry, the fill first and the shapes of its clip
	 after it, each shape as its scanner holds them and in that order, narrowed to single floats
	 by the buffer itself.
	 The buffer is fetched once, before the loop: a buffer is held under the name the kernel
	 binds it by, so each fetch is a lookup in a dictionary, and the reference frame writes a
	 hundred thousand floats here."

	| cursor edges |
	cursor := anOffset * VGTiledFillLayout edgeFloats.
	edges := buffers edges.
	(VGTiledFillBands shapesOf: anEntry) do: [ :shape |
		| coordinates |
		coordinates := shape segments.
		1 to: coordinates size do: [ :offset |
			edges at: cursor + offset put: (coordinates at: offset) ].
		cursor := cursor + coordinates size ]
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeEntry: anEntry at: anIndex offsets: aDictionary [
	"One entry into every buffer that holds a part of it, at the offsets the frame gave it. The
	 pixels of its source are not among them: they are written in one pass of their own, because
	 the runs are the frame's and not the entry's."

	| edgeOffset |
	edgeOffset := (aDictionary at: #edges) at: anIndex.
	self
		writeHeaderOf: anEntry
		at: anIndex
		stopOffset: ((aDictionary at: #stops) at: anIndex)
		pixelOffset: ((aDictionary at: #sourcePixels) at: anIndex).
	self
		writeShapesOf: anEntry
		at: anIndex
		shapeOffset: ((aDictionary at: #shapes) at: anIndex)
		edgeOffset: edgeOffset.
	self writeClipOf: anEntry at: anIndex.
	self writeEdgesOf: anEntry at: edgeOffset.
	self writePaintOf: anEntry at: anIndex stopOffset: ((aDictionary at: #stops) at: anIndex).
	self
		writeMaskOf: anEntry
		at: anIndex
		offset: ((aDictionary at: #maskBytes) at: anIndex)
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeHeaderOf: anEntry at: anIndex stopOffset: aStopOffset pixelOffset: aPixelOffset [
	"What a kernel needs of one entry and nothing more. What a shape of the entry is read under
	 is not here: the fill and every shape of its clip carry their own record, and the header
	 says only where the run of them starts. A solid paint is sampled at the origin, because it
	 answers the same pixel everywhere and a pixel is less to read than a block; any other paint
	 is read from its block, and the tag says which."

	| base format headers |
	base := (anIndex - 1) * VGTiledFillLayout entryHeaderWords.
	format := self class targetFormat.
	headers := buffers headers.
	headers
		at: base + VGTiledFillLayout sourcePixelField
		put: (anEntry paint isSolid
				 ifTrue: [ anEntry paint pixelIn: format atX: 0 y: 0 ]
				 ifFalse: [ 0 ]).
	headers
		at: base + VGTiledFillLayout operatorField
		put: (self class codeForOperator: anEntry operator).
	headers
		at: base + VGTiledFillLayout alphaByteField
		put: (format shortByteOf: anEntry segments alpha).
	headers
		at: base + VGTiledFillLayout paintTagField
		put: anEntry paint class paintTag.
	headers at: base + VGTiledFillLayout paintBlockOffsetField put: anIndex - 1.
	headers at: base + VGTiledFillLayout stopOffsetField put: aStopOffset.
	headers
		at: base + VGTiledFillLayout stopCountField
		put: (self stopCountOf: anEntry).
	headers at: base + VGTiledFillLayout pixelOffsetField put: aPixelOffset
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeMaskBytes: aByteArray at: anOffset [
	"The alpha bytes of one mask into the buffer of words the kernel reads. The byte at position
	 p sits in the word p divided by the bytes a word holds, at the shift the remainder names,
	 which is the little-endian order the device reads that same word in. Each byte is written
	 once into a buffer that starts at zero, so a sum writes it."

	| perWord words |
	perWord := VGTiledFillLayout maskBytesPerWord.
	words := buffers maskBytes.
	1 to: aByteArray size do: [ :index |
		| position word |
		position := anOffset + index - 1.
		word := position // perWord + 1.
		words
			at: word
			put: (words at: word) + ((aByteArray at: index) bitShift:
					 position \\ perWord * VGTiledFillLayout maskByteBits) ]
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeMaskOf: anEntry at: anIndex offset: anOffset [
	"The rectangle of an entry's mask and the run of alpha bytes inside it. A mask rectangle is
	 laid out as a clip rectangle - four sides in the order left, top, right, bottom - so the
	 field constants of a clip name its fields too. An entry with no mask writes the empty
	 rectangle and no byte at all: the kernel tests a pixel against the rectangle and answers
	 full alpha outside it, and scaling a byte by full alpha leaves it as it was, so nothing else
	 has to mark the difference."

	| base rectangle rects |
	base := (anIndex - 1) * VGTiledFillLayout clipFloats.
	rectangle := anEntry tiledMaskRectangle.
	rects := buffers maskRects.
	rects at: base + VGTiledFillLayout clipLeftField put: rectangle left.
	rects at: base + VGTiledFillLayout clipTopField put: rectangle top.
	rects at: base + VGTiledFillLayout clipRightField put: rectangle right.
	rects at: base + VGTiledFillLayout clipBottomField put: rectangle bottom.
	buffers headers
		at: (anIndex - 1) * VGTiledFillLayout entryHeaderWords
			+ VGTiledFillLayout maskOffsetField
		put: anOffset.
	self writeMaskBytes: anEntry tiledMaskBytes at: anOffset
]

{ #category : 'writing' }
VGTiledFillEncoding >> writePaintOf: anEntry at: anIndex stopOffset: aStopOffset [
	"The coefficient block of the fill's paint as the paint itself holds it, and its stops
	 beside it. The block is already a run of single floats, so it travels unchanged; a stop
	 carries its offset along the ramp and then its four unpremultiplied channels, which is how
	 the stop list keeps a colour and what an interpolation in the kernel needs."

	| base paint paints stops |
	base := (anIndex - 1) * VGTiledFillLayout paintBlockFloats.
	paint := anEntry paint.
	paints := buffers paints.
	1 to: VGTiledFillLayout paintBlockFloats do: [ :field |
		paints at: base + field put: (paint coefficients at: field) ].
	paint hasStops ifFalse: [ ^ self ].
	stops := buffers stops.
	paint stops withIndexDo: [ :stop :index |
		| stopBase |
		stopBase := (aStopOffset + index - 1) * VGTiledFillLayout stopFloats.
		stops at: stopBase + VGTiledFillLayout stopPositionField put: stop key.
		VGTiledFillLayout stopChannelFields doWithIndex: [ :field :channel |
			stops at: stopBase + field put: (stop value at: channel) ] ]
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeShapeRecordAt: aRecord for: aShape edgeOffset: anEdgeOffset count: aCount [
	"One shape record: where its edges start, how many of them there are, the fill rule it is
	 read under and whether it is aliased. A whole shape and a shape narrowed to one row of
	 tiles are written by the same method, because the kernel reads one kind of record and the
	 count is the only thing that differs."

	| base shapes |
	base := aRecord * VGTiledFillLayout shapeRecordWords.
	shapes := buffers shapes.
	shapes at: base + VGTiledFillLayout shapeEdgeOffsetField put: anEdgeOffset.
	shapes at: base + VGTiledFillLayout shapeEdgeCountField put: aCount.
	shapes
		at: base + VGTiledFillLayout shapeFillRuleField
		put: (self class codeForFillRule: aShape fillRule).
	shapes
		at: base + VGTiledFillLayout shapeAliasedField
		put: (self class flagForAliased: aShape isAliased)
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeShapesOf: anEntry at: anIndex shapeOffset: aShapeOffset edgeOffset: anEdgeOffset [
	"The whole-shape run of one entry and the two header fields that find it. The kernel does
	 not read this run — a reference names a block of the entry's own row of tiles instead — but
	 a backend replaying a frame off the buffers alone reads the whole of every shape, and so
	 does the decoder, so it is written and it is where the edges of the entry lie."

	| base cursor headers |
	base := (anIndex - 1) * VGTiledFillLayout entryHeaderWords.
	headers := buffers headers.
	headers at: base + VGTiledFillLayout shapeOffsetField put: aShapeOffset.
	headers
		at: base + VGTiledFillLayout shapeCountField
		put: (self shapeCountOf: anEntry).
	cursor := anEdgeOffset.
	(VGTiledFillBands shapesOf: anEntry) withIndexDo: [ :shape :ordinal |
		| count |
		count := shape segments size / VGTiledFillLayout edgeFloats.
		self
			writeShapeRecordAt: aShapeOffset + ordinal - 1
			for: shape
			edgeOffset: cursor
			count: count.
		cursor := cursor + count ]
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeTileRecordAt: aRow tile: aTileIndex offset: anOffset count: aCount [
	"Where the tile is and which references belong to it. The corner is in whole pixels, which
	 is what a workgroup adds its own invocation to."

	| base bounds table |
	base := (aRow - 1) * VGTiledFillLayout tileRecordWords.
	bounds := grid boundsOfTileAt: aTileIndex.
	table := buffers tileTable.
	table at: base + VGTiledFillLayout tileIndexField put: aTileIndex.
	table at: base + VGTiledFillLayout tileLeftField put: bounds left.
	table at: base + VGTiledFillLayout tileTopField put: bounds top.
	table at: base + VGTiledFillLayout referenceOffsetField put: anOffset.
	table at: base + VGTiledFillLayout referenceCountField put: aCount
]

{ #category : 'writing' }
VGTiledFillEncoding >> writeTilesOf: aBinning [
	"One record a touched tile, in tile order so that a row can be found by a halving search,
	 and the references of a tile in the order the entries were drawn, because compositing is
	 not commutative. A reference also carries the mark the binning made of the pair: the entry
	 covers the whole of this tile, so the kernel takes the coverage as one there. Beside each
	 reference goes the block of shape records that tile is to read for that entry, which is the
	 block of the row of tiles the tile lies in.
	 The binning answers its tiles in tile order and names each entry by its ordinal, with the
	 mark beside it, so nothing is sorted here, no entry is looked up in a dictionary of
	 identities, and the mark is not asked for a second time."

	| indexes offset entryRefs refShapes |
	indexes := aBinning touchedTileIndexes.
	buffers allocateForTiles: indexes size references: aBinning binnedEntryCount.
	entryRefs := buffers entryRefs.
	refShapes := buffers refShapes.
	offset := 0.
	indexes withIndexDo: [ :tileIndex :row |
		self
			writeTileRecordAt: row
			tile: tileIndex
			offset: offset
			count: (aBinning referenceCountOfTileAt: tileIndex).
		aBinning referencesOfTileAt: tileIndex do: [ :ordinal :interior |
			offset := offset + 1.
			entryRefs
				at: offset
				put: (VGTiledFillLayout referenceFor: ordinal interior: interior).
			refShapes
				at: offset
				put: (bands blockOfEntry: ordinal inRowOfTile: tileIndex) ] ]
]
