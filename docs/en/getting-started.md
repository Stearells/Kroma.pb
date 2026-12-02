# Getting started

[Documentation index](README.md) · [Русская версия](../ru/getting-started.md) · [Architecture guide](guide.md) · [API reference](api.md)

Kroma is a single include and a module. There is nothing to install, no DLL to copy and no graphics driver to configure.

> 🌐 **Online documentation:** <https://stearells.github.io/Kroma.pb/>

## Requirements

- **PureBasic 6.0 or newer.** The bundled runners default to the x64 FASM compiler at `C:\Program Files\PureBasic\Compilers\pbcompiler.exe`.
- Windows, macOS or Linux. The static documentation and PowerShell automation are developed on Windows; the library itself is portable PureBasic.
- The matching PureBasic subsystem must be open before using screen, sprite or 3D texture output.
- Image encoders you use are enabled by Kroma automatically.

Kroma uses only the PureBasic standard library. It does not wrap NanoVG, Cairo, Skia or any native toolkit; the rasterizer, path flattening, text coverage, mask sampling and filters are implemented in PureBasic.

## Add Kroma to a project

Copy `Kroma.pbi` and the whole `src/` directory into your project, keeping them together:

```text
MyProject/
  Kroma.pbi
  src/
    kroma_declare.pbi
    kroma_module.pbi
    ...
  main.pb
```

Include the entry file once at the top of your program:

```purebasic
XIncludeFile "Kroma.pbi"

Kroma::Init()
; ... draw ...
Kroma::Shutdown()
```

`Kroma::Init()` is idempotent and is called automatically by every constructor. `Shutdown()` releases the global font, scratch images and synchronization primitives; the library can be initialized again afterwards.

## Your first image

A `KImage` is an opaque wrapper around a 32-bit RGBA surface. Create one, begin a context, draw, finish, save and destroy it:

```purebasic
XIncludeFile "Kroma.pbi"

Kroma::Init()

*img = Kroma::NewImage(640, 360, Kroma::Color(12, 16, 30))
If *img = 0
  Debug "create failed: " + Kroma::LastErrorText()
  End
EndIf

*ctx = Kroma::Begin(*img)
Kroma::SetFillColor(Kroma::Color(94, 242, 214))
Kroma::FillRoundRect(40, 40, 260, 140, 22, 22)
Kroma::SetStrokeColor(Kroma::Color(90, 168, 255))
Kroma::SetStrokeWidth(3.0)
Kroma::StrokeRoundRect(40, 40, 260, 140, 22, 22)

*font = Kroma::NewFont("Segoe UI", 20, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*font)
Kroma::SetTextColor(Kroma::#KROMA_WHITE)
Kroma::DrawString("Hello, Kroma!", 62, 100)
Kroma::DestroyFont(*font)

Kroma::Finish(*ctx)

Kroma::SaveImageFile(*img, "hello.png")
Kroma::DestroyImage(*img)
Kroma::Shutdown()
```

`Finish` returns `1` on success. For an image context it releases the context; for a backend such as a window it also presents the surface.

> **Convenience colours.** Drawing procedures accept `#KROMA_CURRENT` to reuse the colour or paint that is already set. This is why `DrawString(text, x, y)` works without passing a colour.

## Draw to a window

Every native PureBasic output has a `Begin*` entry point. Sizes default to the target's current size when omitted:

```purebasic
If OpenWindow(0, 0, 0, 900, 600, "Kroma window", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
  *ctx = Kroma::BeginWindow(0)
  Kroma::Clear(Kroma::Color(10, 13, 24), *ctx)

  *g = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(*g, 0.0, Kroma::Color(94, 242, 214))
  Kroma::GradientAddStop(*g, 1.0, Kroma::Color(90, 168, 255))
  Kroma::GradientSetLinear(*g, 40, 40, 860, 560)
  Kroma::SetFillGradient(*g, *ctx)
  Kroma::FillRoundRect(40, 40, 820, 520, 32, 32, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FreeGradient(*g)

  Kroma::Finish(*ctx)     ; presents the surface through WindowOutput()
  Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
EndIf
```

To redraw a frame, call `BeginWindow` again. Contexts are lightweight but keep their own coverage buffers and glyph cache, so reuse is cheap and allocation is bounded.

## Native PB images

Kroma and PureBasic images share the same 32-bit colour layout. Conversion is lossless and works in both directions:

```purebasic
; PB -> Kroma
pb = LoadImage(#PB_Any, "photo.png")
*kroma = Kroma::NewImageFromPB(pb)

; Kroma -> PB (new image)
pbOut = Kroma::CopyToPBImage(*kroma)

; Kroma -> PB (existing image)
pbTarget = CreateImage(#PB_Any, 640, 360, 32)
Kroma::CopyToPBImage(*kroma, pbTarget)
```

You can also draw a Kroma image into any active PureBasic drawing target with `BlitImage` while a context is bound to that target. `GetPixel`, `SetPixel`, `CopyFromPBImage` and `CopyToPBImage` complete the bridge.

## Errors and state

Public functions return `0` on failure and set a thread-local error code. `LastError()` returns the code, `LastErrorText()` returns a stable description, and `ClearError()` resets the channel.

```purebasic
*path = Kroma::PathFromSVG("M 0 0 L")
If *path = 0
  Select Kroma::LastError()
    Case Kroma::#KROMA_ERROR_SVG
      Debug "The path data could not be parsed."
    Default
      Debug Kroma::LastErrorText()
  EndSelect
  Kroma::ClearError()
EndIf
```

| Code | Meaning |
| --- | --- |
| `#KROMA_OK` | No error. |
| `#KROMA_ERROR_INVALID_ARGUMENT` | A parameter is outside the accepted range. |
| `#KROMA_ERROR_INVALID_HANDLE` | A wrapper is null, destroyed or not a Kroma handle. |
| `#KROMA_ERROR_STATE` | No active context, or the target is not in the required state. |
| `#KROMA_ERROR_IO` | A file could not be read or written. |
| `#KROMA_ERROR_DECODE` | An image or SVG could not be decoded. |
| `#KROMA_ERROR_UNSUPPORTED` | The requested backend or format is unavailable. |

## Build, test, benchmark

The repository ships PowerShell drivers used by the Taskfile. On Windows:

```powershell
task test       # compile and run all 12 test suites
task build      # compile every example
task examples   # compile and run all examples, saving PNGs
task bench      # run the four benchmark programs
task docs       # regenerate the web and Markdown API references
task verify     # test + build + bench
```

Without `task`, call the scripts directly:

```powershell
powershell -ExecutionPolicy Bypass -File tests/run.ps1
powershell -ExecutionPolicy Bypass -File scripts/build_examples.ps1
powershell -ExecutionPolicy Bypass -File bench/run.ps1
```

Compile a single example with the x64 FASM compiler:

```powershell
& "C:\Program Files\PureBasic\Compilers\pbcompiler.exe" examples\01_hello.pb /OUTPUT examples\01_hello.exe /CONSOLE
.\examples\01_hello.exe
```

## Where next

- [Architecture guide](guide.md) — contexts, paths, paints, masks, effects, SVG and the output pipeline in depth.
- [API reference](api.md) — all 298 procedures with signatures, grouped by subsystem.
- [Repository README](../../README.md) — installation summary, examples and license.
