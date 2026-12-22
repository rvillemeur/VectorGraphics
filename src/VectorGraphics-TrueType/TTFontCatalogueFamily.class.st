"
I am one font family of a TTFontCatalogue: a name, and the faces catalogued under it keyed by TTFontStyle.

A catalogue groups what it scanned by family name in lower case, so without me a reader who clicks a row of its Families tab opens a bare Association. I am what that row answers instead, and my two tabs say what a family is: Faces lists the faces themselves, one TTFontCatalogueEntry a row, and Family states what they have in common.

I read a catalogue, I never change one. TTFontCatalogue >> families builds me on demand, so a face added after I was built is absent from me until the next send.

```
TTFontCatalogue new
	addBytes: VGFontFace defaultBytes;
	families
```
"
Class {
	#name : 'TTFontCatalogueFamily',
	#superclass : 'Object',
	#instVars : [
		'familyName',
		'entriesByStyle'
	],
	#category : 'VectorGraphics-TrueType-Reading',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
TTFontCatalogueFamily class >> entriesByStyle: aDictionary [
	"The family those entries are faces of. They carry the name themselves, spelled as the face
	 spells it, where a catalogue keys them under its lower-case form, so the name is read from
	 them rather than passed beside them. A caller with no entry to read it from — a family of no
	 face at all — names it through name:entriesByStyle:."

	^ self
		  name: aDictionary anyOne familyName
		  entriesByStyle: aDictionary
]

{ #category : 'instance creation' }
TTFontCatalogueFamily class >> name: aString entriesByStyle: aDictionary [
	^ self new
		  setName: aString entriesByStyle: aDictionary;
		  yourself
]

{ #category : 'accessing' }
TTFontCatalogueFamily >> faces [
	"My faces, in the order their style names read. Each is a TTFontCatalogueEntry, which holds
	 no glyph: it answers its bytes only when something asks for them."

	^ (entriesByStyle values asSortedCollection: [ :a :b |
		   a styleName <= b styleName ]) asArray
]

{ #category : 'accessing' }
TTFontCatalogueFamily >> familyName [
	"The name the faces of this family state, in the case they state it in. The catalogue keys me
	 by the same name in lower case, so that a lookup does not care how it is typed."

	^ familyName
]

{ #category : 'accessing' }
TTFontCatalogueFamily >> gatheredMetadataValueOf: aSelector [
	"The distinct values my faces' metadata answers to one question, as gatheredValuesOf: states
	 them. The four figures a family is told apart by are all read this way, so the walk from the
	 face to its metadata is written once."

	^ self gatheredValuesOf: [ :each | each metadata perform: aSelector ]
]

{ #category : 'accessing' }
TTFontCatalogueFamily >> gatheredValuesOf: aBlock [
	"The distinct values my faces answer to one question, sorted and spelled as one string. A
	 family of three faces at one width reads '5', not '5, 5, 5'."

	^ ', ' join: (self faces
			   collect: [ :each | (aBlock value: each) asString ]
			   as: Set) asSortedCollection
]

{ #category : 'accessing' }
TTFontCatalogueFamily >> identityRows [
	"What I am, in six rows: my name, how many faces I hold, and the four figures they are told
	 apart by, each gathered so a repeated value is stated once."

	^ { 
		  ('Family' -> self familyName).
		  ('Faces' -> self faces size printString).
		  ('Styles' -> (', ' join: self styleNames)).
		  ('Weights' -> (self gatheredMetadataValueOf: #weightClass)).
		  ('Widths' -> (self gatheredMetadataValueOf: #widthClass)).
		  ('Slants' -> (self gatheredMetadataValueOf: #slant)) }
]

{ #category : 'inspecting' }
TTFontCatalogueFamily >> inspectorFaces: aBuilder [
	"My faces, one a row, with the triple the catalogue keys them by — weight, width and slant —
	 and the file each came from. A row is the face itself, so clicking one opens the entry,
	 which says where its bytes are and what it shapes."

	<inspectorPresentationOrder: 10 title: 'Faces'>
	^ aBuilder newTable
		  addColumn:
			  ((SpStringTableColumn
				    title: 'Style'
				    evaluated: [ :each | each styleName ])
				   width: 160);
		  addColumn: ((SpStringTableColumn
				    title: 'Weight'
				    evaluated: [ :each | each metadata weightClass printString ])
				   width: 70);
		  addColumn: ((SpStringTableColumn
				    title: 'Width'
				    evaluated: [ :each | each metadata widthClass printString ])
				   width: 70);
		  addColumn: ((SpStringTableColumn
				    title: 'Slant'
				    evaluated: [ :each | each metadata slant asString ])
				   width: 80);
		  addColumn: (SpStringTableColumn
				   title: 'File'
				   evaluated: [ :each | each fontSourceName ]);
		  items: self faces;
		  yourself
]

{ #category : 'inspecting' }
TTFontCatalogueFamily >> inspectorFacesContext: aContext [
	aContext active: entriesByStyle notNil
]

{ #category : 'inspecting' }
TTFontCatalogueFamily >> inspectorIdentity: aBuilder [
	"What I am, over the four figures my faces are told apart by."

	<inspectorPresentationOrder: 11 title: 'Family'>
	^ aBuilder newTable
		  addColumn:
			  ((SpStringTableColumn title: 'What' evaluated: [ :each | each key ])
				   width: 120);
		  addColumn:
			  (SpStringTableColumn title: 'Value' evaluated: [ :each | each value ]);
		  items: self identityRows;
		  yourself
]

{ #category : 'inspecting' }
TTFontCatalogueFamily >> inspectorIdentityContext: aContext [
	aContext active: entriesByStyle notNil
]

{ #category : 'printing' }
TTFontCatalogueFamily >> printOn: aStream [
	aStream
		nextPutAll: (familyName ifNil: [ 'no family' ]);
		nextPutAll: ' (';
		print: self faces size;
		nextPutAll: ' faces)'
]

{ #category : 'initialization' }
TTFontCatalogueFamily >> setName: aString entriesByStyle: aDictionary [
	familyName := aString.
	entriesByStyle := aDictionary
]

{ #category : 'accessing' }
TTFontCatalogueFamily >> styleNames [
	"What tells my faces apart, in the order my faces are answered in."

	^ self faces collect: [ :each | each styleName ]
]
