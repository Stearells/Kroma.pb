; ============================================================================
;  Kroma - public interface
;
;  Everything in this DeclareModule is the supported public API.  Internal
;  implementation details live in the corresponding Module section and are not
;  part of the compatibility contract.
; ============================================================================

DeclareModule Kroma

  #KROMA_VERSION$      = "1.0.0"
  #KROMA_VERSION_MAJOR = 1
  #KROMA_VERSION_MINOR = 0
  #KROMA_VERSION_PATCH = 0

  #KROMA_PI            = 3.1415926535897932
  #KROMA_TAU           = 6.2831853071795865
  #KROMA_DEG2RAD       = 0.0174532925199433
  #KROMA_RAD2DEG       = 57.295779513082321
  #KROMA_EPSILON       = 0.0000001

  ; Sentinel used by convenience drawing commands: keep the current paint.
  #KROMA_CURRENT       = $100000000

  ; --------------------------------------------------------------------------
  ;  Colors
  ;  Kroma uses the native PureBasic 32-bit RGBA layout ($AABBGGRR), so Red(),
  ;  Green(), Blue() and Alpha() work directly on Kroma colors.  The helper
  ;  Color() always returns an opaque color.
  ; --------------------------------------------------------------------------
  #KROMA_TRANSPARENT   = $00000000
  #KROMA_BLACK         = $FF000000
  #KROMA_WHITE         = $FFFFFFFF
  #KROMA_RED           = $FF0000FF
  #KROMA_GREEN         = $FF00FF00
  #KROMA_BLUE          = $FFFF0000
  #KROMA_YELLOW        = $FF00FFFF
  #KROMA_CYAN          = $FFFFFF00
  #KROMA_MAGENTA       = $FFFF00FF
  #KROMA_ORANGE        = $FF0080FF
  #KROMA_GRAY          = $FF808080
  #KROMA_DARKGRAY      = $FF404040
  #KROMA_LIGHTGRAY     = $FFC0C0C0

  ; --------------------------------------------------------------------------
  ;  Limits
  ; --------------------------------------------------------------------------
  #KROMA_MAX_DASHES    = 32
  #KROMA_MAX_STOPS     = 256

  ; --------------------------------------------------------------------------
  ;  Blend modes
  ; --------------------------------------------------------------------------
  Enumeration KromaBlend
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
  EndEnumeration

  Enumeration KromaFillRule
    #KROMA_FILL_NONZERO
    #KROMA_FILL_EVENODD
  EndEnumeration

  Enumeration KromaLineCap
    #KROMA_CAP_BUTT
    #KROMA_CAP_ROUND
    #KROMA_CAP_SQUARE
  EndEnumeration

  Enumeration KromaLineJoin
    #KROMA_JOIN_MITER
    #KROMA_JOIN_ROUND
    #KROMA_JOIN_BEVEL
  EndEnumeration

  Enumeration KromaGradientType
    #KROMA_GRADIENT_LINEAR
    #KROMA_GRADIENT_RADIAL
    #KROMA_GRADIENT_SWEEP
    #KROMA_GRADIENT_DIAMOND
  EndEnumeration

  Enumeration KromaSpread
    #KROMA_SPREAD_PAD
    #KROMA_SPREAD_REPEAT
    #KROMA_SPREAD_REFLECT
  EndEnumeration

  Enumeration KromaFilter
    #KROMA_FILTER_NEAREST
    #KROMA_FILTER_BILINEAR
    #KROMA_FILTER_BICUBIC
    #KROMA_FILTER_LANCZOS
  EndEnumeration

  Enumeration KromaFormat
    #KROMA_FORMAT_AUTO
    #KROMA_FORMAT_BMP
    #KROMA_FORMAT_PNG
    #KROMA_FORMAT_JPEG
    #KROMA_FORMAT_JPEG2000
    #KROMA_FORMAT_GIF
    #KROMA_FORMAT_TGA
    #KROMA_FORMAT_TIFF
    #KROMA_FORMAT_ICO
  EndEnumeration

  Enumeration KromaAlign
    #KROMA_ALIGN_LEFT
    #KROMA_ALIGN_CENTER
    #KROMA_ALIGN_RIGHT
  EndEnumeration

  Enumeration KromaValign
    #KROMA_VALIGN_TOP
    #KROMA_VALIGN_MIDDLE
    #KROMA_VALIGN_BOTTOM
    #KROMA_VALIGN_BASELINE
  EndEnumeration

  Enumeration KromaEffect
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
  EndEnumeration

  Enumeration KromaMaskCombine
    #KROMA_MASK_REPLACE
    #KROMA_MASK_ADD
    #KROMA_MASK_SUBTRACT
    #KROMA_MASK_MULTIPLY
    #KROMA_MASK_SCREEN
  EndEnumeration

  Enumeration KromaOutput
    #KROMA_OUTPUT_IMAGE
    #KROMA_OUTPUT_WINDOW
    #KROMA_OUTPUT_CANVAS
    #KROMA_OUTPUT_SCREEN
    #KROMA_OUTPUT_SPRITE
    #KROMA_OUTPUT_PRINTER
    #KROMA_OUTPUT_TEXTURE
  EndEnumeration

  Enumeration KromaError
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
  EndEnumeration

  Enumeration KromaTextFlags
    #KROMA_TEXT_NONE      = 0
    #KROMA_TEXT_BOLD      = 1
    #KROMA_TEXT_ITALIC    = 2
    #KROMA_TEXT_UNDERLINE = 4
    #KROMA_TEXT_STRIKE    = 8
    #KROMA_TEXT_HQ        = 16
  EndEnumeration

  ; --------------------------------------------------------------------------
  ;  Value types
  ; --------------------------------------------------------------------------
  Structure KPoint
    x.d
    y.d
  EndStructure

  Structure KSize
    width.d
    height.d
  EndStructure

  Structure KRect
    x.d
    y.d
    width.d
    height.d
  EndStructure

  Structure KInsets
    left.d
    top.d
    right.d
    bottom.d
  EndStructure

  Structure KMatrix
    a.d
    b.d
    c.d
    d.d
    e.d
    f.d
  EndStructure

  Structure KFontInfo
    name.s
    size.d
    flags.i
    ascent.d
    descent.d
    lineHeight.d
  EndStructure

  Structure KImageInfo
    width.i
    height.i
    depth.i
    hasAlpha.i
    format.i
    frames.i
    byteSize.q
  EndStructure

  Structure KColorHSL
    h.d
    s.d
    l.d
    a.d
  EndStructure

  Structure KIntRef
    value.i
  EndStructure

  Structure KDoubleRef
    value.d
  EndStructure

  ; --------------------------------------------------------------------------
  ;  Opaque handles.  Always treat the content as private.
  ; --------------------------------------------------------------------------
  Structure KImage
    *handle
  EndStructure

  Structure KPath
    *handle
  EndStructure

  Structure KContext
    *handle
  EndStructure

  Structure KFont
    *handle
  EndStructure

  Structure KGradient
    *handle
  EndStructure

  Structure KMask
    *handle
  EndStructure

  ; ==========================================================================
  ;  Core / runtime
  ; ==========================================================================
  Declare   Init()
  Declare   Shutdown()
  Declare.s Version()
  Declare.i LastError()
  Declare.s LastErrorText()
  Declare   ClearError()
  Declare.q NowMicroseconds()

  ; ==========================================================================
  ;  Color helpers
  ; ==========================================================================
  Declare.l Color(r.i, g.i, b.i, a.i = 255)
  Declare.l ColorHex(hex.s, a.i = 255)
  Declare.l ColorWithAlpha(color.l, a.i)
  Declare.l ColorLerp(fromColor.l, toColor.l, t.d)
  Declare.l ColorMultiply(color.l, factor.d)
  Declare.l ColorLighten(color.l, amount.d)
  Declare.l ColorDarken(color.l, amount.d)
  Declare.l ColorSaturate(color.l, amount.d)
  Declare.l ColorDesaturate(color.l, amount.d)
  Declare.l ColorGrayscale(color.l)
  Declare.d ColorLuminance(color.l)
  Declare.l ColorFromHSL(h.d, s.d, l.d, a.i = 255)
  Declare   ColorToHSL(color.l, *hsl.KColorHSL)
  Declare.l ColorBlendOver(bottom.l, top.l)
  Declare.l ColorRandom()
  Declare.i ColorEqual(a.l, b.l)

  ; ==========================================================================
  ;  Geometry helpers
  ; ==========================================================================
  Declare.i MakePoint(x.d, y.d, *out.KPoint)
  Declare.i MakeSize(w.d, h.d, *out.KSize)
  Declare.i MakeRect(x.d, y.d, w.d, h.d, *out.KRect)
  Declare.i MakeMatrix(a.d, b.d, c.d, d.d, e.d, f.d, *out.KMatrix)
  Declare.d PointDistance(x1.d, y1.d, x2.d, y2.d)
  Declare.d PointDistanceSquared(x1.d, y1.d, x2.d, y2.d)
  Declare.i PointInRect(*pt.KPoint, *rect.KRect)
  Declare.i RectIsEmpty(*rect.KRect)
  Declare.i RectContains(*rect.KRect, x.d, y.d)
  Declare.i RectIntersect(*a.KRect, *b.KRect, *out.KRect)
  Declare.i RectUnion(*a.KRect, *b.KRect, *out.KRect)
  Declare.i RectInflate(*rect.KRect, dx.d, dy.d)
  Declare.i RectOffset(*rect.KRect, dx.d, dy.d)
  Declare.i RectClamp(*rect.KRect, *bounds.KRect, *out.KRect)
  Declare.i MakeRectFromPoints(x1.d, y1.d, x2.d, y2.d, *out.KRect)
  Declare.i RectNormalize(*rect.KRect)

  ; ==========================================================================
  ;  Matrices
  ; ==========================================================================
  Declare.i MatrixIdentity(*m.KMatrix)
  Declare.i MatrixCopy(*src.KMatrix, *dst.KMatrix)
  Declare.i MatrixTranslate(*m.KMatrix, tx.d, ty.d)
  Declare.i MatrixScale(*m.KMatrix, sx.d, sy.d)
  Declare.i MatrixRotate(*m.KMatrix, radians.d)
  Declare.i MatrixRotateDeg(*m.KMatrix, degrees.d)
  Declare.i MatrixSkew(*m.KMatrix, kx.d, ky.d)
  Declare.i MatrixMultiply(*a.KMatrix, *b.KMatrix, *out.KMatrix)
  Declare.i MatrixInvert(*m.KMatrix, *out.KMatrix)
  Declare.i MatrixTransformPoint(*m.KMatrix, x.d, y.d, *out.KPoint)
  Declare.i MatrixTransformRect(*m.KMatrix, *rect.KRect, *out.KRect)
  Declare.i MatrixDecompose(*m.KMatrix, *translation.KPoint, *scale.KPoint, *rotation.KDoubleRef)
  Declare.i MatrixIsIdentity(*m.KMatrix)

  ; ==========================================================================
  ;  Images
  ; ==========================================================================
  Declare.i NewImage(width.i, height.i, color.l = #KROMA_TRANSPARENT)
  Declare.i NewImageFromPB(pbImage.i)
  Declare.i LoadImageFile(path.s)
  Declare.i LoadImageMemory(*buffer, size.i)
  Declare.i CloneImage(*img.KImage)
  Declare.i DestroyImage(*img.KImage)
  Declare.i RetainImage(*img.KImage)
  Declare.i GetImageWidth(*img.KImage)
  Declare.i GetImageHeight(*img.KImage)
  Declare.i GetImageDepth(*img.KImage)
  Declare.i ImageHasAlpha(*img.KImage)
  Declare.i ImageInfo(*img.KImage, *info.KImageInfo)
  Declare.i ImagePixels(*img.KImage)
  Declare.i ImageStride(*img.KImage)
  Declare.l GetPixel(*img.KImage, x.i, y.i)
  Declare.i SetPixel(*img.KImage, x.i, y.i, color.l)
  Declare.i BlendPixelAt(*img.KImage, x.i, y.i, color.l, alpha.i = 255, mode.i = #KROMA_BLEND_NORMAL)
  Declare   ClearImage(*img.KImage, color.l = #KROMA_TRANSPARENT)
  Declare.i CopyImageTo(*dst.KImage, *src.KImage, x.i = 0, y.i = 0)
  Declare.i CopyImageRect(*dst.KImage, *src.KImage, srcX.i, srcY.i, srcW.i, srcH.i, dstX.i, dstY.i)
  Declare.i GrabImageRect(*img.KImage, x.i, y.i, width.i, height.i)
  Declare.i SaveImageFile(*img.KImage, path.s, format.i = #KROMA_FORMAT_AUTO, quality.i = 7)
  Declare.i EncodeImageToMemory(*img.KImage, format.i = #KROMA_FORMAT_PNG, quality.i = 7, *size.KIntRef = 0)
  Declare   FreeEncodedMemory(*buffer)
  Declare.i CopyToPBImage(*img.KImage, pbImage.i = -1)
  Declare.i CopyFromPBImage(pbImage.i)
  Declare.i ImageBounds(*img.KImage, *out.KRect)
  Declare.l ImageAverageColor(*img.KImage)
  Declare.l ImageDominantColor(*img.KImage, *outCount.KIntRef = 0)
  Declare.i ImageCountOpaque(*img.KImage)
  Declare.i ImageHasTransparency(*img.KImage)
  Declare.i ImageDiff(*a.KImage, *b.KImage)
  Declare.i ImageDiffRect(*a.KImage, *b.KImage, *rect.KRect)

  ; ==========================================================================
  ;  Image transforms
  ; ==========================================================================
  Declare.i ScaleImage(*img.KImage, width.i, height.i, filter.i = #KROMA_FILTER_BICUBIC)
  Declare.i ScaleImageFit(*img.KImage, maxWidth.i, maxHeight.i, filter.i = #KROMA_FILTER_BICUBIC)
  Declare.i ScaleImageCover(*img.KImage, width.i, height.i, filter.i = #KROMA_FILTER_BICUBIC)
  Declare.i ResizeCanvas(*img.KImage, width.i, height.i, offsetX.i = 0, offsetY.i = 0, color.l = #KROMA_TRANSPARENT)
  Declare.i CropImage(*img.KImage, x.i, y.i, width.i, height.i)
  Declare.i TrimImage(*img.KImage, tolerance.i = 0)
  Declare.i FlipImageHorizontal(*img.KImage)
  Declare.i FlipImageVertical(*img.KImage)
  Declare.i RotateImage90(*img.KImage, clockwise.i = #True)
  Declare.i RotateImage180(*img.KImage)
  Declare.i RotateImage(*img.KImage, degrees.d, background.l = #KROMA_TRANSPARENT, filter.i = #KROMA_FILTER_BILINEAR)
  Declare.i TileImage(*img.KImage, x.i, y.i, width.i, height.i)
  Declare.i PremultiplyImage(*img.KImage)
  Declare.i UnpremultiplyImage(*img.KImage)

  ; ==========================================================================
  ;  Paths
  ; ==========================================================================
  Declare.i NewPath()
  Declare.i ClonePath(*path.KPath)
  Declare.i FreePath(*path.KPath)
  Declare.i PathReset(*path.KPath)
  Declare.i PathIsEmpty(*path.KPath)
  Declare.i PathMoveTo(*path.KPath, x.d, y.d)
  Declare.i PathLineTo(*path.KPath, x.d, y.d)
  Declare.i PathQuadTo(*path.KPath, cx.d, cy.d, x.d, y.d)
  Declare.i PathCubicTo(*path.KPath, c1x.d, c1y.d, c2x.d, c2y.d, x.d, y.d)
  Declare.i PathClose(*path.KPath)
  Declare.i PathArcTo(*path.KPath, rx.d, ry.d, rotation.d, largeArc.i, sweep.i, x.d, y.d)
  Declare.i PathAddRect(*path.KPath, x.d, y.d, w.d, h.d)
  Declare.i PathAddRoundRect(*path.KPath, x.d, y.d, w.d, h.d, rx.d, ry.d)
  Declare.i PathAddCircle(*path.KPath, cx.d, cy.d, radius.d)
  Declare.i PathAddEllipse(*path.KPath, cx.d, cy.d, rx.d, ry.d)
  Declare.i PathAddPolygon(*path.KPath, *points.KPoint, count.i, close.i = #True)
  Declare.i PathAddPath(*path.KPath, *other.KPath)
  Declare.i PathAddArc(*path.KPath, cx.d, cy.d, rx.d, ry.d, startRadians.d, sweepRadians.d)
  Declare.i PathTransform(*path.KPath, *matrix.KMatrix)
  Declare.i PathBounds(*path.KPath, *out.KRect)
  Declare.d PathTotalLength(*path.KPath)
  Declare.i PathPointAt(*path.KPath, distance.d, *out.KPoint, *outAngle.KDoubleRef = 0)
  Declare.i PathContains(*path.KPath, x.d, y.d, fillRule.i = #KROMA_FILL_NONZERO)
  Declare.i PathFromSVG(svgPathData.s)

  ; ==========================================================================
  ;  Gradients
  ; ==========================================================================
  Declare.i NewGradient(type.i = #KROMA_GRADIENT_LINEAR)
  Declare.i CloneGradient(*grad.KGradient)
  Declare.i FreeGradient(*grad.KGradient)
  Declare.i GradientClearStops(*grad.KGradient)
  Declare.i GradientAddStop(*grad.KGradient, position.d, color.l)
  Declare.i GradientStopCount(*grad.KGradient)
  Declare.i GradientSetLinear(*grad.KGradient, x1.d, y1.d, x2.d, y2.d)
  Declare.i GradientSetRadial(*grad.KGradient, cx.d, cy.d, radius.d, focusX.d = 0.0, focusY.d = 0.0)
  Declare.i GradientSetSweep(*grad.KGradient, cx.d, cy.d, startAngle.d = 0.0)
  Declare.i GradientSetDiamond(*grad.KGradient, cx.d, cy.d, radius.d)
  Declare.i GradientSetSpread(*grad.KGradient, spread.i)
  Declare.i GradientSetOpacity(*grad.KGradient, opacity.d)

  ; ==========================================================================
  ;  Masks
  ; ==========================================================================
  Declare.i NewMask(width.i, height.i, value.i = 255)
  Declare.i CloneMask(*mask.KMask)
  Declare.i FreeMask(*mask.KMask)
  Declare.i MaskWidth(*mask.KMask)
  Declare.i MaskHeight(*mask.KMask)
  Declare.i MaskBits(*mask.KMask)
  Declare.i MaskGet(*mask.KMask, x.i, y.i)
  Declare.i MaskSet(*mask.KMask, x.i, y.i, value.i)
  Declare.i MaskFill(*mask.KMask, value.i)
  Declare.i MaskFillRect(*mask.KMask, x.d, y.d, w.d, h.d, value.i = 255)
  Declare.i MaskFillEllipse(*mask.KMask, cx.d, cy.d, rx.d, ry.d, value.i = 255)
  Declare.i MaskFillPath(*mask.KMask, *path.KPath, value.i = 255)
  Declare.i MaskFromImage(*img.KImage)
  Declare.i MaskFromAlpha(*img.KImage)
  Declare.i MaskInvert(*mask.KMask)
  Declare.i MaskBlur(*mask.KMask, radius.d)
  Declare.i MaskCombine(*dst.KMask, *src.KMask, mode.i = #KROMA_MASK_MULTIPLY, opacity.d = 1.0)
  Declare.i MaskGradient(*mask.KMask, *grad.KGradient)

  ; ==========================================================================
  ;  Context / state
  ; ==========================================================================
  Declare.i Begin(*img.KImage)
  Declare.i Finish(*ctx.KContext = 0)
  Declare.i BeginOutput(outputID.i, width.i, height.i, kind.i = #KROMA_OUTPUT_IMAGE)
  Declare.i BeginWindow(window.i, width.i = 0, height.i = 0)
  Declare.i BeginCanvas(gadget.i, width.i = 0, height.i = 0)
  Declare.i BeginScreen(width.i, height.i)
  Declare.i BeginSprite(sprite.i, width.i = 0, height.i = 0)
  Declare.i BeginImageOutput(pbImage.i, width.i = 0, height.i = 0)
  Declare.i BeginPrinter(width.i, height.i)
  Declare.i BeginTexture(texture.i, width.i = 0, height.i = 0)
  Declare.i Present(*ctx.KContext = 0)
  Declare.i ContextWidth(*ctx.KContext = 0)
  Declare.i ContextHeight(*ctx.KContext = 0)
  Declare.i ContextImage(*ctx.KContext = 0)
  Declare.i CurrentContext()
  Declare.i SetOutputOffset(x.d, y.d, *ctx.KContext = 0)
  Declare.i SetOutputAlpha(enabled.i, *ctx.KContext = 0)
  Declare.i SetOutputSmoothing(enabled.i, *ctx.KContext = 0)
  Declare.i Flush(*ctx.KContext = 0)

  Declare.i SaveState(*ctx.KContext = 0)
  Declare.i RestoreState(*ctx.KContext = 0)
  Declare.i SetTransform(*m.KMatrix, *ctx.KContext = 0)
  Declare.i GetTransform(*out.KMatrix, *ctx.KContext = 0)
  Declare.i ResetTransform(*ctx.KContext = 0)
  Declare.i TranslateContext(x.d, y.d, *ctx.KContext = 0)
  Declare.i RotateContext(radians.d, *ctx.KContext = 0)
  Declare.i RotateContextDeg(degrees.d, *ctx.KContext = 0)
  Declare.i ScaleContext(sx.d, sy.d, *ctx.KContext = 0)
  Declare.i SkewContext(kx.d, ky.d, *ctx.KContext = 0)

  Declare.i SetFillColor(color.l, *ctx.KContext = 0)
  Declare.i SetFillGradient(*grad.KGradient, *ctx.KContext = 0)
  Declare.i SetFillTexture(*img.KImage, *matrix.KMatrix = 0, *ctx.KContext = 0)
  Declare.i SetStrokeColor(color.l, *ctx.KContext = 0)
  Declare.i SetStrokeGradient(*grad.KGradient, *ctx.KContext = 0)
  Declare.i SetStrokeTexture(*img.KImage, *matrix.KMatrix = 0, *ctx.KContext = 0)
  Declare.i SetFillColorAuto(color.i, *ctx.KContext = 0)
  Declare.i SetBlendMode(mode.i, *ctx.KContext = 0)
  Declare.i GetBlendMode(*ctx.KContext = 0)
  Declare.i SetGlobalAlpha(alpha.d, *ctx.KContext = 0)
  Declare.d GetGlobalAlpha(*ctx.KContext = 0)
  Declare.i SetFillRule(rule.i, *ctx.KContext = 0)
  Declare.i SetStrokeWidth(width.d, *ctx.KContext = 0)
  Declare.d GetStrokeWidth(*ctx.KContext = 0)
  Declare.i SetLineCap(cap.i, *ctx.KContext = 0)
  Declare.i SetLineJoin(join.i, *ctx.KContext = 0)
  Declare.i SetMiterLimit(limit.d, *ctx.KContext = 0)
  Declare.i SetDash(pattern.d, *ctx.KContext = 0)
  Declare.i SetDashPattern(*pattern.Double, count.i, offset.d = 0.0, *ctx.KContext = 0)
  Declare.i ClearDash(*ctx.KContext = 0)
  Declare.i SetClipRect(*rect.KRect, *ctx.KContext = 0)
  Declare.i SetClipPath(*path.KPath, *ctx.KContext = 0)
  Declare.i ClearClip(*ctx.KContext = 0)
  Declare.i PushClipRect(*rect.KRect, *ctx.KContext = 0)
  Declare.i PushClipPath(*path.KPath, *ctx.KContext = 0)
  Declare.i PopClip(*ctx.KContext = 0)
  Declare.i GetClipRect(*out.KRect, *ctx.KContext = 0)

  Declare.i SetFont(*font.KFont, *ctx.KContext = 0)
  Declare.i GetFont(*ctx.KContext = 0)
  Declare.i SetTextColor(color.l, *ctx.KContext = 0)
  Declare.i SetTextAlign(align.i, *ctx.KContext = 0)
  Declare.i SetTextAntialias(enabled.i, *ctx.KContext = 0)

  ; ==========================================================================
  ;  Drawing
  ; ==========================================================================
  Declare.i Clear(color.l = #KROMA_BLACK, *ctx.KContext = 0)
  Declare.i FillRect(x.d, y.d, w.d, h.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeRect(x.d, y.d, w.d, h.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillRoundRect(x.d, y.d, w.d, h.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeRoundRect(x.d, y.d, w.d, h.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillCircle(cx.d, cy.d, radius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeCircle(cx.d, cy.d, radius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillEllipse(cx.d, cy.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeEllipse(cx.d, cy.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillTriangle(x1.d, y1.d, x2.d, y2.d, x3.d, y3.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeTriangle(x1.d, y1.d, x2.d, y2.d, x3.d, y3.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillPolygon(*points.KPoint, count.i, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokePolygon(*points.KPoint, count.i, close.i = #True, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i DrawLine(x1.d, y1.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i DrawPolyline(*points.KPoint, count.i, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i DrawArc(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i FillPie(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillChord(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillRing(cx.d, cy.d, outerRadius.d, innerRadius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeRing(cx.d, cy.d, outerRadius.d, innerRadius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillStar(cx.d, cy.d, outerRadius.d, innerRadius.d, points.i, rotation.d = -1.5707963267948966, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeStar(cx.d, cy.d, outerRadius.d, innerRadius.d, points.i, rotation.d = -1.5707963267948966, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i DrawArrow(x1.d, y1.d, x2.d, y2.d, headSize.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i DrawCubic(x1.d, y1.d, c1x.d, c1y.d, c2x.d, c2y.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i DrawQuadratic(x1.d, y1.d, cx.d, cy.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i DrawSpline(*points.KPoint, count.i, tension.d = 0.5, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i FillGrid(x.d, y.d, w.d, h.d, cellWidth.d, cellHeight.d, lineWidth.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillCheckerboard(x.d, y.d, w.d, h.d, cellWidth.d, cellHeight.d, color1.l, color2.l, *ctx.KContext = 0)
  Declare.i FillShape(*path.KPath, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i StrokeShape(*path.KPath, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i DrawShape(*path.KPath, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Declare.i FillShadowRect(x.d, y.d, w.d, h.d, radius.d, blur.d, offsetX.d, offsetY.d, color.l = $80000000, *ctx.KContext = 0)

  ; ==========================================================================
  ;  Images / text
  ; ==========================================================================
  Declare.i BlitImage(*img.KImage, x.d, y.d, width.d = 0.0, height.d = 0.0, opacity.d = 1.0, *ctx.KContext = 0)
  Declare.i BlitImageRect(*img.KImage, *src.KRect, *dst.KRect, opacity.d = 1.0, *ctx.KContext = 0)
  Declare.i BlitImageTransformed(*img.KImage, *matrix.KMatrix, opacity.d = 1.0, filter.i = #KROMA_FILTER_BILINEAR, *ctx.KContext = 0)
  Declare.i BlitImageTiled(*img.KImage, x.d, y.d, w.d, h.d, opacity.d = 1.0, *ctx.KContext = 0)
  Declare.i NewFont(name.s, size.d, flags.i = 0)
  Declare.i CloneFont(*font.KFont)
  Declare.i DestroyFont(*font.KFont)
  Declare.i FontInfo(*font.KFont, *info.KFontInfo)
  Declare.d MeasureTextWidth(text.s, *font.KFont = 0)
  Declare.d MeasureTextHeight(text.s, *font.KFont = 0)
  Declare.d TextAscent(*font.KFont = 0)
  Declare.d TextDescent(*font.KFont = 0)
  Declare.i MeasureText(text.s, *out.KSize, *font.KFont = 0)
  Declare.i DrawString(text.s, x.d, y.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i DrawStringRotated(text.s, x.d, y.d, degrees.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i DrawStringBox(text.s, *rect.KRect, align.i = #KROMA_ALIGN_LEFT, valign.i = #KROMA_VALIGN_TOP, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i DrawStringOnPath(text.s, *path.KPath, offset.d = 0.0, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Declare.i FillString(text.s, x.d, y.d, *ctx.KContext = 0)

  ; ==========================================================================
  ;  Effects
  ; ==========================================================================
  Declare.i ApplyEffect(*img.KImage, effect.i, amount.d = 1.0, radius.d = 0.0, color.l = #KROMA_TRANSPARENT, mask.i = 0, rect.i = 0)
  Declare.i Blur(*img.KImage, radius.d, mask.i = 0, rect.i = 0, strength.d = 1.0)
  Declare.i GaussianBlur(*img.KImage, sigma.d, mask.i = 0, rect.i = 0, strength.d = 1.0)
  Declare.i Grayscale(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i Sepia(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i Invert(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i AdjustBrightness(*img.KImage, delta.d, mask.i = 0, rect.i = 0)
  Declare.i AdjustContrast(*img.KImage, factor.d, mask.i = 0, rect.i = 0)
  Declare.i AdjustSaturation(*img.KImage, factor.d, mask.i = 0, rect.i = 0)
  Declare.i HueRotate(*img.KImage, degrees.d, mask.i = 0, rect.i = 0)
  Declare.i AdjustTemperature(*img.KImage, delta.d, mask.i = 0, rect.i = 0)
  Declare.i Tint(*img.KImage, color.l, amount.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i Threshold(*img.KImage, level.i = 128, mask.i = 0, rect.i = 0)
  Declare.i Posterize(*img.KImage, levels.i = 4, mask.i = 0, rect.i = 0)
  Declare.i GammaCorrection(*img.KImage, gamma.d, mask.i = 0, rect.i = 0)
  Declare.i Levels(*img.KImage, inBlack.d, inWhite.d, gamma.d, outBlack.d = 0.0, outWhite.d = 255.0, mask.i = 0, rect.i = 0)
  Declare.i Sharpen(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i Emboss(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i EdgeDetect(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i Pixelate(*img.KImage, blockSize.i = 8, mask.i = 0, rect.i = 0)
  Declare.i AddNoise(*img.KImage, amount.d = 0.1, seed.i = 1, mask.i = 0, rect.i = 0)
  Declare.i Vignette(*img.KImage, strength.d = 0.6, radius.d = 0.8, mask.i = 0, rect.i = 0)
  Declare.i Colorize(*img.KImage, color.l, mask.i = 0, rect.i = 0)
  Declare.i Duotone(*img.KImage, darkColor.l, lightColor.l, mask.i = 0, rect.i = 0)
  Declare.i Glow(*img.KImage, color.l, radius.d = 8.0, strength.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i DropShadow(*img.KImage, color.l = $80000000, offsetX.i = 2, offsetY.i = 2, blurRadius.d = 4.0, strength.d = 1.0, mask.i = 0, rect.i = 0)
  Declare.i Outline(*img.KImage, color.l, width.i = 1, mask.i = 0, rect.i = 0)
  Declare.i ChromaticAberration(*img.KImage, amount.i = 2, mask.i = 0, rect.i = 0)
  Declare.i Scanlines(*img.KImage, spacing.i = 4, strength.d = 0.35, mask.i = 0, rect.i = 0)
  Declare.i Halftone(*img.KImage, cellSize.i = 6, mask.i = 0, rect.i = 0)

  ; ==========================================================================
  ;  SVG
  ; ==========================================================================
  Declare.i LoadSVGFile(path.s, width.i = 0, height.i = 0)
  Declare.i LoadSVGMemory(*buffer, size.i, width.i = 0, height.i = 0)
  Declare.i RenderSVG(*img.KImage, svg.s, x.d = 0.0, y.d = 0.0, width.d = 0.0, height.d = 0.0, opacity.d = 1.0)
  Declare.i GetSVGSize(svg.s, *width.KDoubleRef, *height.KDoubleRef)

EndDeclareModule


