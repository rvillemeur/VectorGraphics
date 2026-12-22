"
I am the one discovery of fonts this project makes: which families exist, where the bytes of each face are, and the weight, width and slant each face states.

Two registries read me and neither knows the other: a font manager for the Bloc and Cairo route, and FontFamily for the VectorCanvas route. Both ask me for a face's bytes and build their own kind of face from them, which is why I build none myself.

Three doors fill me. `scanDefaultDirectories` walks the places this platform keeps fonts, `scanDirectory:` walks one directory and its subdirectories, and `addBytes:` takes a font nobody wrote to disk. Every file under a directory I am given reaches `addFile:`: I read no file name, because the metadata reader says what a file is from its content, and one rule for that is enough.

I keep every file I met in `entries`, in the order I met it, and index only the faces that can be drawn in `entriesByFamilyName`: the family name in lower case, then the `TTFontStyle` the face states, then the entry. The first source of a given face wins, as AeFontManager does. The files I rejected are still mine — `rejectedEntries` answers them, with the reason each one gave — so a reader can see what the scan passed over rather than guessing.

A scan is cheap: reading the metadata of the 362 faces installed on this machine costs 14 ms, against 4.6 s to read all their bytes.
"
Class {
	#name : 'TTFontCatalogue',
	#superclass : 'Object',
	#instVars : [
		'entries',
		'entriesByFamilyName'
	],
	#category : 'VectorGraphics-TrueType-Reading',
	#package : 'VectorGraphics-TrueType',
	#tag : 'Reading'
}

{ #category : 'constants' }
TTFontCatalogue class >> defaultFontDirectories [
	"Where this platform keeps fonts: the two places a user installs their own, the two a system
	 installs for everyone, and the Fonts directory beside the image, which is how a font travels
	 with a project. A scan passes over whichever of them does not exist."

	^ {
		  (FileLocator home / '.fonts').
		  (FileLocator home / '.local/share/fonts').
		  '/usr/share/fonts' asFileReference.
		  '/usr/local/share/fonts' asFileReference.
		  (FileLocator imageDirectory / 'Fonts') }
]

{ #category : 'scanning' }
TTFontCatalogue class >> firstFontFileSuchThat: aBlock [
	"The first file of the default font directories this block accepts, or nil when none of them
	 holds such a file. The directories are the fact this class states, so a caller looking for a
	 font of some format asks here rather than naming a directory of its own platform. A
	 directory that does not exist is passed over."

	self defaultFontDirectories do: [ :each |
		| directory |
		directory := each asFileReference.
		directory exists ifTrue: [
			directory allFiles
				detect: [ :file | aBlock value: file ]
				ifFound: [ :file | ^ file ] ] ].
	^ nil
]

{ #category : 'inspecting' }
TTFontCatalogue class >> inspectorFontDirectories: aBuilder [
	"Where this platform keeps fonts, which of those places exist on this machine, and how many
	 files each holds. A reader asking why a scan found nothing reads the answer here instead of
	 evaluating the scan. The directories are asked of defaultFontDirectories, so a place added
	 there shows up without this view being touched, and nothing is written."

	<inspectorPresentationOrder: 30 title: 'Font directories'>
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Directory'
				    evaluated: [ :each | each asFileReference fullName ])
				   width: 320);
		  addColumn: ((SpStringTableColumn
				    title: 'Exists'
				    evaluated: [ :each |
					    each asFileReference exists
						    ifTrue: [ 'yes' ]
						    ifFalse: [ 'no' ] ])
				   width: 70);
		  addColumn: (SpStringTableColumn
				   title: 'Files'
				   evaluated: [ :each |
					   each asFileReference exists
						   ifTrue: [ each asFileReference allFiles size printString ]
						   ifFalse: [ '' ] ]);
		  items: self defaultFontDirectories;
		  yourself
]

{ #category : 'inspecting' }
TTFontCatalogue class >> inspectorFontDirectoriesContext: aContext [
	"Offer the tab on the class that states the places, and not on a subclass that states its
	 own or inherits these: a reader opening the subclass would read the same table twice. The
	 question is asked of the position in the hierarchy rather than of the class name, so a
	 rename cannot leave the gate behind."

	^ aContext active: self superclass = Object
]

{ #category : 'adding' }
TTFontCatalogue >> addBytes: aByteArray [
	"Meet a font nobody wrote to disk: the embedded faces of a package, a font pulled over the
	 network, a font built in a test. Answers the entry, rejected or not."

	^ self
		  addSource: aByteArray
		  metadata: (TTFontMetadataReader readBytes: aByteArray)
]

{ #category : 'adding' }
TTFontCatalogue >> addFile: aFileReference [
	"Meet one file on disk. Its metadata is read off the stream, which pulls the offset table,
	 the directory and three small tables — a few hundred bytes of a file that may be megabytes.
	 Answers the entry, rejected or not."

	^ self
		  addSource: aFileReference
		  metadata: (aFileReference binaryReadStreamDo: [ :stream |
				   TTFontMetadataReader readStream: stream ])
]

{ #category : 'adding' }
TTFontCatalogue >> addSource: anObject metadata: aFontMetadata [
	"Keep one entry for a source whose metadata has been read, and index it by family when the
	 face can be drawn. The first source of a given family and style wins, as AeFontManager
	 does: a face installed in two directories is one face, and the scan order decides which
	 copy of it answers."

	| entry |
	entry := TTFontCatalogueEntry new
		         source: anObject;
		         metadata: aFontMetadata;
		         yourself.
	entries add: entry.
	entry isRejected ifFalse: [
		(entriesByFamilyName
			 at: entry familyName asLowercase
			 ifAbsentPut: [ Dictionary new ])
			at: entry style
			ifAbsentPut: [ entry ] ].
	^ entry
]

{ #category : 'accessing' }
TTFontCatalogue >> drawableEntries [
	"The faces I met and will answer for, in the order I met them. A consumer picking a face to
	 draw with asks me this; rejectedEntries is the other side of the same selection."
	^ entries reject: [ :each | each isRejected ]
]

{ #category : 'accessing' }
TTFontCatalogue >> entries [
	"Every file I have met, in the order I met it, each one an entry carrying its source and its
	 metadata. The ones I rejected are among them."

	<archRelation: #many to: #TTFontCatalogueEntry>
	^ entries
]

{ #category : 'accessing' }
TTFontCatalogue >> entriesByFamilyName [
	"The faces I can answer for, keyed by family name in lower case, then by the TTFontStyle
	 that tells two faces of one family apart. Rejected files are not here."

	^ entriesByFamilyName
]

{ #category : 'accessing' }
TTFontCatalogue >> entryOfFamilyNamed: aString [
	"One face of a family, named the way a font states it rather than the way I key it, in any
	 case. The plainest face when the family has one — upright, normal weight, normal width —
	 since a consumer that names only a family means the ordinary face of it; any face of the
	 family otherwise. nil when I hold no such family."
	| faces |
	faces := entriesByFamilyName at: aString asLowercase ifAbsent: [ ^ nil ].
	^ faces at: TTFontStyle plainest ifAbsent: [ faces anyOne ]
]

{ #category : 'accessing' }
TTFontCatalogue >> entryOfFamilyNamed: aString style: aFontStyle ifNone: absentBlock [
	"The one face of a family that a style names, the family spelled in any case. Both a family
	 I never met and a style the family does not hold answer the block. A style is a TTFontStyle,
	 the three facts a font states about a face, and never an index into anything of mine."
	^ (entriesByFamilyName at: aString asLowercase ifAbsent: [ ^ absentBlock value ])
		  at: aFontStyle
		  ifAbsent: [ ^ absentBlock value ]
]

{ #category : 'accessing' }
TTFontCatalogue >> entryOfFirstFamilyNamedIn: familyNames ifNone: absentBlock [
	"One face of the first family of an ordered list that I hold, the plainest face of it, as
	 entryOfFamilyNamed: chooses. The list is a caller's preference and says nothing about my
	 index: I walk it in order and answer the block when I hold none of its families, so a
	 caller states what it would like and not how to look for it."
	familyNames do: [ :each |
		(self entryOfFamilyNamed: each) ifNotNil: [ :entry | ^ entry ] ].
	^ absentBlock value
]

{ #category : 'accessing' }
TTFontCatalogue >> families [
	"The families I hold, one object each, sorted by the name they are keyed under. This is what
	 the Families view lists, so that a reader who clicks a row lands on a family and not on the
	 pair of a name and a dictionary. A family reads its own name from its entries, so the key I
	 sort on, which is the lower-case form, never reaches the reader."

	| keys |
	keys := entriesByFamilyName keys asSortedCollection asArray.
	^ keys collect: [ :each | 
		  TTFontCatalogueFamily entriesByStyle:
			  (entriesByFamilyName at: each) ]
]

{ #category : 'accessing' }
TTFontCatalogue >> familyNames [
	"The families I hold, as their own fonts spell them rather than as I key them, sorted. A
	 consumer shows these to a reader; the lower-case keys are mine alone."

	| result |
	result := SortedCollection new.
	entriesByFamilyName valuesDo: [ :each |
		result add: each anyOne familyName ].
	^ result
]

{ #category : 'accessing' }
TTFontCatalogue >> includesFamilyNamed: aString [
	"Whether I hold a family of that name, in any case. The lower-case key is mine, so the
	 question is answered here rather than by a client folding the case itself."

	^ entriesByFamilyName includesKey: aString asLowercase
]

{ #category : 'initialization' }
TTFontCatalogue >> initialize [
	"Empty: a catalogue knows nothing until a scan tells it something."

	super initialize.
	entries := OrderedCollection new.
	entriesByFamilyName := Dictionary new
]

{ #category : 'inspecting' }
TTFontCatalogue >> inspectorFamilies: aBuilder [
	"The families I hold and the faces of each, which is the question both registries ask me.
	 The Faces column counts the entries I indexed, not the files I met, so a family whose
	 second copy was dropped reads one here; the Styles column spells the triple each of those
	 faces is keyed by, so a reader sees what distinguishes them. A row is a family object, so
	 clicking one opens its faces."

	<inspectorPresentationOrder: 10 title: 'Families'>
	^ aBuilder newTable
		  addColumn:
			  ((SpStringTableColumn
				    title: 'Family'
				    evaluated: [ :each | each familyName ])
				   width: 220);
		  addColumn: ((SpStringTableColumn
				    title: 'Faces'
				    evaluated: [ :each | each faces size printString ])
				   width: 70);
		  addColumn: (SpStringTableColumn
				   title: 'Styles'
				   evaluated: [ :each | ', ' join: each styleNames ]);
		  items: self families;
		  yourself
]

{ #category : 'inspecting' }
TTFontCatalogue >> inspectorRejections: aBuilder [
	"What I passed over, grouped by the reason the file gave. The reasons are not listed here:
	 they are collected from the entries themselves, so a cause added to the reader shows up
	 without this view being touched. A font directory holds more files that are not drawable
	 fonts than files that are — on this machine 182 of 544 — and this is where that shows."

	<inspectorPresentationOrder: 20 title: 'Rejections'>
	| byReason |
	byReason := self rejectedEntries groupedBy: [ :each | each rejectionReason ].
	^ aBuilder newTable
		  addColumn: ((SpStringTableColumn
				    title: 'Reason'
				    evaluated: [ :each | each key asString ])
				   width: 160);
		  addColumn: ((SpStringTableColumn
				    title: 'Files'
				    evaluated: [ :each | each value size printString ])
				   width: 70);
		  addColumn: (SpStringTableColumn
				   title: 'First one'
				   evaluated: [ :each | each value first fontSourceName ]);
		  items: (byReason associations asSortedCollection: [ :a :b |
					   a key <= b key ]) asArray;
		  yourself
]

{ #category : 'accessing' }
TTFontCatalogue >> rejectedEntries [
	"The files I met and will not answer for, each carrying the reason it gave. Derived from my
	 entries rather than kept beside them, so no second collection can fall out of step."

	^ entries select: [ :each | each isRejected ]
]

{ #category : 'scanning' }
TTFontCatalogue >> scanDefaultDirectories [
	"Meet every font this machine has installed. A directory that does not exist is passed over,
	 since the list names the places a platform may keep fonts, not the places it does."

	self class defaultFontDirectories do: [ :each |
		each exists ifTrue: [ self scanDirectory: each ] ]
]

{ #category : 'scanning' }
TTFontCatalogue >> scanDirectory: aFileReference [
	"Meet every file under this directory and its subdirectories. No file name is read: the
	 reader says what a file is from its content, and a file that is not a font this project
	 draws becomes a rejected entry rather than an exception."

	aFileReference allChildren do: [ :each |
		each isFile ifTrue: [ self addFile: each ] ]
]
