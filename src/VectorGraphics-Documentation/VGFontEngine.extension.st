Extension { #name : 'VGFontEngine' }

{ #category : '*VectorGraphics-Documentation' }
VGFontEngine class >> inspectorHandOffs: aBuilder [
	"Extension installed by this project''s documentation package: the Route tab beside this one
	 says what is posed right now, which is a fact about the image. This one says in which
	 order the layers of that route hand the work on, which is a fact about a run: it is the
	 recording VGFontRouteRecording keeps, of a Bloc space of text drawn headless through
	 this engine. The table is built by the recording, so the route is read one way only, and
	 the rows are the kept fixture, so opening the tab instruments nothing."

	<inspectorPresentationOrder: 2 title: 'Hand-offs'>
	^ VGFontRouteRecording fromFixture inspectorHandOffs: aBuilder
]

{ #category : '*VectorGraphics-Documentation' }
VGFontEngine class >> inspectorHandOffsContext: aContext [
	"Extension installed by this project''s documentation package: the recorded route is the
	 route this class poses, so the tab is offered where install is defined and not on a
	 subclass, which would show a route it did not pose. This is the rule the Route tab asks,
	 asked the same way: of the metaclass, since install is class-side."

	aContext active: (self class includesSelector: #install)
]
