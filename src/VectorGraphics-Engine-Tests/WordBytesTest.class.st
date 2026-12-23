"
I hold the reading and writing of the bytes of a 32-bit word, which `VectorGraphics-Engine` adds to `Bitmap` and `WordArray`.

There are two orders. `bytesAt:` cuts one word from its lowest byte, so a pixel comes out as blue, green, red, alpha. `byteAt:` addresses the bytes of the whole bitmap from the highest byte of its first word, as Squeak does. Code that takes one for the other swaps two channels, or reads a font table backwards.
"
Class {
	#name : 'WordBytesTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Engine-Tests-Tests',
	#package : 'VectorGraphics-Engine-Tests',
	#tag : 'Tests'
}

{ #category : 'private' }
WordBytesTest >> holders [
	"One of each class the methods are added to, with the same two words."

	^ { Bitmap. WordArray } collect: [ :each |
		  (each new: 2)
			  at: 1 put: 16rFF32791B;
			  at: 2 put: 16r01020304;
			  yourself ]
]

{ #category : 'tests' }
WordBytesTest >> testABitmapIsAddressedFromTheHighestByteOfItsFirstWord [

	| words |
	words := self holders first.
	self
		assert: ((1 to: 8) collect: [ :i | words byteAt: i ]) asArray
		equals: #( 16rFF 16r32 16r79 16r1B 1 2 3 4 )
]

{ #category : 'tests' }
WordBytesTest >> testAValueThatIsNoByteIsRefused [

	#( -1 256 ) do: [ :value |
		| words |
		words := self holders first.
		self should: [ words byteAt: 1 put: value ] raise: Error.
		self assert: (words at: 1) equals: 16rFF32791B ]
]

{ #category : 'tests' }
WordBytesTest >> testAWordIsCutFromItsLowestByte [

	self holders do: [ :words |
		self assert: (words bytesAt: 1) equals: #[ 16r1B 16r79 16r32 16rFF ].
		self assert: (words bytesAt: 2) equals: #[ 4 3 2 1 ] ]
]

{ #category : 'tests' }
WordBytesTest >> testAWordWrittenByItsBytesIsReadBack [

	self holders do: [ :words |
		words bytesAt: 1 put: #[ 255 0 128 255 ].
		self assert: (words at: 1) equals: 16rFF8000FF.
		self assert: (words bytesAt: 1) equals: #[ 255 0 128 255 ].
		self assert: (words at: 2) equals: 16r01020304 ]
]

{ #category : 'tests' }
WordBytesTest >> testWritingAByteChangesNoOther [

	1 to: 8 do: [ :address |
		| words expected |
		words := self holders first.
		expected := ((1 to: 8) collect: [ :i | words byteAt: i ]) asArray.
		expected at: address put: 16rAB.
		self assert: (words byteAt: address put: 16rAB) equals: 16rAB.
		self assert: ((1 to: 8) collect: [ :i | words byteAt: i ]) asArray equals: expected ]
]
