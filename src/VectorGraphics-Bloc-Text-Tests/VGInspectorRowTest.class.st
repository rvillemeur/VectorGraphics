"
Tests of `VGInspectorRow`, the row a property table of an inspector view is built from.

Two facts are worth stating about a row and nothing else is: it prints as its label and its
value, and opening it opens the value. The second is the reason the class exists, since a row
built as an `Association` opened the association.

The degenerate row is here too: a label whose value is nil, which is what the views of the font
route show before anything is posed.
"
Class {
	#name : 'VGInspectorRowTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-Bloc-Text-Tests-Tests',
	#package : 'VectorGraphics-Bloc-Text-Tests',
	#tag : 'Tests'
}

{ #category : 'tests' }
VGInspectorRowTest >> testARowOfNothingStillPrintsAndStillOpens [
	"The degenerate row: before anything is posed the slots the font route remembers are nil,
	 and a reader may open that row like any other. The row prints its label with the nil beside
	 it, and the dive lands on nil rather than raising."

	| row |
	row := VGInspectorRow label: 'Manager before' value: nil.
	self assert: row label equals: 'Manager before'.
	self assert: row value equals: nil.
	self assert: row printString equals: 'Manager before: nil'.
	self assert: row asInspectorModel inspectedObject equals: nil
]

{ #category : 'tests' }
VGInspectorRowTest >> testARowPrintsItsLabelAndItsValue [
	"A row says in one line what a reader sees in the two columns, so a row printed in a
	 playground or in a debugger is readable without opening it."

	| row |
	row := VGInspectorRow label: 'Faces kept' value: 7.
	self assert: row label equals: 'Faces kept'.
	self assert: row value equals: 7.
	self assert: row printString equals: 'Faces kept: 7'
]

{ #category : 'tests' }
VGInspectorRowTest >> testOpeningARowOpensItsValueAndNotTheRowItself [
	"The reason this class exists. The inspector dives into selectedItem asInspectorModel and a
	 view cannot change that, so a row answers the model of its value: a reader who opens the
	 row of the posed manager lands on the manager."

	| manager row |
	manager := VGFontManager new.
	row := VGInspectorRow label: 'Installed manager' value: manager.
	self assert: row asInspectorModel inspectedObject identicalTo: manager
]
