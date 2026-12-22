"
The gate over the examples of VectorGraphics-TrueType. It runs every class-side `<sampleInstance>` of its example holders and checks the shape of each one: that it answers something, that it rebuilds its object every call, that it takes no argument on the class side, and that its holder carries a comment. An example whose selector begins with the class-side `windowExamplePrefix` opens a window, so no gate runs it; the gate only checks it is named for what it does.

`exampleHolders` names the holders this gate covers. Add a holder there and its examples are gated from the next run, with nothing else to write.
"
Class {
	#name : 'VGTrueTypeExamplesTest',
	#superclass : 'TestCase',
	#category : 'VectorGraphics-TrueType-Tests-Tests',
	#package : 'VectorGraphics-TrueType-Tests',
	#tag : 'Tests'
}

{ #category : 'accessing' }
VGTrueTypeExamplesTest class >> windowExamplePrefix [
	"An example whose selector begins with this opens a window. The suite does not run one: see
	testAnExampleThatOpensAWindowIsNamedForItAndNoGateRunsIt for why the name carries the rule
	rather than a list of selectors."

	^ 'open'
]

{ #category : 'accessing' }
VGTrueTypeExamplesTest >> allExampleMethods [
	"Every class-side method of this layer's examples tagged <sampleInstance>, found by the
	pragma rather than by a list, so a new example is covered the moment it is written."

	^ self exampleHolders flatCollect: [ :each |
		  each class methods select: [ :method |
			  method hasPragmaNamed: #sampleInstance ] ]
]

{ #category : 'fixtures' }
VGTrueTypeExamplesTest >> answerOfExample: aMethod [
	"What this example answers, or nil when it answers nil or raises. Raising is a failure of
	 testEveryExampleRunsAndAnswersSomething and not of the gate asking this, which is why the
	 error is swallowed here: two gates reporting one broken example say the same thing twice."

	^ [ aMethod methodClass instanceSide perform: aMethod selector ]
		  on: Error
		  do: [ :error | nil ]
]

{ #category : 'fixtures' }
VGTrueTypeExamplesTest >> classHasAView: aClass [
	"Whether a reader opening an instance of this class is shown a tab of this project's own.
	 Asked of the pragma rather than of a list, so a view written tomorrow counts by itself."

	^ aClass methods anySatisfy: [ :each |
		  each pragmas anySatisfy: [ :pragma |
			  pragma selector beginsWith: 'inspectorPresentationOrder' ] ]
]

{ #category : 'accessing' }
VGTrueTypeExamplesTest >> defaultTimeLimit [
	"Every example is built twice over by the gates below, and one that reads a .ttf file spends
	about 200 ms parsing it, which is more than the ten seconds SUnit allows a test by default
	once there are several of them."

	^ 1 minute
]

{ #category : 'accessing' }
VGTrueTypeExamplesTest >> exampleHolders [
	^ { TrueTypeExamples }
]

{ #category : 'accessing' }
VGTrueTypeExamplesTest >> exampleMethods [
	"The examples the gates below run: all of them but the ones that open a window."

	^ self allExampleMethods reject: [ :each |
		  each selector beginsWith: self class windowExamplePrefix ]
]

{ #category : 'accessing' }
VGTrueTypeExamplesTest >> mayAnswerNil: aMethod [
	"Whether this example is allowed to answer nil. An example marked
	 <needsAFixtureThisImageMayLack:> draws on a font the machine running the suite may not have
	 installed, and nil is then the honest answer rather than a broken example. The pragma
	 carries what to install, so the fact is stated by the example and nowhere else."

	^ aMethod hasPragmaNamed: #needsAFixtureThisImageMayLack:
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testAKeptPathThatNoLongerNamesAFileIsFoundAgain [
	"The kept path outlives what it names: a font is uninstalled, or the image file itself is
	 carried to another machine. The next asker must scan again rather than answer a path that
	 names nothing. The path that names nothing is built from the image directory, because an
	 absolute path written here would be a path of one platform."

	| found |
	found := TrueTypeExamples defaultFontPath.
	TrueTypeExamples defaultFontPath:
		(FileLocator imageDirectory / 'no-such-directory' / 'NoSuchFont.ttf') fullName.
	self assert: TrueTypeExamples defaultFontPath equals: found
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testAnExampleThatNeedsAFixtureThisImageMayLackSaysWhichFixture [
	"The pragma that lets an example answer nil is also the only place a reader is told what is
	 missing, so an empty reason would make the gates silent for nothing. Four examples of the
	 reader carry it today: the CFF glyph source, the format 12 character map with the longest run
	 of it, and the widest segment of a format 4 map. The first three read a font this repository
	 carries, so what the image may lack is a checkout of it; the fourth reads a font of the
	 machine, which an image may have none of."

	| marked |
	marked := self allExampleMethods select: [ :each | self mayAnswerNil: each ].
	self
		assert: (marked collect: [ :each | each selector ]) asSortedCollection asArray
		equals:
			#( #cffGlyphSource #characterMapOfAFormatTwelveFont
			   #longestRunOfAFormatTwelveFont
			   #widestFormatFourSegmentOfATrueTypeFont ).
	marked do: [ :each |
		self
			deny: (each pragmaAt: #needsAFixtureThisImageMayLack:) arguments first trimBoth isEmpty
			description: each selector , ' says nothing about the fixture it needs' ]
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testAnExampleThatOpensAWindowIsNamedForItAndNoGateRunsIt [
	"An example that opens a window cannot run in a suite, so it is named for what it does and
	the gate skips it. The naming rule is read from the class, not restated here."

	| prefix |
	prefix := self class windowExamplePrefix.
	self assert: (self windowExampleMethods allSatisfy: [ :each |
			 each selector beginsWith: prefix ]).
	self assert: (self exampleMethods noneSatisfy: [ :each |
			 each selector beginsWith: prefix ]).
	self
		assert: self exampleMethods size + self windowExampleMethods size
		equals: self allExampleMethods size
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testEveryClassOfTheReaderWithAViewHasAnExampleAnsweringIt [
	"A view is read by a person, and a person reaches it by inspecting an object. A class that
	 builds a tab and that no example answers is a tab nobody opens without writing code first,
	 which is the state TTCmapTableParser, TTFontCatalogueEntry and TTFontMetadata were in. Holding
	 the two together is what makes the click real: the class with the view, and one example whose
	 answer is an instance of it. An example that answers nil for want of a fixture counts for
	 nothing here, so a class reached only by such an example still fails."

	| viewed answered |
	viewed := ((Smalltalk packageOrganizer packageNamed: 'VectorGraphics-TrueType')
		           definedClasses select: [ :each | self classHasAView: each ])
		          collect: [ :each | each name ].
	answered := (self allExampleMethods collect: [ :each |
		             (self answerOfExample: each) ifNotNil: [ :object |
			             object class name ] ]) asSet.
	self
		assert:
			(viewed reject: [ :each | answered includes: each ]) asSortedCollection asArray
		equals: #(  )
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testEveryExampleHolderHasAComment [
	"A holder is read from the browser, so it must say what its examples show."

	| silent |
	silent := self exampleHolders reject: [ :each |
		          each hasComment and: [ each comment trimBoth isNotEmpty ] ].
	self
		assert: silent isEmpty
		description: 'these example holders have no comment: '
			, (silent collect: [ :each | each name ]) asArray printString
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testEveryExampleRebuildsItsObject [
	"An example must answer a fresh object each call, or inspecting one would show state another
	inspection left behind. A class is its own single instance, so an example that answers a
	class is exempt, and so is one marked <needsAFixtureThisImageMayLack:> that answered nil
	because the font it reads is not installed."

	| shared |
	shared := OrderedCollection new.
	self exampleMethods do: [ :each |
		| holder first second |
		holder := each methodClass instanceSide.
		first := holder perform: each selector.
		second := holder perform: each selector.
		(first isNil and: [ self mayAnswerNil: each ]) ifFalse: [
			(first isClass not and: [ first == second ]) ifTrue: [
				shared add: each selector ] ] ].
	self
		assert: shared isEmpty
		description: 'these examples answer the same object twice: ' , shared asArray printString
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testEveryExampleRunsAndAnswersSomething [
	"An example asserts nothing itself, so this is what keeps them working: each one must run
	from a cold start and answer something for the browser to show. An example marked
	<needsAFixtureThisImageMayLack:> may answer nil, since the font it reads is not in this
	repository and the machine may not have it."

	| broken |
	broken := OrderedCollection new.
	self exampleMethods do: [ :each |
		[
		(each methodClass instanceSide perform: each selector) ifNil: [
			(self mayAnswerNil: each) ifFalse: [
				broken add: each selector -> 'answered nil' ] ] ]
			on: Error
			do: [ :error |
				broken add:
					each selector -> (error class name , ': ' , error messageText printString) ] ].
	self
		assert: broken isEmpty
		description: 'these examples do not run: ' , broken asArray printString
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testEveryExampleTakesNoArgumentAndIsOnTheClassSide [
	"An example is a class-side method with no argument, so the browser can run it with one
	click. Anything else is a helper and must not carry the pragma."

	| wrong |
	wrong := self allExampleMethods reject: [ :each |
		         each numArgs = 0 and: [ each methodClass isMeta ] ].
	self
		assert: wrong isEmpty
		description: 'these are not one-click class-side examples: '
			, (wrong collect: [ :each | each methodClass name , '>>' , each selector ]) asArray
					printString
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testTheDefaultFontOfTheExamplesIsAFaceThisProjectCanDraw [
	"An example that draws a glyph needs outlines. A face the reader refuses — a CFF font, a
	 collection, a file that is not a font at all — makes the example fail on the face rather
	 than on what it means to show."

	| metadata |
	metadata := TrueTypeExamples defaultFontPath asFileReference
		            binaryReadStreamDo: [ :stream |
		            TTFontMetadataReader readStream: stream ].
	self deny: metadata isRejected
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testTheDefaultFontOfTheExamplesIsOneThisImageFound [
	"The font the examples draw with must be one this image discovered in the font directories
	 of the machine it runs on. A literal path to one person's download folder makes every
	 example that uses it fail on every other machine."

	| path |
	path := TrueTypeExamples defaultFontPath asFileReference.
	self assert: path exists.
	self assert: (TTFontCatalogue defaultFontDirectories anySatisfy: [ :each |
			 path fullName beginsWith: each fullName ])
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testTheDefaultFontOfTheExamplesIsThePreferredFamilyThisMachineHas [
	"The examples draw Latin letters and digits, which an icon font does not carry, so the font
	 they pick is the best-placed family of preferredFontFamilyNames this machine installed, not
	 whichever file a scan meets first. A machine with none of them falls back to any drawable
	 face, and there is nothing to state here."

	| catalogue available chosen |
	catalogue := TTFontCatalogue new
		             scanDefaultDirectories;
		             yourself.
	available := TrueTypeExamples installedPreferredFamilyNamesIn: catalogue.
	available ifEmpty: [ ^ self skip ].
	chosen := TrueTypeExamples defaultFontPath asFileReference
		          binaryReadStreamDo: [ :stream |
		          TTFontMetadataReader readStream: stream ].
	self assert: chosen familyName equals: available first
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testTheDefaultFontPathIsFoundOnceAndForgottenOnDemand [
	"A scan of the font directories costs some 85 ms and the examples ask for the path a dozen
	 times over a suite run, so the answer is found once and kept. Forgetting it makes the next
	 asker scan again, which is how a font installed since the image started is picked up."

	| first second third |
	first := TrueTypeExamples defaultFontPath.
	second := TrueTypeExamples defaultFontPath.
	self assert: first == second.
	TrueTypeExamples forgetDefaultFontPath.
	third := TrueTypeExamples defaultFontPath.
	self assert: third equals: first.
	self deny: third == first
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testTheEntryOfTheFirstInstalledFileNamesThatFileAndNoOther [
	"The example that stands for the machine's first TrueType file answers what the reader makes
	 of it, so that inspecting it opens a font and not Pharo's file inspector. It is the first
	 .ttf of the font directories whether the reader accepts it or not, which is what tells it
	 apart from fontCatalogueEntryOfThisMachine, the first face the reader can draw."

	| file entry |
	file := TTFontCatalogue firstFontFileSuchThat: [ :each |
		        each basename asLowercase endsWith: '.ttf' ].
	entry := TrueTypeExamples entryOfTheFirstInstalledTrueTypeFile.
	file
		ifNil: [ self assert: entry isNil ]
		ifNotNil: [
			self assert: entry class equals: TTFontCatalogueEntry.
			self assert: entry source equals: file.
			self assert: entry fontSourceName equals: file basename ]
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testTheOpenTypeFontOfTheExamplesCarriesCharstringsThisReaderCanRead [
	"openTypeFontPath means a font whose outlines this reader can read, which is a CFF table of
	 Type 2 charstrings. A .otf file can hold CFF2 instead, a format this reader does not read,
	 and answering such a file made every CFF example fail on the missing table rather than on
	 what the example means to show. The carried file is such a font, so this passes wherever a
	 checkout is; nil is still a correct answer in an image that has no checkout and no installed
	 font of that shape."

	| path directory |
	path := TrueTypeExamples openTypeFontPath.
	path ifNil: [ ^ self skip: TTReachableFonts noCffFontReachableReason ].
	directory := path asFileReference binaryReadStreamDo: [ :stream |
		             TTFontReader buildTableDirectory: stream contents offset: 0 ].
	self
		assert: (directory includesKey: 'CFF ')
		description: path , ' has no CFF table'
]

{ #category : 'tests' }
VGTrueTypeExamplesTest >> testTheOpenTypeFontOfTheExamplesIsTheOneThisRepositoryCarries [
	"The repository carries an .otf with a CFF table of Type 2 charstrings, so the CFF examples
	 and the OpenType gates no longer depend on what the machine running them happens to have
	 installed. The carried file therefore comes first, and the scan of the machine is the
	 fallback for an image that holds no checkout. A checkout that has lost the file fails here
	 rather than skipping: that is what keeps a carried font carried."

	| carried |
	carried := TrueTypeExamples repositoryFontPathNamed: 'SourceSerif4-Regular.otf'.
	carried ifNil: [
		^ self skip: 'There is no checkout of VectorGraphics in this image' ].
	self assert: carried exists description: 'the checkout has lost ' , carried pathString.
	self assert: TrueTypeExamples openTypeFontPath equals: carried fullName
]

{ #category : 'accessing' }
VGTrueTypeExamplesTest >> windowExampleMethods [
	"The examples that open a window, which a suite must not run: an error inside one opens a
	debugger and the process serving the call answers nothing."

	^ self allExampleMethods select: [ :each |
		  each selector beginsWith: self class windowExamplePrefix ]
]
