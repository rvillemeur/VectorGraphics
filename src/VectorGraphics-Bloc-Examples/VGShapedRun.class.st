"
One string shaped by HarfBuzz through one font of this project's catalogue, at one pixel size,
and drawn by this project's own rasteriser at the places HarfBuzz gave.

I exist because an AeCairoGlyphArray cannot show itself. Each AeCairoGlyph holds three figures —
an identifier, an x and a y — and no font, so a reader who opens a shaped array sees numbers that
mean nothing without the face they came from. I hold the three things a picture needs: the
catalogue entry, the string and the pixel size.

What I do with them: glyphArray shapes once through entry newHbFontScaledTo:, which opens a blob
and builds no AeFTFace; fontFace reads the entry's bytes with this project's TrueType reader;
scaledFont puts that face at my size; and asForm draws the glyphs through VGCairoContext >>
showGlyphs:, the same send the ported Alexandrie experiments use. Two views follow: Picture shows
the word, Glyphs lists each placement and opens the AeCairoGlyph a row is about.

I live in VectorGraphics-Bloc-Examples, beside the example that answers me, because I name the
canvas: an examples package may, and VectorGraphics-Bloc-Text may not, whose group loads the
cairo text route with no part of this project's canvas behind it.

    VGShapedRun
        entry: (TTFontCatalogue new addBytes: AeSourceSansPro_Regular fontContentsData)
        string: 'Pharo'
        pixelSize: 22
"
Class {
	#name : 'VGShapedRun',
	#superclass : 'Object',
	#instVars : [
		'entry',
		'string',
		'pixelSize',
		'glyphArray',
		'fontFace',
		'scaledFont'
	],
	#category : 'VectorGraphics-Bloc-Examples',
	#package : 'VectorGraphics-Bloc-Examples'
}

{ #category : 'instance creation' }
VGShapedRun class >> entry: aCatalogueEntry string: aString pixelSize: aNumber [
	"A run of one string through one catalogue entry at one pixel size. Nothing is shaped and no
	 face is read until the run is asked for its glyphs."

	^ self new
		  setEntry: aCatalogueEntry
		  string: aString
		  pixelSize: aNumber;
		  yourself
]

{ #category : 'drawing' }
VGShapedRun >> asForm [
	"My word drawn: a white sheet, then the glyphs in black at the places HarfBuzz put them,
	 through this project's own surface, context and scaled font. A fresh Form every call, so
	 showing it changes nothing of mine except the atlas my scaled font fills."

	| surface context |
	surface := VGCairoImageSurface
		           extent: self extent
		           format: VGCairoSurfaceFormat argb32.
	context := surface newContext.
	context
		sourceColor: Color white;
		paint.
	context scaledFont: self scaledFont.
	context
		translateBy: 1 @ (self scaledFont fontExtents ascent + 1);
		sourceColor: Color black;
		showGlyphs: self glyphArray.
	^ surface asForm
]

{ #category : 'geometry' }
VGShapedRun >> extent [
	"The picture large enough for the whole run: as wide as the last glyph HarfBuzz placed plus
	 what that glyph advances by horizontally, and as tall as the font's own line, with a margin
	 of one pixel on each side. An empty run still has a picture, two pixels by the line height.
	 The advance is a Point, so only its x counts here."

	| extents width |
	extents := self scaledFont fontExtents.
	width := self glyphArray
		         ifEmpty: [ 0 ]
		         ifNotEmpty: [ :glyphs |
			         glyphs last x
			         + (self scaledFont glyphAdvanceOf: glyphs last index) x ].
	^ (width ceiling + 2) @ (extents height ceiling + 2)
]

{ #category : 'accessing' }
VGShapedRun >> fontFace [
	"My entry's bytes read by this project's own TrueType reader. Kept, because reading a face
	 parses the whole file."

	^ fontFace ifNil: [ fontFace := VGFontFace newForBytes: entry bytes ]
]

{ #category : 'shaping' }
VGShapedRun >> glyphArray [
	"The glyphs HarfBuzz placed for my string, each one an identifier of my entry's face and the
	 place it sits at, in the 26.6 fixed point AeHbBuffer >> cairoGlyphArray reads back. Shaped
	 once and kept, because every view reads it per cell. No AeFTFace is built: the font comes
	 from the entry's bytes through newHbFontScaledTo:."

	^ glyphArray ifNil: [
		  | buffer |
		  buffer := AeHbBuffer new
			            direction: AeHbDirection leftToRight;
			            script: AeHbScript latin;
			            language: AeHbLanguage en;
			            addString: string;
			            yourself.
		  buffer shapeWithFont: (entry newHbFontScaledTo: pixelSize).
		  glyphArray := buffer cairoGlyphArray ]
]

{ #category : 'inspector' }
VGShapedRun >> inspectorGlyphs: aBuilder [
	"One row per glyph HarfBuzz placed: the identifier it gave, where it put it, what the glyph
	 advances by and the box it inks, the last two asked of this project's own scaled font. A row
	 opens the AeCairoGlyph it is about, because the rows are VGInspectorRow. Reading a glyph
	 fills the face's outline memo and the atlas; no view reports either, so opening this one
	 changes nothing a view shows."

	<inspectorPresentationOrder: 11 title: 'Glyphs'>
	^ aBuilder newTable
		  items: self rows;
		  addColumn: ((SpStringTableColumn
				    title: 'Glyph'
				    evaluated: [ :each | each label ]) width: 200);
		  addColumn: (SpStringTableColumn
				   title: 'Position'
				   evaluated: [ :each | each value x printString , ' @ ' , each value y printString ]);
		  addColumn: (SpStringTableColumn
				   title: 'Advance'
				   evaluated: [ :each |
					   (self scaledFont glyphAdvanceOf: each value index) printString ]);
		  addColumn: (SpStringTableColumn
				   title: 'Inked box'
				   evaluated: [ :each |
					   (self scaledFont inkedBoxOfGlyphAt: each value index)
						   ifNil: [ 'inks nothing' ]
						   ifNotNil: [ :box | box printString ] ]);
		  yourself
]

{ #category : 'inspector' }
VGShapedRun >> inspectorGlyphsContext: aContext [
	aContext active: self glyphArray notEmpty
]

{ #category : 'inspector' }
VGShapedRun >> inspectorPicture: aBuilder [
	"The word itself, drawn by this project's own rasteriser at the places HarfBuzz gave. asForm
	 answers a fresh Form every call, so showing the picture cannot change the run."

	<inspectorPresentationOrder: 10 title: 'Picture'>
	^ aBuilder newImage
		  image: self asForm;
		  yourself
]

{ #category : 'inspector' }
VGShapedRun >> inspectorPictureContext: aContext [
	aContext active: self glyphArray notEmpty
]

{ #category : 'printing' }
VGShapedRun >> printOn: aStream [
	"The word, the size and the family, so a list of runs reads without opening one. The family
	 comes from the entry's metadata, which costs no shaping."

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: string;
		nextPutAll: ' at ';
		print: pixelSize;
		nextPutAll: ' px in ';
		nextPutAll: entry familyName;
		nextPut: $)
]

{ #category : 'accessing' }
VGShapedRun >> rows [
	"One VGInspectorRow per placed glyph, the value of each being the glyph itself, so a dive
	 opens the AeCairoGlyph the row is about. The label carries the identifier, because an
	 AeCairoGlyph prints as its structure and not as its number. The rows are collected into an
	 OrderedCollection by hand: an AeCairoGlyphArray answers itself as its own species, and a
	 collect: over it raises 'AeCairoGlyphArray cannot have variable sized instances'."

	| collected |
	collected := OrderedCollection new.
	self glyphArray doWithIndex: [ :each :index |
		collected add: (VGInspectorRow
				 label: 'glyph ' , index printString , ', identifier ' , each index printString
				 value: each) ].
	^ collected asArray
]

{ #category : 'accessing' }
VGShapedRun >> scaledFont [
	"My face at my pixel size, with the rendering choices the ported Alexandrie experiments use.
	 Kept, because its atlas rasterises each glyph once."

	^ scaledFont ifNil: [
		  scaledFont := VGScaledFont
			                fontFace: self fontFace
			                fontMatrix:
			                (VGCairoMatrix newScalingByX: pixelSize y: pixelSize)
			                userToDeviceMatrix: VGCairoMatrix newIdentity
			                options: (VGFontOptions new
					                 antialias: VGCairoAntialias fast;
					                 hintMetrics: VGCairoHintMetrics on;
					                 hintStyle: VGCairoHintStyle slight;
					                 subpixelOrder: VGCairoSubpixelOrder default;
					                 yourself) ]
]

{ #category : 'initialization' }
VGShapedRun >> setEntry: aCatalogueEntry string: aString pixelSize: aNumber [
	entry := aCatalogueEntry.
	string := aString.
	pixelSize := aNumber
]
