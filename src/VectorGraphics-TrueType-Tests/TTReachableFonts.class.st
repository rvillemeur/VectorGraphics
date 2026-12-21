"
I answer, on my class side, which font with a `CFF ` table of Type 2 charstrings this image can reach, for the gates that read a real file rather than bytes of our own.

Since 2026-12-21 the repository carries `SourceSerif4-Regular.otf`, so the answer is that file wherever a checkout is, and a scan of the installed fonts only where there is none. The extension is not the answer for that scan — a `.otf` file can hold `CFF2` instead, a format this reader does not read, and `Cantarell-VF.otf` is such a font on the machine this was written on. An image that reaches neither makes a gate skip, and `noCffFontReachableReason` is the one sentence every such skip prints.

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
	 charstrings — or nil when it can reach none. The file the repository carries comes first and
	 the scan of the machine is the fallback; which of the two it is, is TrueTypeExamples class >>
	 openTypeFontPath's business and not a gate's."

	^ TrueTypeExamples openTypeFontPath ifNotNil: [ :path | path asFileReference ]
]
