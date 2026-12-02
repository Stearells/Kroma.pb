# Справочник API

Все публичные процедуры находятся в модуле `Kroma`. Этот файл генерируется из [src/kroma_declare.pbi](../../src/kroma_declare.pbi), поэтому всегда соответствует подключаемому файлу.

> 🌐 [Онлайн-версия документации](https://stearells.github.io/Kroma.pb/)
>
> [English version](../en/api.md) · [Начало работы](getting-started.md) · [Руководство](guide.md)

## Соглашения

При ошибке функции возвращают `0` и устанавливают `LastError()`. Необязательный `*ctx` по умолчанию означает текущий контекст.

Суффиксы типов PureBasic: `.i` — integer, `.l` — 32-битный цвет, `.d` — double, `.s` — строка, `.q` — 64-битное целое. Указатели начинаются с `*`.

## Функции

Всего процедур: **298** в **14** категориях.

### Core / runtime

```purebasic
Init()
Shutdown()
Version() -> s
LastError() -> i
LastErrorText() -> s
ClearError()
NowMicroseconds() -> q
```

### Color helpers

```purebasic
Color(r.i, g.i, b.i, a.i = 255) -> l
ColorHex(hex.s, a.i = 255) -> l
ColorWithAlpha(color.l, a.i) -> l
ColorLerp(fromColor.l, toColor.l, t.d) -> l
ColorMultiply(color.l, factor.d) -> l
ColorLighten(color.l, amount.d) -> l
ColorDarken(color.l, amount.d) -> l
ColorSaturate(color.l, amount.d) -> l
ColorDesaturate(color.l, amount.d) -> l
ColorGrayscale(color.l) -> l
ColorLuminance(color.l) -> d
ColorFromHSL(h.d, s.d, l.d, a.i = 255) -> l
ColorToHSL(color.l, *hsl.KColorHSL)
ColorBlendOver(bottom.l, top.l) -> l
ColorRandom() -> l
ColorEqual(a.l, b.l) -> i
```

### Geometry helpers

```purebasic
MakePoint(x.d, y.d, *out.KPoint) -> i
MakeSize(w.d, h.d, *out.KSize) -> i
MakeRect(x.d, y.d, w.d, h.d, *out.KRect) -> i
MakeMatrix(a.d, b.d, c.d, d.d, e.d, f.d, *out.KMatrix) -> i
PointDistance(x1.d, y1.d, x2.d, y2.d) -> d
PointDistanceSquared(x1.d, y1.d, x2.d, y2.d) -> d
PointInRect(*pt.KPoint, *rect.KRect) -> i
RectIsEmpty(*rect.KRect) -> i
RectContains(*rect.KRect, x.d, y.d) -> i
RectIntersect(*a.KRect, *b.KRect, *out.KRect) -> i
RectUnion(*a.KRect, *b.KRect, *out.KRect) -> i
RectInflate(*rect.KRect, dx.d, dy.d) -> i
RectOffset(*rect.KRect, dx.d, dy.d) -> i
RectClamp(*rect.KRect, *bounds.KRect, *out.KRect) -> i
MakeRectFromPoints(x1.d, y1.d, x2.d, y2.d, *out.KRect) -> i
RectNormalize(*rect.KRect) -> i
```

### Matrices

```purebasic
MatrixIdentity(*m.KMatrix) -> i
MatrixCopy(*src.KMatrix, *dst.KMatrix) -> i
MatrixTranslate(*m.KMatrix, tx.d, ty.d) -> i
MatrixScale(*m.KMatrix, sx.d, sy.d) -> i
MatrixRotate(*m.KMatrix, radians.d) -> i
MatrixRotateDeg(*m.KMatrix, degrees.d) -> i
MatrixSkew(*m.KMatrix, kx.d, ky.d) -> i
MatrixMultiply(*a.KMatrix, *b.KMatrix, *out.KMatrix) -> i
MatrixInvert(*m.KMatrix, *out.KMatrix) -> i
MatrixTransformPoint(*m.KMatrix, x.d, y.d, *out.KPoint) -> i
MatrixTransformRect(*m.KMatrix, *rect.KRect, *out.KRect) -> i
MatrixDecompose(*m.KMatrix, *translation.KPoint, *scale.KPoint, *rotation.KDoubleRef) -> i
MatrixIsIdentity(*m.KMatrix) -> i
```

### Images

```purebasic
NewImage(width.i, height.i, color.l = #KROMA_TRANSPARENT) -> i
NewImageFromPB(pbImage.i) -> i
LoadImageFile(path.s) -> i
LoadImageMemory(*buffer, size.i) -> i
CloneImage(*img.KImage) -> i
DestroyImage(*img.KImage) -> i
RetainImage(*img.KImage) -> i
GetImageWidth(*img.KImage) -> i
GetImageHeight(*img.KImage) -> i
GetImageDepth(*img.KImage) -> i
ImageHasAlpha(*img.KImage) -> i
ImageInfo(*img.KImage, *info.KImageInfo) -> i
ImagePixels(*img.KImage) -> i
ImageStride(*img.KImage) -> i
GetPixel(*img.KImage, x.i, y.i) -> l
SetPixel(*img.KImage, x.i, y.i, color.l) -> i
BlendPixelAt(*img.KImage, x.i, y.i, color.l, alpha.i = 255, mode.i = #KROMA_BLEND_NORMAL) -> i
ClearImage(*img.KImage, color.l = #KROMA_TRANSPARENT)
CopyImageTo(*dst.KImage, *src.KImage, x.i = 0, y.i = 0) -> i
CopyImageRect(*dst.KImage, *src.KImage, srcX.i, srcY.i, srcW.i, srcH.i, dstX.i, dstY.i) -> i
GrabImageRect(*img.KImage, x.i, y.i, width.i, height.i) -> i
SaveImageFile(*img.KImage, path.s, format.i = #KROMA_FORMAT_AUTO, quality.i = 7) -> i
EncodeImageToMemory(*img.KImage, format.i = #KROMA_FORMAT_PNG, quality.i = 7, *size.KIntRef = 0) -> i
FreeEncodedMemory(*buffer)
CopyToPBImage(*img.KImage, pbImage.i = -1) -> i
CopyFromPBImage(pbImage.i) -> i
ImageBounds(*img.KImage, *out.KRect) -> i
ImageAverageColor(*img.KImage) -> l
ImageDominantColor(*img.KImage, *outCount.KIntRef = 0) -> l
ImageCountOpaque(*img.KImage) -> i
ImageHasTransparency(*img.KImage) -> i
ImageDiff(*a.KImage, *b.KImage) -> i
ImageDiffRect(*a.KImage, *b.KImage, *rect.KRect) -> i
```

### Image transforms

```purebasic
ScaleImage(*img.KImage, width.i, height.i, filter.i = #KROMA_FILTER_BICUBIC) -> i
ScaleImageFit(*img.KImage, maxWidth.i, maxHeight.i, filter.i = #KROMA_FILTER_BICUBIC) -> i
ScaleImageCover(*img.KImage, width.i, height.i, filter.i = #KROMA_FILTER_BICUBIC) -> i
ResizeCanvas(*img.KImage, width.i, height.i, offsetX.i = 0, offsetY.i = 0, color.l = #KROMA_TRANSPARENT) -> i
CropImage(*img.KImage, x.i, y.i, width.i, height.i) -> i
TrimImage(*img.KImage, tolerance.i = 0) -> i
FlipImageHorizontal(*img.KImage) -> i
FlipImageVertical(*img.KImage) -> i
RotateImage90(*img.KImage, clockwise.i = #True) -> i
RotateImage180(*img.KImage) -> i
RotateImage(*img.KImage, degrees.d, background.l = #KROMA_TRANSPARENT, filter.i = #KROMA_FILTER_BILINEAR) -> i
TileImage(*img.KImage, x.i, y.i, width.i, height.i) -> i
PremultiplyImage(*img.KImage) -> i
UnpremultiplyImage(*img.KImage) -> i
```

### Paths

```purebasic
NewPath() -> i
ClonePath(*path.KPath) -> i
FreePath(*path.KPath) -> i
PathReset(*path.KPath) -> i
PathIsEmpty(*path.KPath) -> i
PathMoveTo(*path.KPath, x.d, y.d) -> i
PathLineTo(*path.KPath, x.d, y.d) -> i
PathQuadTo(*path.KPath, cx.d, cy.d, x.d, y.d) -> i
PathCubicTo(*path.KPath, c1x.d, c1y.d, c2x.d, c2y.d, x.d, y.d) -> i
PathClose(*path.KPath) -> i
PathArcTo(*path.KPath, rx.d, ry.d, rotation.d, largeArc.i, sweep.i, x.d, y.d) -> i
PathAddRect(*path.KPath, x.d, y.d, w.d, h.d) -> i
PathAddRoundRect(*path.KPath, x.d, y.d, w.d, h.d, rx.d, ry.d) -> i
PathAddCircle(*path.KPath, cx.d, cy.d, radius.d) -> i
PathAddEllipse(*path.KPath, cx.d, cy.d, rx.d, ry.d) -> i
PathAddPolygon(*path.KPath, *points.KPoint, count.i, close.i = #True) -> i
PathAddPath(*path.KPath, *other.KPath) -> i
PathAddArc(*path.KPath, cx.d, cy.d, rx.d, ry.d, startRadians.d, sweepRadians.d) -> i
PathTransform(*path.KPath, *matrix.KMatrix) -> i
PathBounds(*path.KPath, *out.KRect) -> i
PathTotalLength(*path.KPath) -> d
PathPointAt(*path.KPath, distance.d, *out.KPoint, *outAngle.KDoubleRef = 0) -> i
PathContains(*path.KPath, x.d, y.d, fillRule.i = #KROMA_FILL_NONZERO) -> i
PathFromSVG(svgPathData.s) -> i
```

### Gradients

```purebasic
NewGradient(type.i = #KROMA_GRADIENT_LINEAR) -> i
CloneGradient(*grad.KGradient) -> i
FreeGradient(*grad.KGradient) -> i
GradientClearStops(*grad.KGradient) -> i
GradientAddStop(*grad.KGradient, position.d, color.l) -> i
GradientStopCount(*grad.KGradient) -> i
GradientSetLinear(*grad.KGradient, x1.d, y1.d, x2.d, y2.d) -> i
GradientSetRadial(*grad.KGradient, cx.d, cy.d, radius.d, focusX.d = 0.0, focusY.d = 0.0) -> i
GradientSetSweep(*grad.KGradient, cx.d, cy.d, startAngle.d = 0.0) -> i
GradientSetDiamond(*grad.KGradient, cx.d, cy.d, radius.d) -> i
GradientSetSpread(*grad.KGradient, spread.i) -> i
GradientSetOpacity(*grad.KGradient, opacity.d) -> i
```

### Masks

```purebasic
NewMask(width.i, height.i, value.i = 255) -> i
CloneMask(*mask.KMask) -> i
FreeMask(*mask.KMask) -> i
MaskWidth(*mask.KMask) -> i
MaskHeight(*mask.KMask) -> i
MaskBits(*mask.KMask) -> i
MaskGet(*mask.KMask, x.i, y.i) -> i
MaskSet(*mask.KMask, x.i, y.i, value.i) -> i
MaskFill(*mask.KMask, value.i) -> i
MaskFillRect(*mask.KMask, x.d, y.d, w.d, h.d, value.i = 255) -> i
MaskFillEllipse(*mask.KMask, cx.d, cy.d, rx.d, ry.d, value.i = 255) -> i
MaskFillPath(*mask.KMask, *path.KPath, value.i = 255) -> i
MaskFromImage(*img.KImage) -> i
MaskFromAlpha(*img.KImage) -> i
MaskInvert(*mask.KMask) -> i
MaskBlur(*mask.KMask, radius.d) -> i
MaskCombine(*dst.KMask, *src.KMask, mode.i = #KROMA_MASK_MULTIPLY, opacity.d = 1.0) -> i
MaskGradient(*mask.KMask, *grad.KGradient) -> i
```

### Context / state

```purebasic
Begin(*img.KImage) -> i
Finish(*ctx.KContext = 0) -> i
BeginOutput(outputID.i, width.i, height.i, kind.i = #KROMA_OUTPUT_IMAGE) -> i
BeginWindow(window.i, width.i = 0, height.i = 0) -> i
BeginCanvas(gadget.i, width.i = 0, height.i = 0) -> i
BeginScreen(width.i, height.i) -> i
BeginSprite(sprite.i, width.i = 0, height.i = 0) -> i
BeginImageOutput(pbImage.i, width.i = 0, height.i = 0) -> i
BeginPrinter(width.i, height.i) -> i
BeginTexture(texture.i, width.i = 0, height.i = 0) -> i
Present(*ctx.KContext = 0) -> i
ContextWidth(*ctx.KContext = 0) -> i
ContextHeight(*ctx.KContext = 0) -> i
ContextImage(*ctx.KContext = 0) -> i
CurrentContext() -> i
SetOutputOffset(x.d, y.d, *ctx.KContext = 0) -> i
SetOutputAlpha(enabled.i, *ctx.KContext = 0) -> i
SetOutputSmoothing(enabled.i, *ctx.KContext = 0) -> i
Flush(*ctx.KContext = 0) -> i
SaveState(*ctx.KContext = 0) -> i
RestoreState(*ctx.KContext = 0) -> i
SetTransform(*m.KMatrix, *ctx.KContext = 0) -> i
GetTransform(*out.KMatrix, *ctx.KContext = 0) -> i
ResetTransform(*ctx.KContext = 0) -> i
TranslateContext(x.d, y.d, *ctx.KContext = 0) -> i
RotateContext(radians.d, *ctx.KContext = 0) -> i
RotateContextDeg(degrees.d, *ctx.KContext = 0) -> i
ScaleContext(sx.d, sy.d, *ctx.KContext = 0) -> i
SkewContext(kx.d, ky.d, *ctx.KContext = 0) -> i
SetFillColor(color.l, *ctx.KContext = 0) -> i
SetFillGradient(*grad.KGradient, *ctx.KContext = 0) -> i
SetFillTexture(*img.KImage, *matrix.KMatrix = 0, *ctx.KContext = 0) -> i
SetStrokeColor(color.l, *ctx.KContext = 0) -> i
SetStrokeGradient(*grad.KGradient, *ctx.KContext = 0) -> i
SetStrokeTexture(*img.KImage, *matrix.KMatrix = 0, *ctx.KContext = 0) -> i
SetFillColorAuto(color.i, *ctx.KContext = 0) -> i
SetBlendMode(mode.i, *ctx.KContext = 0) -> i
GetBlendMode(*ctx.KContext = 0) -> i
SetGlobalAlpha(alpha.d, *ctx.KContext = 0) -> i
GetGlobalAlpha(*ctx.KContext = 0) -> d
SetFillRule(rule.i, *ctx.KContext = 0) -> i
SetStrokeWidth(width.d, *ctx.KContext = 0) -> i
GetStrokeWidth(*ctx.KContext = 0) -> d
SetLineCap(cap.i, *ctx.KContext = 0) -> i
SetLineJoin(join.i, *ctx.KContext = 0) -> i
SetMiterLimit(limit.d, *ctx.KContext = 0) -> i
SetDash(pattern.d, *ctx.KContext = 0) -> i
SetDashPattern(*pattern.Double, count.i, offset.d = 0.0, *ctx.KContext = 0) -> i
ClearDash(*ctx.KContext = 0) -> i
SetClipRect(*rect.KRect, *ctx.KContext = 0) -> i
SetClipPath(*path.KPath, *ctx.KContext = 0) -> i
ClearClip(*ctx.KContext = 0) -> i
PushClipRect(*rect.KRect, *ctx.KContext = 0) -> i
PushClipPath(*path.KPath, *ctx.KContext = 0) -> i
PopClip(*ctx.KContext = 0) -> i
GetClipRect(*out.KRect, *ctx.KContext = 0) -> i
SetFont(*font.KFont, *ctx.KContext = 0) -> i
GetFont(*ctx.KContext = 0) -> i
SetTextColor(color.l, *ctx.KContext = 0) -> i
SetTextAlign(align.i, *ctx.KContext = 0) -> i
SetTextAntialias(enabled.i, *ctx.KContext = 0) -> i
```

### Drawing

```purebasic
Clear(color.l = #KROMA_BLACK, *ctx.KContext = 0) -> i
FillRect(x.d, y.d, w.d, h.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeRect(x.d, y.d, w.d, h.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillRoundRect(x.d, y.d, w.d, h.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeRoundRect(x.d, y.d, w.d, h.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillCircle(cx.d, cy.d, radius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeCircle(cx.d, cy.d, radius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillEllipse(cx.d, cy.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeEllipse(cx.d, cy.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillTriangle(x1.d, y1.d, x2.d, y2.d, x3.d, y3.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeTriangle(x1.d, y1.d, x2.d, y2.d, x3.d, y3.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillPolygon(*points.KPoint, count.i, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokePolygon(*points.KPoint, count.i, close.i = #True, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
DrawLine(x1.d, y1.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
DrawPolyline(*points.KPoint, count.i, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
DrawArc(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
FillPie(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillChord(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillRing(cx.d, cy.d, outerRadius.d, innerRadius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeRing(cx.d, cy.d, outerRadius.d, innerRadius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillStar(cx.d, cy.d, outerRadius.d, innerRadius.d, points.i, rotation.d = -1.5707963267948966, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeStar(cx.d, cy.d, outerRadius.d, innerRadius.d, points.i, rotation.d = -1.5707963267948966, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
DrawArrow(x1.d, y1.d, x2.d, y2.d, headSize.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
DrawCubic(x1.d, y1.d, c1x.d, c1y.d, c2x.d, c2y.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
DrawQuadratic(x1.d, y1.d, cx.d, cy.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
DrawSpline(*points.KPoint, count.i, tension.d = 0.5, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
FillGrid(x.d, y.d, w.d, h.d, cellWidth.d, cellHeight.d, lineWidth.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillCheckerboard(x.d, y.d, w.d, h.d, cellWidth.d, cellHeight.d, color1.l, color2.l, *ctx.KContext = 0) -> i
FillShape(*path.KPath, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
StrokeShape(*path.KPath, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
DrawShape(*path.KPath, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0) -> i
FillShadowRect(x.d, y.d, w.d, h.d, radius.d, blur.d, offsetX.d, offsetY.d, color.l = $80000000, *ctx.KContext = 0) -> i
```

### Images / text

```purebasic
BlitImage(*img.KImage, x.d, y.d, width.d = 0.0, height.d = 0.0, opacity.d = 1.0, *ctx.KContext = 0) -> i
BlitImageRect(*img.KImage, *src.KRect, *dst.KRect, opacity.d = 1.0, *ctx.KContext = 0) -> i
BlitImageTransformed(*img.KImage, *matrix.KMatrix, opacity.d = 1.0, filter.i = #KROMA_FILTER_BILINEAR, *ctx.KContext = 0) -> i
BlitImageTiled(*img.KImage, x.d, y.d, w.d, h.d, opacity.d = 1.0, *ctx.KContext = 0) -> i
NewFont(name.s, size.d, flags.i = 0) -> i
CloneFont(*font.KFont) -> i
DestroyFont(*font.KFont) -> i
FontInfo(*font.KFont, *info.KFontInfo) -> i
MeasureTextWidth(text.s, *font.KFont = 0) -> d
MeasureTextHeight(text.s, *font.KFont = 0) -> d
TextAscent(*font.KFont = 0) -> d
TextDescent(*font.KFont = 0) -> d
MeasureText(text.s, *out.KSize, *font.KFont = 0) -> i
DrawString(text.s, x.d, y.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
DrawStringRotated(text.s, x.d, y.d, degrees.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
DrawStringBox(text.s, *rect.KRect, align.i = #KROMA_ALIGN_LEFT, valign.i = #KROMA_VALIGN_TOP, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
DrawStringOnPath(text.s, *path.KPath, offset.d = 0.0, color.i = #KROMA_CURRENT, *ctx.KContext = 0) -> i
FillString(text.s, x.d, y.d, *ctx.KContext = 0) -> i
```

### Effects

```purebasic
ApplyEffect(*img.KImage, effect.i, amount.d = 1.0, radius.d = 0.0, color.l = #KROMA_TRANSPARENT, mask.i = 0, rect.i = 0) -> i
Blur(*img.KImage, radius.d, mask.i = 0, rect.i = 0, strength.d = 1.0) -> i
GaussianBlur(*img.KImage, sigma.d, mask.i = 0, rect.i = 0, strength.d = 1.0) -> i
Grayscale(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0) -> i
Sepia(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0) -> i
Invert(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0) -> i
AdjustBrightness(*img.KImage, delta.d, mask.i = 0, rect.i = 0) -> i
AdjustContrast(*img.KImage, factor.d, mask.i = 0, rect.i = 0) -> i
AdjustSaturation(*img.KImage, factor.d, mask.i = 0, rect.i = 0) -> i
HueRotate(*img.KImage, degrees.d, mask.i = 0, rect.i = 0) -> i
AdjustTemperature(*img.KImage, delta.d, mask.i = 0, rect.i = 0) -> i
Tint(*img.KImage, color.l, amount.d = 1.0, mask.i = 0, rect.i = 0) -> i
Threshold(*img.KImage, level.i = 128, mask.i = 0, rect.i = 0) -> i
Posterize(*img.KImage, levels.i = 4, mask.i = 0, rect.i = 0) -> i
GammaCorrection(*img.KImage, gamma.d, mask.i = 0, rect.i = 0) -> i
Levels(*img.KImage, inBlack.d, inWhite.d, gamma.d, outBlack.d = 0.0, outWhite.d = 255.0, mask.i = 0, rect.i = 0) -> i
Sharpen(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0) -> i
Emboss(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0) -> i
EdgeDetect(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0) -> i
Pixelate(*img.KImage, blockSize.i = 8, mask.i = 0, rect.i = 0) -> i
AddNoise(*img.KImage, amount.d = 0.1, seed.i = 1, mask.i = 0, rect.i = 0) -> i
Vignette(*img.KImage, strength.d = 0.6, radius.d = 0.8, mask.i = 0, rect.i = 0) -> i
Colorize(*img.KImage, color.l, mask.i = 0, rect.i = 0) -> i
Duotone(*img.KImage, darkColor.l, lightColor.l, mask.i = 0, rect.i = 0) -> i
Glow(*img.KImage, color.l, radius.d = 8.0, strength.d = 1.0, mask.i = 0, rect.i = 0) -> i
DropShadow(*img.KImage, color.l = $80000000, offsetX.i = 2, offsetY.i = 2, blurRadius.d = 4.0, strength.d = 1.0, mask.i = 0, rect.i = 0) -> i
Outline(*img.KImage, color.l, width.i = 1, mask.i = 0, rect.i = 0) -> i
ChromaticAberration(*img.KImage, amount.i = 2, mask.i = 0, rect.i = 0) -> i
Scanlines(*img.KImage, spacing.i = 4, strength.d = 0.35, mask.i = 0, rect.i = 0) -> i
Halftone(*img.KImage, cellSize.i = 6, mask.i = 0, rect.i = 0) -> i
```

### SVG

```purebasic
LoadSVGFile(path.s, width.i = 0, height.i = 0) -> i
LoadSVGMemory(*buffer, size.i, width.i = 0, height.i = 0) -> i
RenderSVG(*img.KImage, svg.s, x.d = 0.0, y.d = 0.0, width.d = 0.0, height.d = 0.0, opacity.d = 1.0) -> i
GetSVGSize(svg.s, *width.KDoubleRef, *height.KDoubleRef) -> i
```

## Константы

Всего констант: **133**. Значения перечислений идут в порядке объявления, если явное значение не указано.

```purebasic
#KROMA_VERSION$ = "1.0.0"
#KROMA_VERSION_MAJOR = 1
#KROMA_VERSION_MINOR = 0
#KROMA_VERSION_PATCH = 0
#KROMA_PI = 3.1415926535897932
#KROMA_TAU = 6.2831853071795865
#KROMA_DEG2RAD = 0.0174532925199433
#KROMA_RAD2DEG = 57.295779513082321
#KROMA_EPSILON = 0.0000001
#KROMA_CURRENT = $100000000
#KROMA_TRANSPARENT = $00000000
#KROMA_BLACK = $FF000000
#KROMA_WHITE = $FFFFFFFF
#KROMA_RED = $FF0000FF
#KROMA_GREEN = $FF00FF00
#KROMA_BLUE = $FFFF0000
#KROMA_YELLOW = $FF00FFFF
#KROMA_CYAN = $FFFFFF00
#KROMA_MAGENTA = $FFFF00FF
#KROMA_ORANGE = $FF0080FF
#KROMA_GRAY = $FF808080
#KROMA_DARKGRAY = $FF404040
#KROMA_LIGHTGRAY = $FFC0C0C0
#KROMA_MAX_DASHES = 32
#KROMA_MAX_STOPS = 256
#KROMA_BLEND_NORMAL
#KROMA_BLEND_ADD
#KROMA_BLEND_SUBTRACT
#KROMA_BLEND_MULTIPLY
#KROMA_BLEND_SCREEN
#KROMA_BLEND_OVERLAY
#KROMA_BLEND_DARKEN
#KROMA_BLEND_LIGHTEN
#KROMA_BLEND_COLOR_DODGE
#KROMA_BLEND_COLOR_BURN
#KROMA_BLEND_HARD_LIGHT
#KROMA_BLEND_SOFT_LIGHT
#KROMA_BLEND_DIFFERENCE
#KROMA_BLEND_EXCLUSION
#KROMA_BLEND_REPLACE
#KROMA_FILL_NONZERO
#KROMA_FILL_EVENODD
#KROMA_CAP_BUTT
#KROMA_CAP_ROUND
#KROMA_CAP_SQUARE
#KROMA_JOIN_MITER
#KROMA_JOIN_ROUND
#KROMA_JOIN_BEVEL
#KROMA_GRADIENT_LINEAR
#KROMA_GRADIENT_RADIAL
#KROMA_GRADIENT_SWEEP
#KROMA_GRADIENT_DIAMOND
#KROMA_SPREAD_PAD
#KROMA_SPREAD_REPEAT
#KROMA_SPREAD_REFLECT
#KROMA_FILTER_NEAREST
#KROMA_FILTER_BILINEAR
#KROMA_FILTER_BICUBIC
#KROMA_FILTER_LANCZOS
#KROMA_FORMAT_AUTO
#KROMA_FORMAT_BMP
#KROMA_FORMAT_PNG
#KROMA_FORMAT_JPEG
#KROMA_FORMAT_JPEG2000
#KROMA_FORMAT_GIF
#KROMA_FORMAT_TGA
#KROMA_FORMAT_TIFF
#KROMA_FORMAT_ICO
#KROMA_ALIGN_LEFT
#KROMA_ALIGN_CENTER
#KROMA_ALIGN_RIGHT
#KROMA_VALIGN_TOP
#KROMA_VALIGN_MIDDLE
#KROMA_VALIGN_BOTTOM
#KROMA_VALIGN_BASELINE
#KROMA_EFFECT_BLUR
#KROMA_EFFECT_GAUSSIAN
#KROMA_EFFECT_GRAYSCALE
#KROMA_EFFECT_SEPIA
#KROMA_EFFECT_INVERT
#KROMA_EFFECT_BRIGHTNESS
#KROMA_EFFECT_CONTRAST
#KROMA_EFFECT_SATURATION
#KROMA_EFFECT_HUE
#KROMA_EFFECT_TEMPERATURE
#KROMA_EFFECT_THRESHOLD
#KROMA_EFFECT_POSTERIZE
#KROMA_EFFECT_GAMMA
#KROMA_EFFECT_SHARPEN
#KROMA_EFFECT_EMBOSS
#KROMA_EFFECT_EDGE
#KROMA_EFFECT_PIXELATE
#KROMA_EFFECT_NOISE
#KROMA_EFFECT_VIGNETTE
#KROMA_EFFECT_TINT
#KROMA_EFFECT_COLORIZE
#KROMA_EFFECT_DUOTONE
#KROMA_EFFECT_GLOW
#KROMA_EFFECT_DROPSHADOW
#KROMA_EFFECT_OUTLINE
#KROMA_EFFECT_CHROMATIC
#KROMA_EFFECT_SCANLINES
#KROMA_EFFECT_HALFTONE
#KROMA_MASK_REPLACE
#KROMA_MASK_ADD
#KROMA_MASK_SUBTRACT
#KROMA_MASK_MULTIPLY
#KROMA_MASK_SCREEN
#KROMA_OUTPUT_IMAGE
#KROMA_OUTPUT_WINDOW
#KROMA_OUTPUT_CANVAS
#KROMA_OUTPUT_SCREEN
#KROMA_OUTPUT_SPRITE
#KROMA_OUTPUT_PRINTER
#KROMA_OUTPUT_TEXTURE
#KROMA_OK
#KROMA_ERROR_INVALID_ARGUMENT
#KROMA_ERROR_OUT_OF_MEMORY
#KROMA_ERROR_INVALID_HANDLE
#KROMA_ERROR_IO
#KROMA_ERROR_DECODE
#KROMA_ERROR_ENCODE
#KROMA_ERROR_UNSUPPORTED
#KROMA_ERROR_STATE
#KROMA_ERROR_NOT_FOUND
#KROMA_ERROR_SVG
#KROMA_ERROR_LIMIT
#KROMA_TEXT_NONE = 0
#KROMA_TEXT_BOLD = 1
#KROMA_TEXT_ITALIC = 2
#KROMA_TEXT_UNDERLINE = 4
#KROMA_TEXT_STRIKE = 8
#KROMA_TEXT_HQ = 16
```

---

Сгенерировано `scripts/build_docs.ps1` · 2026-12-02T17:08:03Z
