"
One row of a property table in an inspector view: a label a reader reads, and the thing the
label is about — the font manager that is posed, a renderer class, a face, a count, the
boolean a question was asked of.

I exist for the dive. The inspector opens `selectedItem asInspectorModel` and a view cannot
override that, so a row built as an `Association` opened the association, which tells a reader
nothing it could not already see in the two columns. I answer the model of my value instead, so
opening a row lands on the thing itself.

I live in `VectorGraphics-Bloc-Text` rather than beside the engine, because the views of
`VGFontManager` use me as well as the Route tab of `VGFontEngine`, and the dependency runs
that way. The other property tables of this project still build `Association` rows.

I have no inspector view of my own, and cannot have one: inspecting me opens my value, so no tab
of mine would ever be drawn.

```
VGInspectorRow label: 'Manager' value: VGFontManager installedInstance
```
"
Class {
	#name : 'VGInspectorRow',
	#superclass : 'Object',
	#instVars : [
		'label',
		'value'
	],
	#category : 'VectorGraphics-Bloc-Text-Fonts',
	#package : 'VectorGraphics-Bloc-Text',
	#tag : 'Fonts'
}

{ #category : 'instance creation' }
VGInspectorRow class >> label: aString value: anObject [
	"A row of the Route tab: the label a reader reads, and the thing it is about."

	^ self new
		  setLabel: aString value: anObject;
		  yourself
]

{ #category : 'inspector' }
VGInspectorRow >> asInspectorModel [
	"Where a reader lands when this row is opened: on the value, which is the posed object
	 itself. The inspector dives into selectedItem asInspectorModel and a view cannot override
	 that, so the row has to say it."

	^ value asInspectorModel
]

{ #category : 'accessing' }
VGInspectorRow >> label [
	"What a reader reads in the Property column."

	^ label
]

{ #category : 'printing' }
VGInspectorRow >> printOn: aStream [
	aStream
		nextPutAll: label;
		nextPutAll: ': ';
		print: value
]

{ #category : 'initialization' }
VGInspectorRow >> setLabel: aString value: anObject [
	label := aString.
	value := anObject
]

{ #category : 'evaluating' }
VGInspectorRow >> value [
	"The thing the label is about: what is posed, what was there before, or the state itself.
	 It may be nil, which is what a slot of the engine says before anything was posed."

	^ value
]
