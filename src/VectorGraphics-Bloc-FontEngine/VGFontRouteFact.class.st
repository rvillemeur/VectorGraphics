"
One row of the Route tab of `VGFontEngine`: a label a reader reads, and the thing the label is
about — the manager that is posed, the renderer class, the boolean the state was asked for.

I exist for the dive. The inspector opens `selectedItem asInspectorModel` and a view cannot
override that, so a row built as an `Association` opened the association, which tells a reader
nothing it could not already see in the two columns. I answer the model of my value instead, so
opening a row lands on the posed object itself.

I have no inspector view of my own, and cannot have one: inspecting me opens my value, so no tab
of mine would ever be drawn.

```
VGFontRouteFact label: 'Manager' value: VGFontManager installedInstance
```
"
Class {
	#name : 'VGFontRouteFact',
	#superclass : 'Object',
	#instVars : [
		'label',
		'value'
	],
	#category : 'VectorGraphics-Bloc-FontEngine-Installation',
	#package : 'VectorGraphics-Bloc-FontEngine',
	#tag : 'Installation'
}

{ #category : 'instance creation' }
VGFontRouteFact class >> label: aString value: anObject [
	"A row of the Route tab: the label a reader reads, and the thing it is about."

	^ self new
		  setLabel: aString value: anObject;
		  yourself
]

{ #category : 'inspector' }
VGFontRouteFact >> asInspectorModel [
	"Where a reader lands when this row is opened: on the value, which is the posed object
	 itself. The inspector dives into selectedItem asInspectorModel and a view cannot override
	 that, so the row has to say it."

	^ value asInspectorModel
]

{ #category : 'accessing' }
VGFontRouteFact >> label [
	"What a reader reads in the Property column."

	^ label
]

{ #category : 'printing' }
VGFontRouteFact >> printOn: aStream [
	aStream
		nextPutAll: label;
		nextPutAll: ': ';
		print: value
]

{ #category : 'initialization' }
VGFontRouteFact >> setLabel: aString value: anObject [
	label := aString.
	value := anObject
]

{ #category : 'evaluating' }
VGFontRouteFact >> value [
	"The thing the label is about: what is posed, what was there before, or the state itself.
	 It may be nil, which is what a slot of the engine says before anything was posed."

	^ value
]
