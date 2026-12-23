Extension { #name : 'AeFontManager' }

{ #category : '*VectorGraphics-Bloc-Text' }
AeFontManager class >> globalInstance: aManager [
	"Pose the manager every consumer of a face reaches, or nil to let the lazy getter build one again. An
	 extension of this project: Alexandrie keeps this slot for its own manager and offers no setter, and
	 VectorGraphics-Bloc installs a manager that reads fonts in Pharo instead of through FreeType."

	globalInstance := aManager
]
