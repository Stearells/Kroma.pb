; ============================================================================
;  Kroma - private core: constants, structures, runtime state
; ============================================================================

; ----------------------------------------------------------------------------
;  Bulk-access helpers.  Casting an allocated buffer to these structures gives
;  the compiler a fast, bounds-free indexed access pattern.
; ----------------------------------------------------------------------------
Structure __KLongBuf
  v.l[0]
EndStructure

Structure __KByteBuf
  v.a[0]
EndStructure

Structure __KShortBuf
  v.w[0]
EndStructure

Structure __KDoubleBuf
  v.d[0]
EndStructure

Structure __KFloatBuf
  v.f[0]
EndStructure

Structure __KIntRef
  value.i
EndStructure

Structure __KColorRef
  value.l
EndStructure

Structure __KDoubleRef
  value.d
EndStructure

Structure __KMatrix3
  m11.d
  m12.d
  m13.d
  m21.d
  m22.d
  m23.d
  m31.d
  m32.d
  m33.d
EndStructure

; ----------------------------------------------------------------------------
;  Image
; ----------------------------------------------------------------------------
Structure __KImage
  width.i
  height.i
  stride.i              ; in pixels
  depth.i               ; 24 or 32
  flags.i
  *pixels               ; RGBA, native PureBasic order ($AABBGGRR)
  *lock
  refCount.i
  pbImage.i             ; PB mirror image number, or -1
  pbWidth.i
  pbHeight.i
  pbDirty.i
  *userData
  format.i
  frames.i
EndStructure

#__K_IMAGE_HAS_ALPHA   = 1
#__K_IMAGE_PREMULTIPLIED = 2
#__K_IMAGE_READONLY    = 4

; ----------------------------------------------------------------------------
;  Path
; ----------------------------------------------------------------------------
#__K_PATH_MOVE  = 0
#__K_PATH_LINE  = 1
#__K_PATH_QUAD  = 2
#__K_PATH_CUBIC = 3
#__K_PATH_CLOSE = 4

Structure __KPath
  Array cmd.b(0)
  Array num.d(0)
  ncmd.i
  nnum.i
  capCmd.i
  capNum.i
  refCount.i
  *lock
EndStructure

; ----------------------------------------------------------------------------
;  Gradient
; ----------------------------------------------------------------------------
Structure __KStop
  pos.d
  color.l
EndStructure

Structure __KGradient
  type.i
  x1.d
  y1.d
  x2.d
  y2.d
  cx.d
  cy.d
  radius.d
  focusX.d
  focusY.d
  startAngle.d
  spread.i
  opacity.d
  Array stops.__KStop(0)
  nStops.i
  capStops.i
  refCount.i
  *lock
EndStructure

; ----------------------------------------------------------------------------
;  Paint (self-contained snapshot, no external lifetime dependencies except
;  an optional retained texture image)
; ----------------------------------------------------------------------------
#__K_PAINT_SOLID    = 0
#__K_PAINT_GRADIENT = 1
#__K_PAINT_TEXTURE  = 2

Structure __KPaint
  kind.i
  color.l
  Array gpos.d(0)
  Array gcol.l(0)
  gn.i
  gtype.i
  gx1.d
  gy1.d
  gx2.d
  gy2.d
  gcx.d
  gcy.d
  gr.d
  gfocusX.d
  gfocusY.d
  gstart.d
  gspread.i
  gopacity.d
  *tex.__KImage
  texMat.KMatrix
  texInv.KMatrix
  texHasMat.i
EndStructure

; ----------------------------------------------------------------------------
;  Font
; ----------------------------------------------------------------------------
Structure __KFont
  pbNo.i
  name.s
  size.d
  flags.i
  refCount.i
  *lock
EndStructure

; ----------------------------------------------------------------------------
;  Text cache
; ----------------------------------------------------------------------------
Structure __KTextBitmap
  key.s
  width.i
  height.i
  *alpha
  *next.__KTextBitmap
EndStructure

Structure __KTextCache
  *head.__KTextBitmap
  count.i
  bytes.q
EndStructure

#__K_TEXT_CACHE_MAX_ENTRIES = 512
#__K_TEXT_CACHE_MAX_BYTES   = 16777216

; ----------------------------------------------------------------------------
;  Flattened path
; ----------------------------------------------------------------------------
Structure __KFlat
  Array x.d(0)
  Array y.d(0)
  Array start.i(0)
  Array closed.i(0)
  n.i
  cap.i
  ns.i
  capStart.i
EndStructure

; ----------------------------------------------------------------------------
;  Context
; ----------------------------------------------------------------------------
Structure __KState
  matrix.KMatrix
  inv.KMatrix
  fill.__KPaint
  stroke.__KPaint
  textColor.l
  blend.i
  globalAlpha.d
  fillRule.i
  strokeWidth.d
  lineCap.i
  lineJoin.i
  miterLimit.d
  Array dash.d(0)
  nDash.i
  dashOffset.d
  clipRect.KRect
  *clipMask.__KImage
  hasClipMask.i
  *font.KFont
  textAlign.i
  textAA.i
  *next.__KState
EndStructure

Structure __KContext
  *img.__KImage

  matrix.KMatrix
  inv.KMatrix

  fill.__KPaint
  stroke.__KPaint
  textColor.l

  blend.i
  globalAlpha.d
  fillRule.i

  strokeWidth.d
  lineCap.i
  lineJoin.i
  miterLimit.d
  Array dash.d(0)
  nDash.i
  dashOffset.d

  clipRect.KRect
  *clipMask.__KImage
  hasClipMask.i

  *font.KFont
  textAlign.i
  textAA.i

  outputID.i
  outputKind.i
  outputOffsetX.d
  outputOffsetY.d
  outputAlpha.i
  outputSmoothing.i
  mirror.i
  mirrorW.i
  mirrorH.i

  *stateStack.__KState
  *textCache.__KTextCache

  *covBuf
  covCap.q
  *tmpBuf
  tmpCap.q
  *distBuf
  distCap.q

  *prev.__KContext
  *pub.KContext
  *pubImage.KImage
  *clipStack.__KClipState
EndStructure

Structure __KClipState
  rect.KRect
  *mask.__KImage
  hasMask.i
  *next.__KClipState
EndStructure

Structure __KMask
  width.i
  height.i
  stride.i
  *bits
  refCount.i
  *lock
EndStructure

; ----------------------------------------------------------------------------
;  Global runtime state
; ----------------------------------------------------------------------------
Global g_kromaInitLock.i = CreateMutex()
Global g_kromaPBLock.i   = CreateMutex()
Global g_kromaInit.i     = 0
Global g_kromaRng.q      = $9E3779B97F4A7C15
Threaded g_kromaError.i  = 0
Threaded g_kromaErrorText.s = ""
Global g_kromaCtxPtr.i = 0

; ----------------------------------------------------------------------------
;  Forward declarations for private helpers shared between source files
; ----------------------------------------------------------------------------
Declare   __KEnsureInit()
Declare.i __KError(code.i)
Declare.i __KErrorText(code.i, message.s)
Declare.s __KErrorString(code.i)
Declare.i __KLockImage(*img.__KImage)
Declare   __KUnlockImage(*img.__KImage)
Declare.i __KLockPB()
Declare   __KUnlockPB()

Declare.i __KRetainImage(*img.__KImage)
Declare.i __KReleaseImage(*img.__KImage)
Declare.i __KCreateImageRaw(width.i, height.i, depth.i, color.l)
Declare.i __KImageValid(*img.__KImage)
Declare.i __KResizeImageRaw(*img.__KImage, width.i, height.i, color.l)
Declare.i __KCopyPaint(*src.__KPaint, *dst.__KPaint)
Declare   __KFreePaint(*p.__KPaint)
Declare.i __KRetainClipMask(*img.__KImage)
Declare   __KReleaseClipMask(*img.__KImage)
Declare.i __KFlattenPath(*path.__KPath, tolerance.d, *out.__KFlat)
Declare.i __KPathFromSVGData(svg.s)
Declare   __KFreeFlat(*flat.__KFlat)
Declare.i __KTransformFlat(*flat.__KFlat, *m.KMatrix)
Declare.i __KRasterizeFill(*flat.__KFlat, *ctx.__KContext, fillRule.i, *bounds.KRect)
Declare.i __KRasterizeStroke(*flat.__KFlat, *ctx.__KContext)
Declare.i __KPaintSample(*p.__KPaint, *inv.KMatrix, x.d, y.d, *outColor.__KColorRef)
Declare.i __KBlendPixelPtr(dstPtr, srcColor.l, alpha.i, mode.i)
Declare.i __KBlendSpanPtr(dstPtr, count.i, srcColor.l, alpha.i, mode.i)
Declare.i __KContextFillCoverage(*ctx.__KContext, *cov, x0.i, y0.i, w.i, h.i, *paint.__KPaint, *inv.KMatrix)
Declare.i __KDrawFlatFill(*ctx.__KContext, *flat.__KFlat, *paint.__KPaint, fillRule.i)
Declare.i __KDrawFlatStroke(*ctx.__KContext, *flat.__KFlat, *paint.__KPaint, width.d, cap.i, join.i, miter.d, Array dash.d(1), nDash.i, dashOffset.d)
Declare.i __KBuildStrokeFlat(*src.__KFlat, width.d, cap.i, join.i, miter.d, Array dash.d(1), nDash.i, dashOffset.d, *out.__KFlat)
Declare.i __KTextGetBitmap(*ctx.__KContext, text.s, *font.__KFont, *outW.__KIntRef, *outH.__KIntRef)
Declare   __KTextCacheClear(*cache.__KTextCache)
Declare.i __KPBBeginImage(imageNo.i)
Declare   __KPBEndImage()
Declare.i __KSyncImageToPB(*img.__KImage, *ctx.__KContext)
Declare.i __KSyncPBToImage(*img.__KImage, imageNo.i)
Declare.i __KApplyEffectMasked(*img.__KImage, effect.i, amount.d, radius.d, color.l, *mask.__KImage, *rect.KRect)

Declare.i __KPathCreate()
Declare.i __KPathRetain(*p.__KPath)
Declare.i __KPathRelease(*p.__KPath)
Declare.i __KPathCmd(*p.__KPath, cmd.i)
Declare.i __KPathNum(*p.__KPath, value.d)
Declare.i __KPathPush(*p.__KPath, cmd.i, count.i)
Declare.i __KPaintFromGradient(*p.__KPaint, *g.__KGradient)
Declare.i __KGradientInternal(*grad.KGradient)
Declare.i __KFlatEnsurePoints(*flat.__KFlat, need.i)
Declare.i __KFlatAppend(*flat.__KFlat, x.d, y.d)
Declare.i __KFlatBeginSub(*flat.__KFlat, x.d, y.d)
Declare   __KFlatMarkClosed(*flat.__KFlat)
Declare.i __KFlatBounds(*flat.__KFlat, *out.KRect)
Declare   __KFlatOrientSub(*f.__KFlat, sub.i, wantNegative.i)
Declare.i __KCtx(*ctx.KContext = 0)
Declare.i __KDrawPathInternal(*ctx.__KContext, *path.KPath, *paint.__KPaint, isStroke.i, width.d)
Declare.i __KDrawShapePath(*ctx.__KContext, *path.KPath, fillColor.i, strokeColor.i, width.d, doFill.i, doStroke.i)
Declare.i __KDefaultFont()
Declare.i __KMaskInternal(*mask.KMask)
Declare.i __KMaskCreate(width.i, height.i, value.i)
Declare.i __KMaskRetain(*m.__KMask)
Declare.i __KMaskRelease(*m.__KMask)
Declare.i __KBlitImageMatrix(*ctx.__KContext, *src.__KImage, *srcRect.KRect, *dstRect.KRect, *imgMat.KMatrix, opacity.d, filter.i)
Declare.i __KMakeClipMaskFromPath(*ctx.__KContext, *path.KPath, *outRect.KRect)
Declare.i __KTextDrawBitmap(*ctx.__KContext, *alpha, bw.i, bh.i, x.d, y.d, color.l)
Declare.i __KPushedContext(*ctx.__KContext)
Declare   __KPopContext()
Declare.i __KSyncOutput(*ctx.__KContext)
Declare.i __KResolvePaint(*ctx.__KContext, color.i, isStroke.i, *temp.__KPaint, *outPaint.__KPaint)
Declare.i __KParseSVGToImage(svg.s, outW.i, outH.i)
Declare.i __KEffectMaskPtr(mask.i)
Declare.i __KEffectRectPtr(rect.i)
