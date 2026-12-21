"
I test the one piece of class-side state this project owns: whether the font manager of this project is the one Bloc asks for its faces.

Installing is a global act. `AeFontManager class` keeps its manager in a class slot, and every consumer of a face reaches it through `AeFontManager globalInstance`, so a test that installs changes what the whole image draws with. I remember both slots in `setUp` — upstream's and ours — and write them back in `tearDown`, whatever the test did in between. That is why these tests live in a class of their own rather than in `VGFontManagerTest`, whose tests own nothing outside the manager they build.

Unit 3.5 of the font plan. The mechanism I test is temporary: 5.1 turns the installation on for the whole image, and 5.2 deletes it along with me.
"
Class {
	#name : 'VGFontManagerInstallationTest',
	#superclass : 'TestCase',
	#instVars : [
		'previousGlobalInstance',
		'previousInstalledInstance',
		'previousFontFamilyState',
		'previousSharedInstance'
	],
	#category : 'VectorGraphics-Bloc-Text-Tests-Tests',
	#package : 'VectorGraphics-Bloc-Text-Tests',
	#tag : 'Tests'
}

{ #category : 'running' }
VGFontManagerInstallationTest >> setUp [
	"Remember all three slots, and the three class variables of FontFamily an installation writes,
	 before a test writes any of them. The dictionary of families is copied, since a test that
	 registers a family would otherwise fill the very object tearDown puts back.
	 The shared manager is remembered as well as the installed one: a test that forgets it would
	 otherwise leave the next reader of fonts in this image to scan the machine again, which is
	 116 ms and the cost unit 3.11 removed."

	super setUp.
	previousGlobalInstance := VGFontManager managerUpstreamHolds.
	previousInstalledInstance := VGFontManager installedInstance.
	previousSharedInstance := VGFontManager hasDefaultFaces
		                          ifTrue: [ VGFontManager withDefaultFaces ].
	previousFontFamilyState := #( AvailableFamilies DefaultFamilyName
	                              DefaultPointSize ) collect: [ :name |
		                          (FontFamily classPool at: name) copy ]
]

{ #category : 'running' }
VGFontManagerInstallationTest >> tearDown [
	"Put the image back the way I found it, whichever way the test went. Upstream's slot is
	 written through the project's own writer, since uninstallGlobally would leave it at nil and
	 this image had a manager there before I ran. The two of ours are written directly, having no
	 writer of their own. FontFamily's three class variables go back by name, an installation
	 having written all three."

	(VGFontManager class slotNamed: #installedInstance)
		write: previousInstalledInstance
		to: VGFontManager.
	(VGFontManager class slotNamed: #sharedInstance)
		write: previousSharedInstance
		to: VGFontManager.
	VGFontManager restoreUpstreamManager: previousGlobalInstance.
	#( AvailableFamilies DefaultFamilyName DefaultPointSize )
		with: previousFontFamilyState
		do: [ :name :value | FontFamily classPool at: name put: value ].
	super tearDown
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testAFamilyNobodyHoldsFallsBackOnTheDefaultFaceOfTheManagerPosed [
	"A text names a family no manager holds, and a frame that raises inside the renderer loses the
	 window, so the fallback has to be a face that can draw. BAFontConverter >> faceFor: asks the
	 manager posed for the image and falls back on its default face, which is why installGlobally
	 poses a manager whose default face is set. Until unit 5.2 of the font plan the fallback was
	 made twice: a second time by VGFontFace class >> bytesForFamilyName:styleName:, which read
	 the bundled font when the registry could not name the family. That bridge is gone, so this
	 test is the one place the fallback is stated."

	| font face |
	VGFontManager installGlobally.
	font := BlFont new
		        familyName: 'No Such Family At All';
		        yourself.
	face := font asAeFTFace.
	self assert: face class equals: VGFontFace.
	self assert: face identicalTo: AeFontManager globalInstance defaultFace.
	self deny: face bytes isEmpty
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testAnImageThatInstalledNothingLeavesUpstreamsOwnManagerAlone [
	"My startUp: runs in every image where this package is loaded, installed or not, because a
	 session handler is registered once and cannot ask first. So it has to leave the slot alone
	 when I posed nothing in it: an image that draws with Alexandrie's manager keeps the
	 manager it built, and does not have it replaced by nil behind its back."

	| theirs |
	VGFontManager uninstallGlobally.
	theirs := AeFontManager globalInstance.
	VGFontManager startUp: true.
	self assert: AeFontManager globalInstance identicalTo: theirs.
	self assert: VGFontManager installedInstance isNil
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testDivingIntoARowOfTheInstallationViewOpensWhatTheRowIsAbout [
	"What a reader gets when a row of the Installation view is opened. The inspector dives into
	 selectedItem asInspectorModel and a view cannot change that, so a row of an Association
	 opens the Association, which tells a reader nothing he cannot already see. Each row answers
	 the model of its own value instead: the manager that is posed, or the boolean the question
	 was asked of."

	| rows |
	VGFontManager installGlobally.
	rows := (VGFontManager inspectorInstallation:
		         (SpPresenterBuilder newApplication: SpApplication new)) items.
	self
		assert: (rows collect: [ :each | each label ]) asArray
		equals: #( 'Installed manager' 'Upstream slot holds it'
			   'Default faces scanned' ).
	self
		assert: rows first asInspectorModel inspectedObject
		identicalTo: VGFontManager installedInstance.
	self assert: rows second asInspectorModel inspectedObject equals: true
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testForgettingTheDefaultFacesMakesTheNextReaderMeetTheMachineAgain [
	"The one door onto a machine whose fonts changed while this image ran. Forgetting is the
	 whole mechanism: the next reader builds a manager, which scans."

	| first second |
	first := VGFontManager withDefaultFaces.
	VGFontManager forgetDefaultFaces.
	self deny: VGFontManager hasDefaultFaces.
	second := VGFontManager withDefaultFaces.
	self assert: VGFontManager hasDefaultFaces.
	self deny: second identicalTo: first
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testInstallingGloballyPosesTheSharedManagerAndNotOneOfItsOwn [
	"Installing and posing reach the same object, so an image that drew a frame before it
	 installed pays nothing to install, and an image that installed pays nothing to draw."

	| installed posed |
	installed := VGFontManager installGlobally.
	posed := VGFontManager poseFacesOfThisProject: true during: [
		         VGFontManager managerUpstreamHolds ].
	self assert: installed identicalTo: VGFontManager withDefaultFaces.
	self assert: posed identicalTo: installed
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testInstallingRegistersTheCatalogueFamiliesAndPosesADefaultOnlyWhenNoneIsSet [
	"Installing makes the faces of the manager's catalogue reachable the other way too, through
	 FontFamily, which is what a consumer of the text classes asks. Three facts: every family
	 name of the catalogue is a registered family afterwards, an image with no default of its
	 own is given the family of the face the manager chose for itself, and a default already
	 chosen is left alone."
	| manager |
	FontFamily classPool at: #AvailableFamilies put: nil.
	FontFamily classPool at: #DefaultFamilyName put: nil.
	FontFamily classPool at: #DefaultPointSize put: nil.
	manager := VGFontManager installGlobally.
	self
		assertCollection: FontFamily familyNames asSet
		includesAll: manager familyNames asSet.
	self
		assert: FontFamily defaultFamilyName
		equals: manager defaultFace familyName.
	self assert: FontFamily defaultPointSize equals: 12.
	FontFamily defaultFamilyName: 'Fixture Sans' defaultPointSize: 42.
	VGFontManager installGlobally.
	self assert: FontFamily defaultFamilyName equals: 'Fixture Sans'.
	self assert: FontFamily defaultPointSize equals: 42
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testOurManagerSurvivesTheResetUpstreamPerformsAtEveryImageStart [
	"Upstream nils its global manager on every image start, at GUI priority 110, because the
	 faces it holds are handles into a FreeType library that the dead session owned. An
	 installation of ours has to be put back after that, or it would last exactly until the
	 next start of the image. So I register above 110 and write the manager back."

	VGFontManager installGlobally.
	AeFontManager startUp: true.
	VGFontManager startUp: true.
	self assert: AeFontManager globalInstance identicalTo: VGFontManager installedInstance.
	self assert: AeFontManager globalInstance class equals: VGFontManager
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testTheInstallationViewNamesWhatIsPosedAndAsksUpstreamForNothing [
	"The view a reader opens on the class itself, where the installation lives. It says what
	 this project posed, nothing about what upstream holds: asking AeFontManager globalInstance
	 would build a whole FreeType manager at the moment an inspector opens. What the posed
	 manager knows is its own State view's business, not this one's."

	| rowsBefore rowsAfter builder |
	builder := [ SpPresenterBuilder newApplication: SpApplication new ].
	VGFontManager uninstallGlobally.
	rowsBefore := (VGFontManager inspectorInstallation: builder value) items.
	self
		assert:
		(rowsBefore detect: [ :each | each label = 'Installed manager' ]) value
		equals: nil.
	VGFontManager installGlobally.
	rowsAfter := (VGFontManager inspectorInstallation: builder value) items.
	self
		assert:
		(rowsAfter detect: [ :each | each label = 'Installed manager' ]) value
		identicalTo: VGFontManager installedInstance.
	self assert:
		((AeFontManager class slotNamed: #globalInstance) read: AeFontManager)
			identicalTo: VGFontManager installedInstance
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testTheManagerPosedAnswersTheDefaultFamiliesUpstreamsOwnReadersAskFor [
	"What installGlobally poses has to be able to draw, because BAFontConverter >> faceFor:
	 falls back on the default face of whatever manager is posed for every family a text names
	 and nobody holds. Asked here through upstream's own two class-side readers, which is the
	 way the rest of the image asks. The two names are the families of the faces the manager
	 chose off this machine, so the test states the rule and not the font a given machine
	 happens to have installed."
	| manager |
	manager := VGFontManager installGlobally.
	self
		assert: AeFontManager defaultFontFamilyName
		equals: manager defaultFace familyName.
	self
		assert: AeFontManager defaultCodeFontFamilyName
		equals: manager defaultCodeFace familyName.
	self
		assert: AeFontManager globalInstance defaultFace class
		equals: VGFontFace
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testTheUpstreamSlotIsReadAndWrittenWithoutEverBuildingAManager [
	"The two readers every test and example of this project uses to save and put back the
	 manager Bloc asks for its faces. Three facts: the reader answers what the slot holds,
	 nil included, writing one back makes it what the slot holds, and neither of them sends
	 `globalInstance` — which is the whole point, since that getter builds a FreeType manager
	 just to say what was there."
	| posed |
	VGFontManager uninstallGlobally.
	self assert: VGFontManager managerUpstreamHolds equals: nil.
	VGFontManager installGlobally.
	posed := VGFontManager installedInstance.
	self assert: VGFontManager managerUpstreamHolds identicalTo: posed.
	VGFontManager restoreUpstreamManager: nil.
	self assert: VGFontManager managerUpstreamHolds equals: nil.
	VGFontManager restoreUpstreamManager: posed.
	self
		assert: ((AeFontManager class slotNamed: #globalInstance) read: AeFontManager)
		identicalTo: posed.
	#( #managerUpstreamHolds #restoreUpstreamManager: ) do: [ :selector |
		self deny:
			((VGFontManager class >> selector) messages includes: #globalInstance) ]
]

{ #category : 'tests' }
VGFontManagerInstallationTest >> testTwoPosesSeeTheSameManagerAndNotAScanEach [
	"Reproduces a defect unit 3.10 measured: posing the faces of this project built a manager
	 every time, and building one meets every font this machine has installed — 116 ms, which
	 was 86 per cent of what drawing the reference frame cost. The manager the pose installs is
	 one object for the image, so two poses answer the same one.
	 Identity is the whole assertion: a scan can only be reached by building a manager, so two
	 poses that answer one object have scanned once."

	| first second |
	first := VGFontManager poseFacesOfThisProject: true during: [
		         VGFontManager managerUpstreamHolds ].
	second := VGFontManager poseFacesOfThisProject: true during: [
		          VGFontManager managerUpstreamHolds ].
	self assert: first identicalTo: second
]
