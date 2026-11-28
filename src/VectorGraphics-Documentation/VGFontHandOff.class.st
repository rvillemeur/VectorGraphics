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
		'note'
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
