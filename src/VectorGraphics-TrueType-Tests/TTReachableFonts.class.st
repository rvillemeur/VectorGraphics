"
I answer, on my class side, which font with a `CFF ` table of Type 2 charstrings this image can reach, for the gates that read a real file rather than bytes of our own.

Which file that is, and why the extension alone does not decide it, is `TrueTypeExamples class >> openTypeFontPath`'s business; I pass its answer on. An image that reaches no such font makes a gate skip, and `noCffFontReachableReason` is the one sentence every such skip prints.

I hold no state and nobody instantiates me. The lookup itself lives in `TrueTypeExamples class`, because the examples ask the same question and an example package may not name a test one.
"
Class {
	#name : 'TTReachableFonts',
	#superclass : 'Object',
	#category : 'VectorGraphics-TrueType-Tests-Fixtures',
	#package : 'VectorGraphics-TrueType-Tests',
	#tag : 'Fixtures'
}

{ #category : 'accessing' }
TTReachableFonts class >> noCffFontInstalledReason [
	"Why a gate on a real OpenType font skips, said once for every gate that skips. It names what
	 to carry rather than what is absent, because the gate re-arms by itself once the file is in
	 the repository."

	^ 'no installed font holds a CFF table; carry one in the repository to run this'
]

{ #category : 'accessing' }
TTReachableFonts class >> noCffFontReachableReason [
	"Why a gate on a real OpenType font skips, said once for every gate that skips. Since the
	 repository carries SourceSerif4-Regular.otf, a skip means this image can reach neither the
	 carried file nor an installed font of that shape, which is what an image loaded from
	 Metacello on a machine with no such font looks like."

	^ 'this image reaches no font with a CFF table: it holds no checkout carrying '
	  , 'SourceSerif4-Regular.otf, and no installed font has one'
]

{ #category : 'accessing' }
TTReachableFonts class >> openTypeFontFile [
	"The font this image can reach whose outlines this reader can read — a CFF table of Type 2
	 charstrings — or nil when it can reach none. Which file that is, and why, is
	 TrueTypeExamples class >> openTypeFontPath's business and not a gate's."

	^ TrueTypeExamples openTypeFontPath ifNotNil: [ :path | path asFileReference ]
]
