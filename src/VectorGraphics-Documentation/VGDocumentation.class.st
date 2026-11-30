"
I am this project's declaration that it is documented by ArchDoc.

I hold no state and I am never instantiated. I subclass ArchDocProject and answer, on my class side, the package prefix every package of this project shares; ArchDoc finds me through allSubclasses, so nothing registers me.

The four project-wide tabs on Pharo's `Package` — *Neighbours*, the project with one package filled apart from the rest; *Components*, the parts a component map claims; *Architecture*, the declarations of the package drawn class by class; and *Where to start*, those classes in reading order with the entry points the package's manifest declares at the head — belong to ArchDoc itself, not to this package. A method on Pharo's `Package` exists once in an image, so a second documented project loaded beside this one would collide with a copy rather than add one. This project's own package keeps the tab a project cannot share: *Object graph*, on `VGScaledFont` and on `VGFontManager`, which walks a live object rather than a declaration.

The declarations themselves live on the font classes as pragmas of symbols, and the entry points on each package's manifest as a class-side `archDocEntryPoints`, so the font packages depend on nothing new; reading them is ArchDoc's work, and drawing them is Roassal's.

Key method: `VGDocumentation class >> packagePrefix`, which the gate of the project-wide tabs asks so that a reader of Pharo's own packages is offered nothing.
"
Class {
	#name : 'VGDocumentation',
	#superclass : 'ArchDocProject',
	#category : 'VectorGraphics-Documentation',
	#package : 'VectorGraphics-Documentation'
}

{ #category : 'declaring' }
VGDocumentation class >> packagePrefix [
	"The name every package of this project begins with. ArchDoc reads it through
	 ArchDocProject class >> projects, and the tabs it installs on Pharo's own Package class are
	 offered for these packages alone."

	^ 'VectorGraphics'
]
