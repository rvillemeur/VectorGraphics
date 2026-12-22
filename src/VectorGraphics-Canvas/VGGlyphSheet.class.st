"
I am every graphical face of one font file, drawn and labelled: a sheet a reader opens on a `VGFontFace` to see what the file actually holds.

One row per glyph index, from 0 to `glyphCount - 1`, which is every glyph and not only the ones a code point reaches. A font keeps alternates, ligature parts and `.notdef` that no code point names: 644 of the 1942 glyphs of the embedded Source Sans Pro Regular are of that kind, and 5966 of the 12585 of DroidSansJapanese.ttf. The code points of a row come from the face's own character map read backwards, built once per sheet, so a glyph two code points reach says both.

Every cell is one fixed box, `boxExtent`, and the font is scaled to fit it: the height the face asks for, `ascent - descent`, against the box height less the margins, and the em square against its width, the smaller scale winning. The max advance width is not asked, because one glyph of 2.2 em sets it in Source Sans Pro and fitting it would halve every other glyph of the sheet. A glyph wider than the em square is clipped by the box, and its row states the advance in font units, so the reader sees why.

A cell costs about 5 ms: a surface, a white paint, one glyph through this project's own rasteriser, and a `Form` read back. A whole sheet of 1942 glyphs would be ten seconds, so nothing draws a whole sheet. The Glyphs tab is a table whose picture column is an `SpImageTableColumn`, and a column block runs only for a row the table draws, which is why a font of twelve thousand glyphs opens at once and the cells are rasterised as the reader scrolls.

I live in `VectorGraphics-Canvas` rather than beside the face, because drawing a cell names `VGCairoImageSurface` and `VectorGraphics-Canvas-Fonts` is a leaf that may name nothing of this project but the TrueType reader. The Glyphs tab a reader sees on a face itself is `VGFontFace >> inspectorGlyphs:`, an extension method this package owns, which builds one of me.

```
VGGlyphSheet onDefaultFace inspect.
(VGGlyphSheet onDefaultFace boxExtent: 64 @ 72; yourself) inspect
```
"
Class {
	#name : 'VGGlyphSheet',
	#superclass : 'Object',
	#instVars : [
		'face',
		'boxExtent',
		'codePointsByGlyphIndex',
		'scaledFont'
	],
	#category : 'VectorGraphics-Canvas-Inventory',
	#package : 'VectorGraphics-Canvas',
	#tag : 'Inventory'
}

{ #category : 'accessing' }
VGGlyphSheet class >> defaultBoxExtent [
	"Big enough to read a glyph in a table row, small enough that a row stays a row."

	^ 32 @ 36
]

{ #category : 'instance creation' }
VGGlyphSheet class >> onDefaultFace [
	"A sheet of the face a text verb with no font uses: the family embedded in this image. Reading
	 it parses no file, and it is the same face in every image of this Pharo, which is what makes
	 it the face the tests and the examples read."

	^ self onFace: VGFontFace default
]

{ #category : 'instance creation' }
VGGlyphSheet class >> onFace: aFontFace [
	"A sheet of every glyph of that face, in the default box."

	^ self new
		  face: aFontFace;
		  yourself
]

{ #category : 'accessing' }
VGGlyphSheet >> advanceAt: aGlyphIndex [
	"What the font gives that glyph in font units, read from the outline the face parsed and
	 kept."

	^ (self face outlineOfGlyphAt: aGlyphIndex) advance
]

{ #category : 'accessing' }
VGGlyphSheet >> baselineOffset [
	"Where the baseline sits in the box: the margin plus the face's own ascent at the drawing
	 size, so a glyph with no descender fills the top of the cell and a descender has the room
	 the face asks for."

	^ self margin + (self pixelSize * self face ascent / self face unitsPerEm)
]

{ #category : 'accessing' }
VGGlyphSheet >> boxExtent [
	"The cell every glyph is drawn into, the same for every row and every font. A glyph wider
	 than the em square is clipped by it, which is the price of one size for all rows."

	^ boxExtent ifNil: [ boxExtent := self class defaultBoxExtent ]
]

{ #category : 'accessing' }
VGGlyphSheet >> boxExtent: aPoint [
	"A new cell for every row. The scaled font goes with the old box, because the size the font is
	 drawn at is the box fitted to the face."

	boxExtent := aPoint.
	scaledFont := nil
]

{ #category : 'accessing' }
VGGlyphSheet >> charactersAt: aGlyphIndex [
	"The characters of the code points that reach the glyph, empty when none reaches it."

	^ String withAll: ((self codePointsAt: aGlyphIndex) collect: [ :each |
			   Character codePoint: each ])
]

{ #category : 'accessing' }
VGGlyphSheet >> codePointLabelAt: aGlyphIndex [
	"The code points that reach that glyph, labelled and separated by a space, and the empty string
	 when none reaches it. The labelling is the character map's own, reached through the map this
	 face read rather than by naming its class, because this package may not name
	 VectorGraphics-TrueType."

	| labelling |
	labelling := self face characterMap class.
	^ ((self codePointsAt: aGlyphIndex) collect: [ :each |
		   labelling codePointLabelOf: each ]) joinUsing: ' '
]

{ #category : 'accessing' }
VGGlyphSheet >> codePointsAt: aGlyphIndex [
	"The code points that reach that glyph, empty when none does. A glyph with no code point is
	 not an error: a font keeps alternates, ligature parts and .notdef that no code point names."

	^ self codePointsByGlyphIndex at: aGlyphIndex ifAbsent: [ #(  ) ]
]

{ #category : 'accessing' }
VGGlyphSheet >> codePointsByGlyphIndex [
	"The face's character map read backwards: for each glyph the code points that reach it, in
	 the order the map holds them. Built once per sheet, which is milliseconds over a map of
	 thousands of entries, because every row of the sheet asks for one of its values."

	^ codePointsByGlyphIndex ifNil: [
		  | map characterMap |
		  characterMap := self face characterMap.
		  map := Dictionary new.
		  characterMap mappedCodePoints do: [ :each |
			  (map at: (characterMap glyphIdAt: each) ifAbsentPut: [ OrderedCollection new ])
				  add: each ].
		  codePointsByGlyphIndex := map ]
]

{ #category : 'accessing' }
VGGlyphSheet >> face [
	^ face
]

{ #category : 'accessing' }
VGGlyphSheet >> face: aFontFace [
	face := aFontFace.
	codePointsByGlyphIndex := nil.
	scaledFont := nil
]

{ #category : 'accessing' }
VGGlyphSheet >> fitFromHeight [
	"The pixel size at which this face's ascent and descent together fill the usable height."

	^ self usableExtent y * self face unitsPerEm
	  / (self face ascent - self face descent)
]

{ #category : 'accessing' }
VGGlyphSheet >> fitFromWidth [
	"The pixel size at which one em fills the usable width. A glyph wider than its em still overruns
	 the box, which no glyph of the fonts measured does, and the advance is never the ruler: it made
	 the glyphs half the size they could be."

	^ self usableExtent x
]

{ #category : 'accessing' }
VGGlyphSheet >> fitRows [
	"Why the glyphs are the size they are, one association a row. The figures are the ones the
	 drawing asks for, so the tab cannot state a size the cells are not drawn at."

	^ { ('Box' -> self boxExtent).
	  ('Margin' -> self margin).
	  ('Fit from the height' -> self fitFromHeight).
	  ('Fit from the width' -> self fitFromWidth).
	  ('Pixel size' -> self pixelSize).
	  ('Baseline from the top' -> self baselineOffset).
	  ('Units per em' -> self face unitsPerEm).
	  ('Ascent in font units' -> self face ascent).
	  ('Descent in font units' -> self face descent).
	  ('Glyphs' -> self face glyphCount) }
]

{ #category : 'drawing' }
VGGlyphSheet >> formOfGlyphAt: aGlyphIndex [
	"One cell: the glyph drawn black on a white box, its origin at the margin and at the scaled
	 ascent, so that every cell of the sheet shares one baseline."

	| surface |
	surface := self newBoxSurface.
	surface newContext
		scaledFont: self scaledFont;
		translateBy: self margin @ self baselineOffset;
		sourceColor: Color black;
		showGlyphs: { (VGGlyph index: aGlyphIndex x: 0 y: 0) }.
	^ surface asForm
]

{ #category : 'accessing' }
VGGlyphSheet >> glyphIndexes [
	"Every glyph of the face, by index, including the ones no code point reaches: the alternates,
	 the ligature parts and .notdef, which is glyph 0."

	^ 0 to: self face glyphCount - 1
]

{ #category : 'inspector' }
VGGlyphSheet >> inspectorFit: aBuilder [
	<inspectorPresentationOrder: 11 title: 'Fit'>
	"The second tab: the box, the size and the metrics the size came from, as #fitRows states them."

	^ aBuilder newTable
		  items: self fitRows;
		  addColumn: ((SpStringTableColumn
					 title: 'What'
					 evaluated: [ :each | each key ]) width: 200);
		  addColumn: (SpStringTableColumn
				   title: 'Value'
				   evaluated: [ :each | each value printString ]);
		  yourself
]

{ #category : 'inspector' }
VGGlyphSheet >> inspectorFitContext: aContext [
	"The figures are the face's own, so there are none without a face."

	aContext active: self face notNil
]

{ #category : 'inspector' }
VGGlyphSheet >> inspectorGlyphs: aBuilder [
	<inspectorPresentationOrder: 10 title: 'Glyphs'>
	"Every graphical face of the font file, one to a row: the glyph drawn into the box, the code
	 points that reach it, the characters those are, and the advance the font gives it. A column
	 block runs only for a row the table draws, so a font of twelve thousand glyphs opens as fast
	 as one of a hundred and the cells are rasterised as the reader scrolls."

	^ aBuilder newTable
		  items: self glyphIndexes asArray;
		  addColumn: ((SpStringTableColumn
				    title: 'Glyph index'
				    evaluated: [ :each | each printString ]) width: 90);
		  addColumn: ((SpImageTableColumn
				    title: 'Picture'
				    evaluated: [ :each | self formOfGlyphAt: each ])
				   width: self boxExtent x + 8);
		  addColumn: ((SpStringTableColumn
				    title: 'Code points'
				    evaluated: [ :each | self codePointLabelAt: each ]) width: 160);
		  addColumn: ((SpStringTableColumn
				    title: 'Character'
				    evaluated: [ :each | self charactersAt: each ]) width: 90);
		  addColumn: (SpStringTableColumn
				   title: 'Advance in font units'
				   evaluated: [ :each | (self advanceAt: each) printString ]);
		  yourself
]

{ #category : 'inspector' }
VGGlyphSheet >> inspectorGlyphsContext: aContext [
	"Nothing to draw for a face with no bytes behind it."

	aContext active: (self face notNil and: [ self face bytes notNil ])
]

{ #category : 'accessing' }
VGGlyphSheet >> margin [
	"The pixels kept clear on each side of the box, so that a glyph whose ink reaches left of its
	 origin keeps its left edge."

	^ 2
]

{ #category : 'drawing' }
VGGlyphSheet >> newBoxSurface [
	"One cell's surface, painted white. A glyph that inks nothing then leaves the cell white rather
	 than answering nothing, because a table row has to show something."

	| surface |
	surface := VGCairoImageSurface
		           extent: self boxExtent
		           format: VGCairoSurfaceFormat argb32.
	surface newContext
		sourceColor: Color white;
		paint.
	^ surface
]

{ #category : 'accessing' }
VGGlyphSheet >> pixelSize [
	"The size this face is drawn at in this box: the smaller of the two fits, so neither the height
	 nor the width overruns."

	^ self fitFromHeight min: self fitFromWidth
]

{ #category : 'printing' }
VGGlyphSheet >> printOn: aStream [
	"The font and how many glyphs it holds, so a sheet says which file it is a sheet of."

	aStream nextPutAll: self class name.
	self face ifNil: [ ^ aStream nextPutAll: '(no face)' ].
	aStream
		nextPut: $(;
		nextPutAll: self face familyName;
		space;
		nextPutAll: self face styleName;
		nextPutAll: ', ';
		print: self face glyphCount;
		nextPutAll: ' glyphs)'
]

{ #category : 'accessing' }
VGGlyphSheet >> scaledFont [
	"The face at the size the box fits, built once: every cell of the sheet is drawn through it,
	 so the glyph atlas behind it is shared and a glyph drawn twice is rasterised once."

	^ scaledFont ifNil: [
		  scaledFont := VGScaledFont
			                fontFace: self face
			                fontMatrix:
			                (VGCairoMatrix newScalingByX: self pixelSize y: self pixelSize)
			                userToDeviceMatrix: VGCairoMatrix newIdentity
			                options: VGFontOptions new ]
]

{ #category : 'accessing' }
VGGlyphSheet >> usableExtent [
	"The box less its margin on each side: where a glyph may ink."

	^ self boxExtent - (2 * self margin) asPoint
]
