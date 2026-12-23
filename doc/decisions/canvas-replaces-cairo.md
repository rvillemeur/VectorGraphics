# The canvas that stands in for Cairo

Sources, now deleted; read them with `git show` in the PharoVulkan repository at `79dfd52`: `VECTORCANVAS-PLAN.md`.

## Decided

- **The target is Alexandrie's Cairo layer**: `AeCairoContext`, `AeCairoSurface`, `AeCairoPattern`.
  `AeCanvas` is kept as a client of that layer; `VGCanvas` overrides only the methods that name a
  Cairo class.
- **The scope is what Bloc and `AeCanvas` really send.** `VGCairoInventory` reads it from the image.
- **Three rules hold the seam between recording and drawing.**
  1. A context records and never rasterises. The path in the list is an immutable value. The list is
     what lets a failed device frame be replayed in software.
  2. The paint format is frozen: a tag, a block of 32-bit floats, an optional table of 256 stops. A
     Pharo method and a shader both read it.
  3. No Vulkan type appears above the backend. A backend answers `fillSegments:paint:clip:operator:`,
     `blitSurface:at:paint:…` and `drainInto:`.
- **Software is the fallback, the device is the fast path.** `VGBackend class >> preferred` probes
  once and caches; a failed frame clears the cache. Tests force the backend they need. Failover is a
  whole frame.
- **Pixels reach the host in one copy.** The host lends an address and a stride. The engine writes its
  own buffer, then does one `memCopy`, which costs far less than writing external memory per pixel.
- **Text arrives as glyph indices.** Shaping stays HarfBuzz's.
- **The kernel handles two pixels an invocation.** One and four were measured slower.
- **FreeType objects live as long as the session.** Freeing a face from the finalisation process, after
  its library is gone, crashes the image. `VGAlexandrieFontLifetime` retains them.
- **A device session is stamped with its image run.** `startUp:` drops a stale one without releasing
  it: destroying a handle of a dead process crashes the image.

## The figures behind Bloc's default

Reference scene, whole frame, on an integrated Intel Gen11: 30.2 ms on the device route, 6.0 ms on
Cairo. The device is over a hundred times faster than this project's software route. What is left on
the device route is encoding (17 ms) more than dispatch (13 ms). Bloc's default therefore stays Cairo.
A discrete card needs its own measurement, because the read-back crosses a bus there.

## Refused or left out

- A smaller tile: it raises the cost of staging in workgroup memory.
- A frame split over two kernels: it breaks the rule of one queue submission a frame.
- Failover tile by tile.
- Encodings kept from frame to frame, keyed on the entry. It is the one large gain left, and it needs
  a cache invalidation design first.
- Shorter argument lists where Cairo dictates the selector. The critics on those are accepted.
