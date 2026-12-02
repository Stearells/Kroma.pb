# Architecture guide

[Documentation index](README.md) · [Русская версия](../ru/guide.md) · [Getting started](getting-started.md) · [API reference](api.md)

Kroma is intentionally small at the API level and explicit underneath: one surface, one context, one rasterizer, and a small set of opaque handles.

> 🌐 **Online documentation:** <https://stearells.github.io/Kroma.pb/>

## Mental model

Everything begins with a `KImage`: a 32-bit RGBA buffer with a width, height, stride and reference count. A `KContext` binds a drawing state to that image and records paths, paints, clips and transforms. Commands are rasterized immediately into the surface; there is no retained scene graph and no deferred GPU command list.

```text
KImage -> KContext -> rasterizer -> surface -> backend
                              ^
                       path / paint / clip
```

Text, gradients, masks and effects all use the same surface. A mask is a byte-per-pixel buffer, not a second rendering path. A gradient is sampled per pixel through the current transform. An effect is a plain image operation with optional mask and rectangle parameters.

## Surface and pixels

Kroma's native pixel layout is `$AABBGGRR`, the same layout used by PureBasic's 32-bit images and by `RGBA()`. The low byte is red, the high byte is alpha. `Red()`, `Green()`, `Blue()` and `Alpha()` work directly on Kroma colours.

```purebasic
c = Kroma::Color(20, 140, 220, 200)   ; mostly opaque blue
Debug Red(c)                          ; 20
Debug Green(c)                        ; 140
Debug Blue(c)                         ; 220
Debug Alpha(c)                        ; 200
```

Use `GetPixel` and `SetPixel` for individual pixels, `ImagePixels` and `ImageStride` for direct access, and `ClearImage`, `CopyImageTo`, `CopyImageRect` and `GrabImageRect` for bulk work. Pixel writes are guarded by an image lock, so images can be shared between contexts on different threads as long as no single context is used concurrently.

## Contexts

`Begin` and the `Begin*` output functions create or reuse a context and make it current. `Finish` releases it and, for a backend, presents the result. Always pair them:

```purebasic
*ctx = Kroma::Begin(*img)
Kroma::Clear(Kroma::Color(12, 16, 30), *ctx)
Kroma::FillCircle(320, 180, 120, Kroma::Color(94, 242, 214), *ctx)
Kroma::Finish(*ctx)
```

Most procedures accept an optional `*ctx` argument. When omitted, they use the current context. Passing the context explicitly is recommended inside helper procedures: it keeps the active context stable when another `Begin` is used for an off-screen tile.

> **Off-screen composition.** `BeginOutput` creates a detached surface and a context for it. Draw, call `Flush` or `Finish`, and clone `ContextImage` before finishing if you need the pixels afterwards.

Useful lifecycle helpers: `CurrentContext`, `ContextImage`, `ContextWidth`, `ContextHeight`, `Flush` and `Present`.

## Coordinates and transforms

Coordinates are in pixels with the origin at the top-left and Y increasing downward. The context matrix is affine and includes translation, rotation, scale and skew. Transforms compose onto the current matrix:

```purebasic
Kroma::SaveState(*ctx)
Kroma::TranslateContext(400, 300)
Kroma::RotateContextDeg(18)
Kroma::ScaleContext(1.2, 0.8)
Kroma::FillRoundRect(-90, -50, 180, 100, 18, 18, Kroma::Color(90, 168, 255), *ctx)
Kroma::RestoreState(*ctx)
```

Use `GetTransform` to read the current matrix, `SetTransform` to install one, and `ResetTransform` to return to identity. The matrix helpers are pure value operations: `MatrixIdentity`, `MatrixTranslate`, `MatrixRotate`, `MatrixRotateDeg`, `MatrixScale`, `MatrixSkew`, `MatrixMultiply`, `MatrixInvert`, `MatrixDecompose` and `MatrixTransformPoint`.

When a path is transformed, stroke width is transformed as well. Clip paths are rasterized in device space, so a clipped region remains stable while the matrix changes.

## State and clipping

A context stores fill paint, stroke paint, text colour, font, blend mode, global alpha, line width, caps, joins, miter limit, dash pattern, fill rule, clip stack, output options and transform. `SaveState` / `RestoreState` push and pop that state.

```purebasic
Kroma::SaveState(*ctx)
Kroma::SetBlendMode(Kroma::#KROMA_BLEND_SCREEN, *ctx)
Kroma::SetGlobalAlpha(0.6, *ctx)
Kroma::BlitImage(*texture, 0, 0, 800, 600, 1.0, *ctx)
Kroma::RestoreState(*ctx)
```

There are two clip styles. Rectangular clipping is cheap and is set with `SetClipRect`; stack it with `PushClipRect` and `PopClip`. Path clipping builds a coverage mask and is set with `SetClipPath` or `PushClipPath`. `ClearClip` removes all clipping.

Line options are independent of geometry: `SetLineCap`, `SetLineJoin`, `SetMiterLimit`, `SetDash`, `SetDashPattern` and `ClearDash`.

## Paths

`KPath` is the central geometry type. It holds move, line, quadratic, cubic and close commands; basic shapes are appended as path segments.

```purebasic
*p = Kroma::NewPath()
Kroma::PathMoveTo(*p, 40, 40)
Kroma::PathLineTo(*p, 300, 40)
Kroma::PathCubicTo(*p, 360, 40, 360, 220, 300, 220)
Kroma::PathLineTo(*p, 40, 220)
Kroma::PathClose(*p)

Kroma::SetFillColor(Kroma::Color(94, 242, 214, 180), *ctx)
Kroma::FillShape(*p, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::#KROMA_WHITE, *ctx)
Kroma::SetStrokeWidth(3.0, *ctx)
Kroma::StrokeShape(*p, Kroma::#KROMA_CURRENT, 3.0, *ctx)
Kroma::FreePath(*p)
```

Shape helpers include `PathAddRect`, `PathAddRoundRect`, `PathAddCircle`, `PathAddEllipse`, `PathAddPolygon`, `PathAddArc`, `PathArcTo` and `PathAddPath`. Introspection is available through `PathBounds`, `PathContains`, `PathPointAt`, `PathTotalLength`, `PathIsEmpty` and `PathTransform`. `PathFromSVG` parses an SVG path data string.

Fills use the non-zero rule by default. Switch with `SetFillRule(#KROMA_FILL_EVENODD)`. Stroke geometry is generated as a union of closed polygons and filled with the non-zero rule, which produces stable joins and caps at any width.

## Paints and gradients

Fill and stroke paints can be solid colours, gradients or textures. Gradient objects are configured once and then installed with `SetFillGradient` or `SetStrokeGradient`:

```purebasic
*g = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*g, 0.00, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*g, 0.55, Kroma::Color(90, 168, 255))
Kroma::GradientAddStop(*g, 1.00, Kroma::Color(176, 107, 255))
Kroma::GradientSetLinear(*g, 0, 0, 800, 600)
Kroma::GradientSetSpread(*g, Kroma::#KROMA_SPREAD_REFLECT)
Kroma::SetFillGradient(*g, *ctx)
Kroma::FillRoundRect(40, 40, 720, 520, 28, 28, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*g)
```

The four gradient types are linear, radial, sweep and diamond. `GradientSetOpacity` multiplies the stops, `GradientSetSpread` selects pad, repeat or reflect, and `GradientClearStops` / `GradientStopCount` manage the stop list.

Textures are ordinary Kroma images sampled through the current transform. `SetFillTexture` and `SetStrokeTexture` install them. Texture coordinates wrap by source-image size, which produces tiled brushes without a separate paint mode.

## Drawing primitives

The drawing layer covers more than the PureBasic 2D Drawing and VectorDrawing commands. Alongside rectangles, rounded rectangles, circles, ellipses, triangles, polygons, lines, arcs, pies, chords and rings you get stars, grids, checkerboards, splines, arrows, shadow rectangles and path-based shapes.

| Family | Examples |
| --- | --- |
| Rectangles | `FillRect`, `StrokeRect`, `FillRoundRect`, `StrokeRoundRect`, `FillShadowRect` |
| Circular | `FillCircle`, `StrokeCircle`, `FillEllipse`, `StrokeEllipse`, `FillRing`, `StrokeRing` |
| Angular | `DrawArc`, `FillPie`, `FillChord`, `FillStar`, `StrokeStar` |
| Polygons | `FillTriangle`, `StrokeTriangle`, `FillPolygon`, `StrokePolygon`, `DrawPolyline` |
| Curves | `DrawCubic`, `DrawQuadratic`, `DrawSpline`, `DrawArrow` |
| Patterns | `FillGrid`, `FillCheckerboard`, `FillShape`, `StrokeShape`, `DrawShape` |

All primitives honour the current fill/stroke paint, transform, clip, blend mode, global alpha, dashes and line options.

## Text

Fonts are created with `NewFont(name, size, flags)`; an empty name uses the default family. The font is a handle: set it on a context with `SetFont` and release it with `DestroyFont` when done. `CloneFont`, `GetFont` and `FontInfo` support shared or inspected fonts.

```purebasic
*title = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*title, *ctx)
Kroma::SetTextColor(Kroma::Color(240, 248, 255), *ctx)
Kroma::DrawString("Rendered by Kroma", 40, 40, Kroma::#KROMA_CURRENT, *ctx)

Debug Kroma::MeasureTextWidth("Rendered by Kroma", *title)
Debug Kroma::MeasureTextHeight("Rendered by Kroma", *title)
```

Text placement options include `DrawStringRotated`, `DrawStringBox` with horizontal and vertical alignment, `DrawStringOnPath`, and `FillString` which paints glyphs with the current fill paint instead of a solid text colour. Use `SetTextAlign`, `SetTextAntialias`, `TextAscent` and `TextDescent` for finer control.

Glyph coverage is cached per context. PB's native text engine returns an opaque rectangle with alpha 255, so Kroma derives coverage from the luminance of the RGB channels rather than the alpha channel.

## Images and effects

Images can be scaled, cropped, flipped, rotated, tiled, trimmed and composited. Scaling offers nearest, bilinear, bicubic and Lanczos filters through `#KROMA_FILTER_*`. `ScaleImageFit` and `ScaleImageCover` implement the two common layout policies.

```purebasic
*thumb = Kroma::CloneImage(*photo)
Kroma::ScaleImageCover(*thumb, 320, 200, Kroma::#KROMA_FILTER_BICUBIC)
*clip = Kroma::NewPath()
Kroma::PathAddRoundRect(*clip, 0, 0, 320, 200, 18, 18)
Kroma::SetClipPath(*clip, *ctx)
Kroma::BlitImage(*thumb, 0, 0, 320, 200, 1.0, *ctx)
Kroma::ClearClip(*ctx)
Kroma::FreePath(*clip)
Kroma::DestroyImage(*thumb)
```

Effects are in-place image operations with optional mask and rectangle parameters. The high-level functions include `Blur`, `GaussianBlur`, `Grayscale`, `Sepia`, `Invert`, `AdjustBrightness`, `AdjustContrast`, `AdjustSaturation`, `HueRotate`, `AdjustTemperature`, `Tint`, `Threshold`, `Posterize`, `GammaCorrection`, `Levels`, `Sharpen`, `Emboss`, `EdgeDetect`, `Pixelate`, `AddNoise`, `Vignette`, `Colorize`, `Duotone`, `Glow`, `DropShadow`, `Outline`, `ChromaticAberration`, `Scanlines` and `Halftone`.

`ApplyEffect` exposes the same catalogue through a numeric `#KROMA_EFFECT_*` constant, which is useful for effect browsers and undo stacks. `ImageDiff`, `ImageDiffRect`, `ImageAverageColor`, `ImageDominantColor` and `ImageCountOpaque` support comparison and analysis.

## Masks

A `KMask` is an 8-bit coverage buffer. It can be filled by rectangles, ellipses and paths, converted from an image's luminance or alpha channel, blurred, inverted, combined with another mask and sampled per pixel.

```purebasic
*mask = Kroma::NewMask(512, 512, 0)
Kroma::MaskFillEllipse(*mask, 256, 256, 220, 220, 255)
Kroma::MaskBlur(*mask, 12.0)
Kroma::MaskCombine(*mask, *other, Kroma::#KROMA_MASK_MULTIPLY)

Kroma::Grayscale(*image, 1.0, *mask, 0)   ; apply through the mask
Kroma::FreeMask(*mask)
```

`MaskFromImage` uses perceptual luminance (299/587/114), while `MaskFromAlpha` reads only the alpha channel. `MaskGradient` stamps a gradient, `MaskBits` exposes the buffer, and `MaskWidth` / `MaskHeight` report its size.

## SVG

Kroma parses SVG from a string, a file or memory and renders it into any image. `GetSVGSize` reads the document dimensions; `RenderSVG` draws at a chosen position, size and opacity.

```purebasic
svg$ = "<svg xmlns='http://www.w3.org/2000/svg' width='240' height='120'>" +
       "<rect x='8' y='8' width='224' height='104' rx='24' fill='#5ef2d6'/>" +
       "<text x='120' y='68' text-anchor='middle' font-size='24' fill='#09101e'>Kroma</text>" +
       "</svg>"
Kroma::RenderSVG(*img, svg$, 0, 0, 240, 120)
```

The renderer supports containers (`svg`, `g`, `a`, `symbol`), `rect`, `circle`, `ellipse`, `line`, `polyline`, `polygon`, `path` and `text`, plus translation, scale, rotation, skew and matrix transforms. Fill, stroke, stroke width, opacity, fill/stroke opacity and fill rules are inherited through the tree. Text honours `text-anchor`, `font-family`, `font-weight` and `font-style`.

`RenderSVG` always targets the image you pass. It pushes its own context, draws, then restores the caller's context, so it is safe to call while another context is active.

## Outputs and interop

Backends share the same surface. At `Finish`, Kroma synchronizes its buffer to a 32-bit PureBasic mirror and uses the matching `DrawImage` call:

| Function | Backend call |
| --- | --- |
| `BeginWindow(window)` | `WindowOutput()` |
| `BeginCanvas(gadget)` | `CanvasOutput()` |
| `BeginScreen(width, height)` | screen foreground |
| `BeginSprite(sprite)` | `SpriteOutput()` |
| `BeginImageOutput(pbImage)` | `ImageOutput()` |
| `BeginPrinter(width, height)` | printer vector unit |
| `BeginTexture(texture)` | 3D texture surface |

`SetOutputOffset`, `SetOutputAlpha` and `SetOutputSmoothing` tune presentation. A backend that is not available (for example a printer with no print job, or a texture with no 3D engine) fails predictably and reports `LastError`.

## Performance and threads

The rasterizer uses four vertical subsamples per pixel and analytic horizontal coverage. Fills and strokes are clipped to the surface bounds before any pixel work. Paths are flattened adaptively from control-polygon length, and glyphs are cached per context.

- Reuse contexts when redrawing the same target; reuse images instead of recreating them per frame.
- Prefer `FillRect` for solid rectangles; it has a fast path that skips coverage generation.
- Cache gradients, paths and fonts where possible. Constructing them per frame is legal but unnecessary.
- Run independent contexts on different threads; never share one context between threads.
- Image-level locks protect pixel access and reference counts. Native PureBasic calls are serialized internally.

> **Benchmarks.** The `bench/` programs measure colour math, matrices, path measurement, masks, fills, strokes, gradients, image filters, encoding and compositing. Run them on the same machine for relative numbers.

## Limits and guarantees

- At most `#KROMA_MAX_STOPS` (256) gradient stops and `#KROMA_MAX_DASHES` (32) dash entries per context.
- Public failures return `0` and set a per-call error; no exceptions are used.
- Every wrapper must be destroyed exactly once. `RetainImage` creates a second wrapper around the same pixels; both wrappers need one `DestroyImage` each.
- Contexts are not thread-safe individually. Images are reference-counted and locked.
- SVG support is deliberately a practical subset, not a full browser engine: no embedded CSS, scripts, filters or external resources.

See the [API reference](api.md) for every signature, or run `examples/99_api_tour.pb` to exercise the whole public surface in one image.
