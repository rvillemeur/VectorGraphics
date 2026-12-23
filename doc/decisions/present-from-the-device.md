# Presenting straight from the device

Sources, now deleted; read them with `git show` in the PharoVulkan repository at `79dfd52`: `VECTORCANVAS-PRESENT-PLAN.md`.

## Decided

- **It is a separate, opt-in route.** It breaks the `drainInto:` seam, since no pixel comes back to
  the host. It exists because the read-back and SDL's texture copy are host costs no shader removes.
- **The kernel is unchanged.** It writes its storage buffer, and `vkCmdCopyBufferToImage` moves that
  to the swapchain image. Cairo's ARGB32 on a little-endian machine is `B8G8R8A8_UNORM`, so nothing is
  converted and no storage image is needed.
- **The previous frame stays in the device buffer**, so damage rectangles still work.
- **Failover is decided before the window opens**, when the host is chosen.
- **Compute and presentation share one device.**
- **`VGVulkanDriverSdl2Host` exists for one test in Bloc.** `BlOSWindowSDL2Host class >> isSupported`
  compares the driver's class name. The three SDL2 hosts must partition the cases exactly.
- **Pose the driver with `PVVulkanDriver installDuring:`**, never with `install`, so the image gets its
  own driver back.

## What still costs

The largest cost of a draw is on the host: allocating the packed byte array and collecting it
afterwards, about 10 ms at 800 by 600.
