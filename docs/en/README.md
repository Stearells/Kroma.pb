# Kroma documentation

**Fast, precise 2D graphics for PureBasic — one include, one surface, every output.**

[Русская версия](../ru/README.md) · [Getting started](getting-started.md) · [Architecture guide](guide.md) · [API reference](api.md) · [Repository](../../README.md)

> 🌐 **Online documentation:** <https://stearells.github.io/Kroma.pb/>

---

Kroma is an immediate-mode 2D graphics framework written entirely in PureBasic. It owns a 32-bit RGBA surface and a software rasterizer, then presents the same pixels through any native PureBasic drawing target. There is no DLL, no GPU state and no dependency outside the PureBasic standard library.

```purebasic
XIncludeFile "Kroma.pbi"

*img = Kroma::NewImage(640, 360, Kroma::#KROMA_WHITE)
*ctx = Kroma::Begin(*img)
Kroma::SetFillColor(Kroma::Color(94, 242, 214))
Kroma::FillRoundRect(40, 40, 300, 160, 24, 24)
*font = Kroma::NewFont("Segoe UI", 22, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*font)
Kroma::SetTextColor(Kroma::#KROMA_WHITE)
Kroma::DrawString("Hello, Kroma!", 40, 230)
Kroma::DestroyFont(*font)
Kroma::Finish(*ctx)

Kroma::SaveImageFile(*img, "hello.png")
Kroma::DestroyImage(*img)
```

## Why Kroma

- **One rendering model.** Primitives, paths, glyphs, gradients, masks and effects all rasterize into the same 32-bit RGBA buffer, producing identical pixels in every destination.
- **A complete 2D toolbox.** 298 public procedures: image processing, path construction, affine transforms, styled text, gradients, texture paints, masks, 28 effects, blend modes and practical SVG rendering.
- **Native PureBasic interoperability.** Import, export and blit PB images losslessly in both directions. Draw into `WindowOutput()`, `ScreenOutput()`, `SpriteOutput()`, `ImageOutput()`, `PrinterOutput()`, `CanvasOutput()` and `TextureOutput()`.
- **Predictable and testable.** 106 tests across 12 suites cover the public API. Every declared procedure also appears in the examples.
- **Cross-platform by construction.** PureBasic standard library only; no platform-specific graphics backend is required.

## Feature overview

| Area | What is included |
| --- | --- |
| Surfaces | RGBA images, reference counting, clipping, fast clears, pixel and buffer access, PB mirrors |
| Images | Load/save PNG, JPEG, BMP and other PB formats; clone, crop, flip, rotate, tile, trim, resize, nearest/bilinear/bicubic/Lanczos filtering, fit and cover |
| Pixels | `GetPixel`, `SetPixel`, bulk copies, RGB/alpha operations, diffing, average and dominant colour analysis |
| Drawing | Rectangles, rounded rectangles, shadows, circles, ellipses, rings, triangles, polygons, lines, arcs, pies, chords, stars, splines, arrows, grids, checkerboards |
| Paths | Move/line/quadratic/cubic/close, shape helpers, SVG path data, bounds, hit testing, sampling, length measurement |
| Paints | Solid colours, linear/radial/sweep/diamond gradients, up to 256 stops, pad/repeat/reflect spread, texture brushes, global alpha |
| Transforms | Affine matrices, translate/rotate/scale/skew, save/restore state, matrix decomposition and inversion |
| Text | Font handles, measurement, ascent/descent, alignment boxes, rotated strings, text on a path, glyph fills, anti-aliasing |
| Masks | 8-bit coverage masks from shapes, paths, images, alpha channels and gradients; blur, invert, combine, sample |
| Effects | Blur, Gaussian blur, glow, drop shadow, outline, sharpen, emboss, edge detect, pixelate, noise, vignette, colour adjustments, duotone, chromatic aberration, scanlines, halftone and more |
| SVG | Documents from strings, files or memory; shapes, groups, transforms, inherited styles, text and opacity |
| Outputs | Kroma images plus all seven native PB outputs with offset, alpha and smoothing options |
| Composition | 15 blend modes, coverage blending, transformed and rectangular blits, colour blending helpers |

![A dashboard rendered with Kroma](../web/assets/shots/12_dashboard.png)

## Documentation map

| Page | Contents |
| --- | --- |
| [Getting started](getting-started.md) | Requirements, project setup, first image, window output, PB interop, errors, tooling |
| [Architecture guide](guide.md) | Surfaces, contexts, transforms, state, paths, paints, text, images, masks, SVG, outputs, performance |
| [API reference](api.md) | All 298 procedures grouped by subsystem, plus 133 constants |
| [Online site](https://stearells.github.io/Kroma.pb/) | The same documentation as a searchable static site |

## Output targets

| Target | Entry point | Notes |
| --- | --- | --- |
| Kroma image | `Begin(*img)` | Direct rendering into the owned surface |
| Native PB image | `BeginImageOutput(image)` | 24- or 32-bit PB image |
| Window | `BeginWindow(window)` | Presents through `WindowOutput()` |
| Canvas gadget | `BeginCanvas(gadget)` | Presents through `CanvasOutput()` |
| Screen | `BeginScreen(width, height)` | Requires an open screen |
| Sprite | `BeginSprite(sprite)` | Requires the sprite subsystem |
| Printer | `BeginPrinter(width, height)` | Requires a print job |
| 3D texture | `BeginTexture(texture)` | Requires the 3D subsystem |

## Examples

Thirteen standalone programs live in `examples/` and save their output to `examples/out/`:

| # | Example | Focus |
| --- | --- | --- |
| 01 | `01_hello.pb` | Smallest complete render |
| 02 | `02_primitives.pb` | Every drawing primitive |
| 03 | `03_paths.pb` | Paths, curves, dashes and fill rules |
| 04 | `04_paints.pb` | Colours, gradients and textures |
| 05 | `05_images.pb` | The image processing toolbox |
| 06 | `06_effects.pb` | All 28 effects and masked effects |
| 07 | `07_text.pb` | Typography, alignment and text on a path |
| 08 | `08_masks.pb` | Masks, combinations and clipping |
| 09 | `09_svg.pb` | SVG files, strings and transforms |
| 10 | `10_blend.pb` | Every blend mode and blit variant |
| 11 | `11_outputs.pb` | Native PB output targets |
| 12 | `12_dashboard.pb` | A complete GUI-style dashboard |
| 99 | `99_api_tour.pb` | The full public API on one surface |

## Building and verification

```powershell
task test       # 12 suites, 106 tests
task build      # compile 13 examples
task examples   # run examples and refresh documentation screenshots
task bench      # 4 benchmarks
task docs       # regenerate web and Markdown API references
task verify     # test + build + bench
```

See the [repository README](../../README.md) for installation, project layout and license information.
