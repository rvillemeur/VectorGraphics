"
I am one crossing of the font route: the step number of the crossing, how deep it is nested,
the method crossed, and one line saying what the crossing is for.

I exist because the recorded route was first read as arrays of three elements, and every
reader of a row had to know that the second element was a depth. A row that knows what it
holds can indent its own name, and the note can be looked up once where the row is built
rather than at each place a row is shown.

I am built by `VGFontRouteRecording`, from the kept fixture or from a live recording, and
shown in its *Hand-offs* tab.
"
Class {
	#name : 'VGFontHandOff',
	#superclass : 'Object',
	#instVars : [
		'order',
		'depth',
		'selector',
		'note',
		'methodClassName'
	],
	#category : 'VectorGraphics-Documentation',
	#package : 'VectorGraphics-Documentation'
}

{ #category : 'instance creation' }
VGFontHandOff class >> order: anInteger depth: anotherInteger selector: aSelector note: aString [
	^ self new
		  setOrder: anInteger
		  depth: anotherInteger
		  selector: aSelector
		  note: aString
]

{ #category : 'inspector' }
VGFontHandOff >> asInspectorModel [
	"Where a reader lands when this row of the Hand-offs tab is opened. The inspector dives into
	 selectedItem asInspectorModel and a view cannot override that, so the row says for itself
	 that the method is the thing worth reading. A hand-off whose method is absent from the image
	 opens itself, so the dive always reaches something."

	^ self method
		  ifNil: [ super asInspectorModel ]
		  ifNotNil: [ :aMethod | aMethod asInspectorModel ]
]

{ #category : 'accessing' }
VGFontHandOff >> depth [
	^ depth
]

{ #category : 'printing' }
VGFontHandOff >> indentedSelector [
	"The selector with one step of indent per layer of nesting, so a table of hand-offs reads
	 as the shape of the route and not as a flat list."

	^ (String new: depth * 2 withAll: Character space) , selector
]

{ #category : 'accessing' }
VGFontHandOff >> method [
	"The compiled method this hand-off was recorded on, or nil when the recording names no
	 class for the selector, and nil as well when that class is absent from the image — the
	 Bloc half of the route is absent from an image that holds no Bloc."

	methodClassName ifNil: [ ^ nil ].
	^ (Smalltalk at: methodClassName ifAbsent: [ nil ]) ifNotNil: [ :methodClass |
		  methodClass compiledMethodAt: selector ifAbsent: [ nil ] ]
]

{ #category : 'accessing' }
VGFontHandOff >> methodClassName [
	"The name of the class the crossed method sits on, or nil when no declaration names this
	 selector. Not #className: Object answers that of itself, and a method of that name here
	 would hide it."

	^ methodClassName
]

{ #category : 'initialization' }
VGFontHandOff >> methodClassName: aSymbol [
	"The name of the class the crossed method sits on, which the recording reads from the
	 declaration of this selector. It is set beside the creation message rather than in it,
	 because a hand-off holds five facts and a message of five keywords is one more than this
	 project's own critics allow. A hand-off built without it answers nil for its method, which
	 is what an undeclared crossing answers anyway.

	 Named #methodClassName and not #className, because Object answers its own #className and a
	 method of that name on an object hides the selector Pharo's own tools send."

	methodClassName := aSymbol
]

{ #category : 'accessing' }
VGFontHandOff >> note [
	^ note
]

{ #category : 'accessing' }
VGFontHandOff >> order [
	^ order
]

{ #category : 'printing' }
VGFontHandOff >> printOn: aStream [
	aStream
		print: order;
		nextPutAll: ' ';
		nextPutAll: self indentedSelector
]

{ #category : 'accessing' }
VGFontHandOff >> selector [
	^ selector
]

{ #category : 'initialization' }
VGFontHandOff >> setOrder: anInteger depth: anotherInteger selector: aSelector note: aString [
	order := anInteger.
	depth := anotherInteger.
	selector := aSelector.
	note := aString
]
