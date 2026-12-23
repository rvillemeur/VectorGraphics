# How the project is cut into packages

Sources, now deleted; read them with `git show` at `1b463b5` in this repository: `doc/PACKAGE-SPLIT-PLAN.md`, `doc/P7-LOAD-PROOF.md`,
`doc/CANVAS-LOAD-PROOF.md`; and at `79dfd52` in PharoVulkan: `CANVAS-SPLIT-PLAN.md`,
`FONTS-LOAD-PLAN.md`, `VULKAN-DEP-PLAN.md`.

## Decided

- **A part loads, tests and is reused alone**: the font reader without the rasteriser, the rasteriser
  without fonts, a scaled font without a renderer, geometry without anything.
- **Glue between two parts is a package of its own.** `VectorGraphics-Text` holds extension methods
  only, so the engine and the font reader never name each other.
- **The canvas is three packages and a geometry leaf.** `VectorGraphics-Canvas` names no `Ae*` class.
  The `VGCairo` prefix stays on the classes, for what they replace.
- **`VGPath >> segmentsWithFillRule:` belongs to Canvas-Raster** as an extension, which keeps geometry
  a leaf.
- **Class tags are data.** `VGFrameProfile class >> stageByPackageAndTag` reads them: a class that
  moves takes its tag along.
- **The scan of names misses two kinds of edge**: a superclass, and an extension method on another
  package's class. The baseline declares those by hand.
- **Forty-six packages is the ceiling.**

## Pinned dependencies

- PharoVulkan: branch `main`, group `default`. It has no release and is developed alongside.
- Bloc: `master`.
- MuTalk: a release tag, because it rewrites production methods.
- ArchDoc and AlgoTrace: branch `main`.

One test holds the pins. A machine without a Vulkan driver loads the `dev` group.

## Proving a load

Load one group into a fresh image and compare the packages that arrive with those expected. A second
group loaded in the same image proves nothing, and Metacello may reuse the baseline already there.

## Refused

- A smaller split that kept one package for engine and paths: the font reader would drag the engine in.
- A fourth canvas package for the model: no client needs it alone.
