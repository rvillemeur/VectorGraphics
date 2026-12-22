"
I am one glyph of a VGGlyphSheet: the row its table draws, and the object a reader opens when that row is clicked. I hold my sheet and my glyph index, and I compute nothing until asked.

I answer the facts of my glyph — the code points that reach it, the characters those are, its advance, bounds, contours and points, and whether it inks anything — by asking the sheet for the character map it owns and the face for the outline it parsed.

My Picture tab draws the glyph large over the five lines it is measured against: the em square it was designed in, the ascent and the descent the face reserves for a line of text, the baseline it stands on, and the advance the next glyph starts at. Each line carries its own figure in font units, set in the face itself and in the colour of the line it names, so the picture is read without the Detail tab. A face that holds no glyph for a character of a label — a symbol or an icon font — has that guide drawn bare rather than labelled with empty boxes. The labels sit in a gutter the glyph never reaches, which is why my box is wider than it is tall.

My Detail tab states the same numbers, together with the family name, the style name and the units per em of the face, so that a row opened away from its sheet still says which font it is a glyph of.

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
	"The Picture tab's box. It is wider than it is tall because the labels of the vertical
	 metrics are set in a gutter to the left of the glyph, where they cross nothing."

	^ 360 @ 300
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

{ #category : 'picture - colours' }
VGGlyphSheetRow >> advanceColor [
	"Orange for the column the next glyph of a line starts at."

	^ Color r: 0.9 g: 0.5 b: 0.4
]

{ #category : 'picture - labels' }
VGGlyphSheetRow >> advanceLabel [
	"Where the next glyph of a line starts, measured from this glyph's origin."

	^ 'advance ' , self advance printString
]

{ #category : 'picture - labels' }
VGGlyphSheetRow >> ascentLabel [
	"How far above the baseline the face asks a line of text to reserve."

	^ 'ascent ' , self face ascent printString
]

{ #category : 'picture - colours' }
VGGlyphSheetRow >> baselineColor [
	"Blue for the line the glyph stands on."

	^ Color r: 0.4 g: 0.6 b: 0.9
]

{ #category : 'picture - labels' }
VGGlyphSheetRow >> baselineLabel [
	"The line the glyph stands on. It is the origin, so its figure is always zero, and it is
	 printed all the same: a reader who sees four figures and one bare line asks what the bare
	 line measures."

	^ 'baseline 0'
]

{ #category : 'picture - geometry' }
VGGlyphSheetRow >> baselineRow [
	"The pixel row the glyph stands on."

	^ self pictureYOfUnits: 0
]

{ #category : 'picture - labels' }
VGGlyphSheetRow >> canDrawLabel: aString [
	"The labels are set in the face the picture is of, which is the honest thing to draw them
	 with and costs nothing extra. A face that holds no digits — a symbol or an icon font —
	 answers glyph zero for them, which draws a row of empty boxes, so such a label is left out
	 and the guide is drawn bare."

	^ aString allSatisfy: [ :character |
		  (self face glyphIndexForCodePoint: character codePoint) > 0 ]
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

{ #category : 'picture - labels' }
VGGlyphSheetRow >> descentLabel [
	"How far below the baseline the face asks a line of text to reserve. It is negative, because
	 font units grow upwards from the baseline."

	^ 'descent ' , self face descent printString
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

{ #category : 'picture - drawing' }
VGGlyphSheetRow >> draw: aString at: aPoint on: aContext [
	"Set one label, in the colour the guide it names was drawn in. The context keeps that colour
	 from the guide's own stroke, so the label and its line always match."

	(self canDrawLabel: aString) ifFalse: [ ^ self ].
	aContext
		scaledFont: self labelScaledFont;
		moveTo: aPoint;
		showText: aString
]

{ #category : 'picture - drawing' }
VGGlyphSheetRow >> drawAdvanceOn: aContext [
	"The column the next glyph of a line starts at, with its label at the top beside the line."

	| column |
	column := self columnOfTheAdvance + 0.5.
	aContext
		sourceColor: self advanceColor;
		moveTo: column @ 0;
		lineTo: column @ self pictureExtent y;
		stroke.
	self
		draw: self advanceLabel
		at: column + 4 @ (self pictureInsetTopLeft y - 10)
		on: aContext
]

{ #category : 'picture - drawing' }
VGGlyphSheetRow >> drawBaselineOn: aContext [
	"The line the glyph stands on, drawn solid across the picture, with its label in the left
	 gutter just above it."

	| row |
	row := self baselineRow + 0.5.
	aContext
		sourceColor: self baselineColor;
		moveTo: 0 @ row;
		lineTo: self pictureExtent x @ row;
		stroke.
	self draw: self baselineLabel at: 4 @ (row - 5) on: aContext
]

{ #category : 'picture - drawing' }
VGGlyphSheetRow >> drawEmBoxOn: aContext [
	"The square the glyph was designed in, standing on the baseline, with its label beside the
	 top right corner where no other label can reach it."

	| top width |
	top := self pictureYOfUnits: self face unitsPerEm.
	width := self face unitsPerEm * self unitsToPixels.
	aContext
		sourceColor: self emBoxColor;
		rectangleX: self pictureOrigin x + 0.5
		y: top + 0.5
		width: width
		height: self baselineRow - top;
		stroke.
	self
		draw: self emLabel
		at: self pictureOrigin x + width + 5 @ (top + 11)
		on: aContext
]

{ #category : 'picture - drawing' }
VGGlyphSheetRow >> drawGuidesOn: aContext [
	"The five lines the glyph is measured against, drawn under it so that the glyph stays
	 readable: the em square, the ascent, the descent, the baseline and the advance. Each one
	 sets its own label in its own colour."

	aContext strokeSize: 1.
	self drawEmBoxOn: aContext.
	self
		drawVerticalMetric: self face ascent
		labelled: self ascentLabel
		labelOffset: 12
		on: aContext.
	self
		drawVerticalMetric: self face descent
		labelled: self descentLabel
		labelOffset: 13
		on: aContext.
	self drawBaselineOn: aContext.
	self drawAdvanceOn: aContext
]

{ #category : 'picture - drawing' }
VGGlyphSheetRow >> drawVerticalMetric: anInteger labelled: aString labelOffset: aNumber on: aContext [
	"One of the face's two vertical metrics, dashed across the whole picture so that it reads as
	 a figure of the face and not as part of the glyph. The offset puts the label clear of the
	 lines it would otherwise touch: the ascent runs within three pixels of the em square's top
	 edge, so its label is set below it."

	| row |
	row := (self pictureYOfUnits: anInteger) + 0.5.
	aContext
		sourceColor: self verticalMetricColor;
		strokeDashPattern: #( 5 4 ) offset: 0;
		moveTo: 0 @ row;
		lineTo: self pictureExtent x @ row;
		stroke;
		strokeDashPattern: #(  ) offset: 0.
	self draw: aString at: 4 @ (row + aNumber) on: aContext
]

{ #category : 'picture - colours' }
VGGlyphSheetRow >> emBoxColor [
	"Grey, because the em square is the frame the rest is read in and not a figure of its own."

	^ Color gray: 0.8
]

{ #category : 'picture - labels' }
VGGlyphSheetRow >> emLabel [
	"The square the glyph was designed in, which is the unit every other figure is read against."

	^ 'em ' , self face unitsPerEm printString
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

{ #category : 'picture - labels' }
VGGlyphSheetRow >> guideLabels [
	"The five labels the picture draws, from the top of the em square down to the baseline, and
	 then the advance. Each guide draws its own label, and this answers them in one place so that
	 a reader of the code sees what the picture says."

	^ { self emLabel. self ascentLabel. self baselineLabel. self descentLabel.
	  self advanceLabel }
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

{ #category : 'picture - labels' }
VGGlyphSheetRow >> labelPixelSize [
	"The size the labels are set at. Small enough to sit in the gutter, large enough to read."

	^ 11
]

{ #category : 'picture - labels' }
VGGlyphSheetRow >> labelScaledFont [
	"The face itself, scaled down to label size. The picture is then drawn by this rasteriser
	 alone, glyph and labels, which is what the project exists to do."

	^ VGScaledFont
		  fontFace: self face
		  fontMatrix:
		  (VGCairoMatrix newScalingByX: self labelPixelSize y: self labelPixelSize)
		  userToDeviceMatrix: VGCairoMatrix newIdentity
		  options: VGFontOptions new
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

{ #category : 'picture - geometry' }
VGGlyphSheetRow >> pictureInsetBottomRight [
	"The gutter below and to the right of the em square: the descent label is set below the
	 square, and the em label beside its top right corner."

	^ 52 @ 30
]

{ #category : 'picture - geometry' }
VGGlyphSheetRow >> pictureInsetTopLeft [
	"The gutter above and to the left of the em square. The left one holds the labels of the
	 ascent, the baseline and the descent, so it is wide enough for the longest of them."

	^ 84 @ 26
]

{ #category : 'picture - geometry' }
VGGlyphSheetRow >> pictureOrigin [
	"Where the glyph's own origin sits in the picture: at the left gutter, and low enough for
	 the whole ascent to stand above it."

	^ self pictureInsetTopLeft x
	  @ (self pictureInsetTopLeft y + (self face ascent * self unitsToPixels))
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

{ #category : 'picture - geometry' }
VGGlyphSheetRow >> pictureSize [
	"The pixel size the glyph is drawn at: the largest that puts the whole em square inside the
	 picture's gutters, and the whole ascent to descent band inside them too."

	| usable |
	usable := self pictureExtent - self pictureInsetTopLeft
	          - self pictureInsetBottomRight.
	^ (usable y * self face unitsPerEm / (self face ascent - self face descent))
		  min: usable x
]

{ #category : 'picture - geometry' }
VGGlyphSheetRow >> pictureYOfUnits: anInteger [
	"The pixel row a height in font units falls on. Font units grow upwards from the baseline and
	 pixel rows downwards from the top, which is the one sign change of this tab."

	^ (self pictureOrigin y - (anInteger * self unitsToPixels)) rounded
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

{ #category : 'picture - colours' }
VGGlyphSheetRow >> verticalMetricColor [
	"One colour for the ascent and the descent, because they are one fact of the face read twice:
	 how much room a line of text reserves above and below the baseline."

	^ Color r: 0.55 g: 0.45 b: 0.75
]
