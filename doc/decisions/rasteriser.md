# The rasteriser and what the port dropped

Sources, now deleted; read them with `git show` at `1b463b5`: `doc/DEFECTS.md`, `doc/REVIEW-PLAN.md`, `doc/ARCHITECTURE-PLAN.md`.

## Decided

- **`VectorCanvas` is an `Object`, not a Morphic `Canvas`.** It rasterises paths onto a `Form`.
  Morphic is no target of this project, so a `Canvas` selector it does not answer is not a defect.
- **No morph identity.** Nothing in a Pharo image answers the id, and the buffer cost a write a pixel.
- **No loading of a font directory through Cuis's `DirectoryEntry`.** `TTFontCatalogue` does it on
  `FileReference`.
- **The conformance corpus and the benchmarks are library code**, in packages of their own, so they
  load without a suite.
- **An unsupported case raises a named error**, never `halt`.

## Left alone on purpose

- The long per-pixel blend methods and the many instance variables of the engines. They are the inner
  loop, where an extracted method costs a send a pixel.
- The selectors the two concrete engines share. They compute different pixel geometry, one coverage
  value against three; pulling them up would put a conditional in the inner loop.

## Missing, and not planned

The engine takes coordinates in the space of its `Form`. If a caller needs more, start with an offset
applied in the `basic…` layer, which every command crosses. A full affine transformation comes after,
with a decision on what smoothing means for the sub-pixel engine.
