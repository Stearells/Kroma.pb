<p align="center">
  <img src="assets/logo.svg" width="112" height="112" alt="Kroma logo">
</p>

<h1 align="center">Kroma</h1>

<p align="center">
  <strong>Fast, precise 2D graphics for PureBasic — one include, one surface, every output.</strong>
</p>

<p align="center">
  <a href="https://stearells.github.io/Kroma.pb/"><img src="assets/docs-button-en.svg" width="248" height="52" alt="Open the documentation"></a>
</p>

<p align="center">
  <a href="README.ru.md">Русская версия</a> &nbsp;·&nbsp;
  <a href="docs/en/getting-started.md">Getting started</a> &nbsp;·&nbsp;
  <a href="docs/en/api.md">API reference</a> &nbsp;·&nbsp;
  <a href="#license">MIT license</a>
</p>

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
- **Predictable and testable.** 106 tests across 12 suites cover the public API. Every declared procedure also appears in the examples, which render real images rather than stubs.
- **Cross-platform by construction.** PureBasic standard library only; no platform-specific graphics backend is required.

## Feature overview

| Area | What is included |
| --- | --- |
| Surfaces | RGBA images, reference counting, clipping, fast clears, pixel and buffer access, PB mirrors |
| Images | Load/save PNG, JPEG, BMP and other PB formats; clone, crop, flip, rotate, tile, trim, resize, resample with nearest/bilinear/bicubic/Lanczos, fit and cover |
| Pixels | `GetPixel`, `SetPixel`, bulk copies, RGB/alpha operations, diffing, average and dominant colour analysis |
| Drawing | Rectangles, rounded rectangles, shadows, circles, ellipses, rings, triangles, polygons, lines, arcs, pies, chords, stars, splines, arrows, grids, checkerboards |
| Paths | Move/line/quadratic/cubic/close, rectangles, rounded rectangles, circles, ellipses, polygons, arcs, SVG path data, bounds, hit testing, sampling, length measurement |
| Paints | Solid colours, linear/radial/sweep/diamond gradients, up to 256 stops, pad/repeat/reflect spread, texture brushes, global alpha |
| Transforms | Affine matrices, translate/rotate/scale/skew, save/restore state, context transforms, matrix decomposition and inversion |
| Text | Font handles, measurement, ascent/descent, alignments, rotated strings, text boxes, text on a path, glyph fills, anti-aliasing |
| Masks | 8-bit coverage masks from rectangles, ellipses, paths, images (luminance), alpha channels and gradients; blur, invert, combine, sample |
| Effects | Blur, Gaussian blur, glow, drop shadow, outline, sharpen, emboss, edge detect, pixelate, noise, vignette, colour adjustments, duotone, chromatic aberration, scanlines, halftone and more |
| SVG | Documents from strings, files or memory; shapes, groups, transforms, inherited styles, text, fill rules and opacity |
| Outputs | Kroma images plus all seven native PB outputs, with output offset, alpha and smoothing options |
| Composition | 15 blend modes, coverage blending, transformed and rectangular blits, colour blending helpers |

## Requirements

- **PureBasic 6.0 or newer**. The test and benchmark runners default to the x64 FASM compiler at `C:\Program Files\PureBasic\Compilers\pbcompiler.exe`.
- Windows, macOS or Linux. The bundled PowerShell automation is written for Windows; the library itself is portable PureBasic.
- The matching PureBasic subsystem must be open before using screen, sprite or 3D texture output. Kroma enables the image encoders it needs.

## Installation

Copy `Kroma.pbi` and the whole `src/` directory into your project, keeping them together:

```text
MyProject/
  Kroma.pbi
  src/
  main.pb
```

Include the entry file once:

```purebasic
XIncludeFile "Kroma.pbi"

Kroma::Init()
; draw
Kroma::Shutdown()
```

`Kroma::Init()` is idempotent and constructors call it automatically. `Shutdown()` releases global fonts, scratch images and synchronization primitives, and can be followed by another `Init()`.

See the [getting started guide](docs/en/getting-started.md) for window output, PB image interop and error handling.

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

At `Finish`, Kroma synchronizes to a 32-bit PB mirror and presents with `DrawImage`. Unavailable backends fail cleanly with an error code instead of crashing.

## Examples

Thirteen standalone programs cover every declared procedure and save their output to `examples/out/`:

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

<p align="center">
  <img src="docs/web/assets/shots/12_dashboard.png" alt="A dashboard rendered with Kroma" width="720">
</p>

## Documentation

The repository documentation is written in Markdown so it reads directly on GitHub:

- [Documentation index](docs/README.md)
- [English documentation](docs/en/README.md)
  - [Getting started](docs/en/getting-started.md)
  - [Architecture guide](docs/en/guide.md)
  - [API reference](docs/en/api.md)
- [Русская документация](docs/ru/README.md)
  - [Начало работы](docs/ru/getting-started.md)
  - [Руководство по архитектуре](docs/ru/guide.md)
  - [Справочник API](docs/ru/api.md)

Web docs:

**🌐 <https://stearells.github.io/Kroma.pb/>**

The web search index and both Markdown API references are generated from `src/kroma_declare.pbi`, so they cannot drift from the declarations:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build_docs.ps1
```

## Testing and benchmarking

All test suites use `Libs/Testing.pb-main/Testing.pbi` and report `RESULT: OK` on success. Benchmarks use the harness in `bench/bench_common.pbi`.

```powershell
powershell -ExecutionPolicy Bypass -File tests/run.ps1
powershell -ExecutionPolicy Bypass -File bench/run.ps1
```

With [Task](https://taskfile.dev/) installed, the same jobs are available through `task`:

```powershell
task test       # compile and run 12 test suites
task build      # compile all 13 examples
task examples   # compile, run and refresh documentation shots
task bench      # run four benchmark programs
task docs       # regenerate the web and Markdown API references
task verify     # tests + build + benchmarks
```

## Project layout

```text
Kroma.pbi              public entry include
src/                   declarations and implementation
tests/                 12 suites, 106 tests, PowerShell runner
examples/              13 complete example programs
bench/                 benchmark harness and 4 benchmarks
assets/                SVG logo, generated buttons and content assets
docs/                  Markdown docs (en/ru) and the docs/web HTML site
scripts/               docs builder, example builder, asset generator
Taskfile.yml           test / build / examples / bench / docs / verify
```

## License

Kroma is released under the [MIT License](LICENSE). Copyright (c) 2026 Kroma contributors.
