"
I am one glyph of a VGGlyphSheet: the row its table draws, and the object a reader opens when that row is clicked. I hold my sheet and my glyph index, and I compute nothing until asked.

I answer the facts of my glyph — the code points that reach it, the characters those are, its advance, bounds, contours and points, and whether it inks anything — by asking the sheet for the character map it owns and the face for the outline it parsed.

My Picture tab draws the glyph large over the three lines it is measured against: the em box it was designed in, the baseline it stands on, and the advance the next glyph starts at. My Detail tab states those numbers, together with the family name, the style name and the units per em of the face, so that a row opened away from its sheet still says which font it is a glyph of.

My thumbnail in the sheet's table is drawn by the sheet, which owns the box and the font scaled into it, so that every cell shares one baseline.
"
Class {
	#name : 'VGGlyphSheetRow',
	#superclass : 'Object',
	#instVars : [
		'sheet',
		'glyphIndex'
	],
	#category : 'VectorGraphics-Canvas-Inventory',
	#package : 'VectorGraphics-Canvas',
	#tag : 'Inventory'
}

{ #category : 'accessing' }
VGGlyphSheetRow class >> defaultPictureExtent [
	"The box the Picture tab draws into. Square, so a wide glyph and a tall one are shown at the
	 same scale."

	^ 256 @ 256
]

{ #category : 'instance creation' }
VGGlyphSheetRow class >> sheet: aGlyphSheet glyphIndex: anInteger [
	"One glyph of that sheet: the row the sheet's table draws and the object a reader opens."

	^ self new
		  setSheet: aGlyphSheet glyphIndex: anInteger;
		  yourself
]

{ #category : 'accessing' }
VGGlyphSheetRow >> advance [
	"How far the pen moves after this glyph, in font units."

	^ self outline advance
]

{ #category : 'drawing' }
VGGlyphSheetRow >> cellForm [
	"The thumbnail this glyph shows in the sheet's table: drawn by the sheet, which owns the box
	 and the font scaled into it, so every cell shares one baseline."

	^ self sheet formOfGlyphAt: self glyphIndex
]

{ #category : 'accessing' }
VGGlyphSheetRow >> characters [
	"The characters of this glyph's code points, as a string, and empty when none reaches it."

	^ String withAll: (self codePoints collect: [ :each | Character codePoint: each ])
]

{ #category : 'accessing' }
VGGlyphSheetRow >> codePointLabel [
	"The code points that reach this glyph, labelled and separated by a space, and the empty string
	 when none reaches it. The labelling is the character map's own, reached through the map this
	 face read rather than by naming its class, because this package may not name
	 VectorGraphics-TrueType."

	| labelling |
	labelling := self face characterMap class.
	^ (self codePoints collect: [ :each | labelling codePointLabelOf: each ])
		  joinUsing: ' '
]

{ #category : 'accessing' }
VGGlyphSheetRow >> codePoints [
	"The code points that reach this glyph, and none when the character map reaches it by no code
	 point. The sheet owns the map, which it builds once for all its rows."

	^ self sheet codePointsAt: self glyphIndex
]

{ #category : 'drawing' }
VGGlyphSheetRow >> columnOfTheAdvance [
	"The pixel column the advance line stands in, counted from the left of the picture."

	^ (self pictureOrigin x + (self advance * self unitsToPixels)) rounded
]

{ #category : 'accessing' }
VGGlyphSheetRow >> detailRows [
	"What this glyph is, one association a row: its own facts from the outline the face parsed,
	 then the face it is a glyph of, so a row opened away from its sheet still says which font
	 these numbers belong to and at what scale they are read."

	^ { ('Glyph index' -> self glyphIndex).
	  ('Code points' -> self codePointLabel).
	  ('Characters' -> self characters).
	  ('Advance in font units' -> self advance).
	  ('Bounds in font units' -> self outline boundsRectangle).
	  ('Contours' -> self outline contours size).
	  ('Points' -> self pointCount).
	  ('Inks anything' -> self inksAnything).
	  ('Family name' -> self face familyName).
	  ('Style name' -> self face styleName).
	  ('Units per em' -> self face unitsPerEm) }
]

{ #category : 'drawing' }
VGGlyphSheetRow >> drawGuidesOn: aContext [
	"The three lines this glyph is measured against: the em box it is designed in, the baseline it
	 stands on, and the advance the next glyph starts at. They are drawn before the glyph, so the
	 glyph is read over them."

	| origin em |
	origin := self pictureOrigin.
	em := self face unitsPerEm * self unitsToPixels.
	aContext strokeSize: 1.
	aContext
		sourceColor: (Color gray: 0.8);
		rectangleX: origin x y: origin y - em width: em height: em;
		stroke.
	aContext
		sourceColor: (Color r: 0.4 g: 0.6 b: 0.9);
		moveTo: 0 @ origin y;
		lineTo: self pictureExtent x @ origin y;
		stroke.
	aContext
		sourceColor: (Color r: 0.9 g: 0.5 b: 0.4);
		moveTo: self columnOfTheAdvance @ 0;
		lineTo: self columnOfTheAdvance @ self pictureExtent y;
		stroke
]

{ #category : 'accessing' }
VGGlyphSheetRow >> face [
	"The face this glyph belongs to."

	^ self sheet face
]

{ #category : 'accessing' }
VGGlyphSheetRow >> glyphIndex [
	^ glyphIndex
]

{ #category : 'accessing' }
VGGlyphSheetRow >> inksAnything [
	"Whether this glyph has an outline at all. A space has none, and its cell is white."

	^ self outline isEmpty not
]

{ #category : 'inspector' }
VGGlyphSheetRow >> inspectorDetail: aBuilder [
	<inspectorPresentationOrder: 11 title: 'Detail'>
	"What this glyph is, as #detailRows states it."

	^ aBuilder newTable
		  items: self detailRows;
		  addColumn: ((SpStringTableColumn
				    title: 'What'
				    evaluated: [ :each | each key ]) width: 200);
		  addColumn: (SpStringTableColumn
				   title: 'Value'
				   evaluated: [ :each | each value printString ]);
		  yourself
]

{ #category : 'inspector' }
VGGlyphSheetRow >> inspectorDetailContext: aContext [
	aContext active: (self sheet notNil and: [ self glyphIndex notNil ])
]

{ #category : 'inspector' }
VGGlyphSheetRow >> inspectorPicture: aBuilder [
	<inspectorPresentationOrder: 10 title: 'Picture'>
	"The glyph large, over the guides #drawGuidesOn: draws."

	^ aBuilder newImage
		  image: self pictureForm;
		  yourself
]

{ #category : 'inspector' }
VGGlyphSheetRow >> inspectorPictureContext: aContext [
	aContext active: (self sheet notNil and: [ self face notNil ])
]

{ #category : 'accessing' }
VGGlyphSheetRow >> outline [
	"What the face holds for this glyph: its advance, its bounds and its contours."

	^ self face outlineOfGlyphAt: self glyphIndex
]

{ #category : 'drawing' }
VGGlyphSheetRow >> pictureExtent [
	^ self class defaultPictureExtent
]

{ #category : 'drawing' }
VGGlyphSheetRow >> pictureForm [
	"The glyph large, black over its guides. A glyph that inks nothing still answers the guides,
	 so a reader sees that a space is a space and not a drawing that failed."

	| surface context |
	surface := VGCairoImageSurface
		           extent: self pictureExtent
		           format: VGCairoSurfaceFormat argb32.
	context := surface newContext.
	context
		sourceColor: Color white;
		paint.
	self drawGuidesOn: context.
	context
		scaledFont: self pictureScaledFont;
		translateBy: self pictureOrigin;
		sourceColor: Color black;
		showGlyphs: { (VGGlyph index: self glyphIndex x: 0 y: 0) }.
	^ surface asForm
]

{ #category : 'drawing' }
VGGlyphSheetRow >> pictureMargin [
	"The room left round the picture for a glyph that overruns its em box, and for the advance
	 line of a glyph wider than one em."

	^ 32
]

{ #category : 'drawing' }
VGGlyphSheetRow >> pictureOrigin [
	"Where the pen stands in the Picture tab: the left margin, and the baseline the ascent falls
	 from."

	^ self pictureMargin
	  @ (self pictureMargin + (self face ascent * self unitsToPixels))
]

{ #category : 'drawing' }
VGGlyphSheetRow >> pictureScaledFont [
	"The face scaled to the Picture tab's size. It is built on demand and kept by nobody: the tab
	 is opened on one glyph at a time."

	^ VGScaledFont
		  fontFace: self face
		  fontMatrix: (VGCairoMatrix newScalingByX: self pictureSize y: self pictureSize)
		  userToDeviceMatrix: VGCairoMatrix newIdentity
		  options: VGFontOptions new
]

{ #category : 'drawing' }
VGGlyphSheetRow >> pictureSize [
	"The pixel size this glyph is drawn at in the Picture tab: one em across the usable width, or
	 the ascent and the descent together down the usable height, whichever is the smaller."

	| usable |
	usable := self pictureExtent - (2 * self pictureMargin) asPoint.
	^ (usable y * self face unitsPerEm / (self face ascent - self face descent))
		  min: usable x
]

{ #category : 'accessing' }
VGGlyphSheetRow >> pointCount [
	"How many points the contours of this glyph hold together."

	^ self outline contours inject: 0 into: [ :sum :each | sum + each size ]
]

{ #category : 'printing' }
VGGlyphSheetRow >> printOn: aStream [
	"A row prints as the glyph it stands for, so a reader reading a list of them sees characters
	 and not numbers."

	aStream nextPutAll: self class name.
	self sheet ifNil: [ ^ aStream nextPutAll: '(no sheet)' ].
	aStream nextPut: $(; print: self glyphIndex.
	self characters ifNotEmpty: [ :characters |
		aStream nextPutAll: ', '; nextPutAll: characters ].
	aStream nextPut: $)
]

{ #category : 'initialization' }
VGGlyphSheetRow >> setSheet: aGlyphSheet glyphIndex: anInteger [
	sheet := aGlyphSheet.
	glyphIndex := anInteger
]

{ #category : 'accessing' }
VGGlyphSheetRow >> sheet [
	^ sheet
]

{ #category : 'drawing' }
VGGlyphSheetRow >> unitsToPixels [
	"How many pixels one font unit is worth in the Picture tab."

	^ self pictureSize / self face unitsPerEm
]
