; ============================================================================
;  Kroma - drawing context, state stack, paints and clipping
; ============================================================================

Procedure __KContextDefaults(*c.__KContext)
  MatrixIdentity(@*c\matrix)
  MatrixIdentity(@*c\inv)
  *c\fill\kind = #__K_PAINT_SOLID
  *c\fill\color = #KROMA_BLACK
  *c\stroke\kind = #__K_PAINT_SOLID
  *c\stroke\color = #KROMA_WHITE
  *c\textColor = #KROMA_BLACK
  *c\blend = #KROMA_BLEND_NORMAL
  *c\globalAlpha = 1.0
  *c\fillRule = #KROMA_FILL_NONZERO
  *c\strokeWidth = 1.0
  *c\lineCap = #KROMA_CAP_BUTT
  *c\lineJoin = #KROMA_JOIN_MITER
  *c\miterLimit = 4.0
  *c\nDash = 0
  *c\dashOffset = 0.0
  *c\clipRect\x = 0.0
  *c\clipRect\y = 0.0
  *c\clipRect\width = 0.0
  *c\clipRect\height = 0.0
  *c\clipMask = 0
  *c\hasClipMask = 0
  *c\font = @g_kromaDefaultFontWrap
  *c\textAlign = #KROMA_ALIGN_LEFT
  *c\textAA = 1
  *c\outputID = -1
  *c\outputKind = #KROMA_OUTPUT_IMAGE
  *c\outputOffsetX = 0.0
  *c\outputOffsetY = 0.0
  *c\outputAlpha = 1
  *c\outputSmoothing = 1
  *c\mirror = 0
  *c\mirrorW = 0
  *c\mirrorH = 0
  *c\stateStack = 0
  *c\textCache = 0
  *c\covBuf = 0
  *c\covCap = 0
  *c\tmpBuf = 0
  *c\tmpCap = 0
  *c\distBuf = 0
  *c\distCap = 0
  *c\clipStack = 0
EndProcedure

Procedure.i __KContextCreate(*img.__KImage, kind.i, outputID.i)
  If *img = 0
    ProcedureReturn 0
  EndIf
  Protected *c.__KContext = AllocateStructure(__KContext)
  If *c = 0
    ProcedureReturn 0
  EndIf
  *c\img = *img
  __KRetainImage(*img)
  __KContextDefaults(*c)
  *c\outputKind = kind
  *c\outputID = outputID
  Protected *w.KContext = AllocateStructure(KContext)
  If *w = 0
    __KReleaseImage(*img)
    FreeStructure(*c)
    ProcedureReturn 0
  EndIf
  *w\handle = *c
  *c\pub = *w
  *c\pubImage = __KNewWrapper(*img)
  ProcedureReturn *c
EndProcedure

Procedure __KContextFree(*c.__KContext)
  If *c = 0
    ProcedureReturn
  EndIf
  If *c\img
    __KReleaseImage(*c\img)
    *c\img = 0
  EndIf
  If *c\pubImage
    FreeStructure(*c\pubImage)
    *c\pubImage = 0
  EndIf
  __KFreePaint(@*c\fill)
  __KFreePaint(@*c\stroke)
  If *c\clipMask
    __KReleaseClipMask(*c\clipMask)
    *c\clipMask = 0
  EndIf
  If *c\textCache
    __KTextCacheClear(*c\textCache)
    FreeStructure(*c\textCache)
    *c\textCache = 0
  EndIf
  If *c\stateStack
    Protected *st.__KState = *c\stateStack
    Protected *next.__KState
    While *st
      *next = *st\next
      __KFreePaint(@*st\fill)
      __KFreePaint(@*st\stroke)
      If *st\clipMask
        __KReleaseClipMask(*st\clipMask)
      EndIf
      FreeStructure(*st)
      *st = *next
    Wend
    *c\stateStack = 0
  EndIf
  If *c\clipStack
    Protected *cs.__KClipState = *c\clipStack
    Protected *csNext.__KClipState
    While *cs
      *csNext = *cs\next
      If *cs\mask
        __KReleaseClipMask(*cs\mask)
      EndIf
      FreeStructure(*cs)
      *cs = *csNext
    Wend
    *c\clipStack = 0
  EndIf
  If *c\covBuf : FreeMemory(*c\covBuf) : EndIf
  If *c\tmpBuf : FreeMemory(*c\tmpBuf) : EndIf
  If *c\distBuf : FreeMemory(*c\distBuf) : EndIf
  FreeStructure(*c)
EndProcedure

Procedure.i __KCtx(*ctx.KContext = 0)
  If *ctx <> 0
    If *ctx\handle <> 0
      ProcedureReturn *ctx\handle
    EndIf
    ProcedureReturn 0
  EndIf
  ProcedureReturn g_kromaCtxPtr
EndProcedure

Procedure.i __KRetainClipMask(*img.__KImage)
  If *img = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KRetainImage(*img)
EndProcedure

Procedure __KReleaseClipMask(*img.__KImage)
  If *img
    __KReleaseImage(*img)
  EndIf
EndProcedure

; ----------------------------------------------------------------------------
;  Context lifecycle
; ----------------------------------------------------------------------------
Procedure.i Begin(*img.KImage)
  __KEnsureInit()
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *c.__KContext = __KContextCreate(*img\handle, #KROMA_OUTPUT_IMAGE, -1)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *c\prev = g_kromaCtxPtr
  g_kromaCtxPtr = *c
  ProcedureReturn *c\pub
EndProcedure

Procedure.i __KFinishInternal(*c.__KContext)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  __KSyncOutput(*c)
  If g_kromaCtxPtr = *c
    g_kromaCtxPtr = *c\prev
  EndIf
  Protected *pub.KContext = *c\pub
  __KContextFree(*c)
  If *pub
    FreeStructure(*pub)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i Finish(*ctx.KContext = 0)
  If *ctx = 0
    ProcedureReturn __KFinishInternal(g_kromaCtxPtr)
  EndIf
  ProcedureReturn __KFinishInternal(*ctx\handle)
EndProcedure

Procedure.i __KBeginForOutput(outputID.i, width.i, height.i, kind.i)
  __KEnsureInit()
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = __KCreateImageRaw(width, height, 32, #KROMA_TRANSPARENT)
  If *internal = 0
    ProcedureReturn 0
  EndIf
  Protected *c.__KContext = __KContextCreate(*internal, kind, outputID)
  __KReleaseImage(*internal)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *c\prev = g_kromaCtxPtr
  g_kromaCtxPtr = *c
  ProcedureReturn *c\pub
EndProcedure

Procedure.i BeginOutput(outputID.i, width.i, height.i, kind.i = #KROMA_OUTPUT_IMAGE)
  ProcedureReturn __KBeginForOutput(outputID, width, height, kind)
EndProcedure

Procedure.i BeginWindow(window.i, width.i = 0, height.i = 0)
  If Not IsWindow(window)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If width <= 0 : width = WindowWidth(window) : EndIf
  If height <= 0 : height = WindowHeight(window) : EndIf
  ProcedureReturn __KBeginForOutput(window, width, height, #KROMA_OUTPUT_WINDOW)
EndProcedure

Procedure.i BeginCanvas(gadget.i, width.i = 0, height.i = 0)
  If Not IsGadget(gadget)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If GadgetType(gadget) <> #PB_GadgetType_Canvas
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If width <= 0 : width = GadgetWidth(gadget) : EndIf
  If height <= 0 : height = GadgetHeight(gadget) : EndIf
  ProcedureReturn __KBeginForOutput(gadget, width, height, #KROMA_OUTPUT_CANVAS)
EndProcedure

Procedure.i BeginScreen(width.i, height.i)
  If ScreenWidth() <= 0 Or ScreenHeight() <= 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  ProcedureReturn __KBeginForOutput(0, width, height, #KROMA_OUTPUT_SCREEN)
EndProcedure

Procedure.i BeginSprite(sprite.i, width.i = 0, height.i = 0)
  If Not IsSprite(sprite)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If width <= 0 : width = SpriteWidth(sprite) : EndIf
  If height <= 0 : height = SpriteHeight(sprite) : EndIf
  ProcedureReturn __KBeginForOutput(sprite, width, height, #KROMA_OUTPUT_SPRITE)
EndProcedure

Procedure.i BeginImageOutput(pbImage.i, width.i = 0, height.i = 0)
  If Not IsImage(pbImage)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If width <= 0 : width = ImageWidth(pbImage) : EndIf
  If height <= 0 : height = ImageHeight(pbImage) : EndIf
  ProcedureReturn __KBeginForOutput(pbImage, width, height, #KROMA_OUTPUT_IMAGE)
EndProcedure

Procedure.i BeginPrinter(width.i, height.i)
  ProcedureReturn __KBeginForOutput(0, width, height, #KROMA_OUTPUT_PRINTER)
EndProcedure

Procedure.i BeginTexture(texture.i, width.i = 0, height.i = 0)
  If width <= 0 Or height <= 0
    If texture <= 0
      ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
    EndIf
    If width <= 0 : width = TextureWidth(texture) : EndIf
    If height <= 0 : height = TextureHeight(texture) : EndIf
  EndIf
  ProcedureReturn __KBeginForOutput(texture, width, height, #KROMA_OUTPUT_TEXTURE)
EndProcedure

Procedure.i Present(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  ProcedureReturn __KSyncOutput(*c)
EndProcedure

Procedure.i Flush(*ctx.KContext = 0)
  ProcedureReturn Present(*ctx)
EndProcedure

Procedure.i ContextWidth(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0 Or *c\img = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *c\img\width
EndProcedure

Procedure.i ContextHeight(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0 Or *c\img = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *c\img\height
EndProcedure

Procedure.i ContextImage(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *c\pubImage
EndProcedure

Procedure.i CurrentContext()
  Protected *c.__KContext = g_kromaCtxPtr
  If *c = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *c\pub
EndProcedure

Procedure.i SetOutputOffset(x.d, y.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\outputOffsetX = x
  *c\outputOffsetY = y
  ProcedureReturn 1
EndProcedure

Procedure.i SetOutputAlpha(enabled.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\outputAlpha = Bool(enabled)
  ProcedureReturn 1
EndProcedure

Procedure.i SetOutputSmoothing(enabled.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\outputSmoothing = Bool(enabled)
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  State stack
; ----------------------------------------------------------------------------
Procedure.i SaveState(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *s.__KState = AllocateStructure(__KState)
  If *s = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *s\matrix = *c\matrix
  *s\inv = *c\inv
  __KCopyPaint(@*c\fill, @*s\fill)
  __KCopyPaint(@*c\stroke, @*s\stroke)
  *s\textColor = *c\textColor
  *s\blend = *c\blend
  *s\globalAlpha = *c\globalAlpha
  *s\fillRule = *c\fillRule
  *s\strokeWidth = *c\strokeWidth
  *s\lineCap = *c\lineCap
  *s\lineJoin = *c\lineJoin
  *s\miterLimit = *c\miterLimit
  If *c\nDash > 0
    ReDim *s\dash(*c\nDash - 1)
    Protected i.i
    For i = 0 To *c\nDash - 1
      *s\dash(i) = *c\dash(i)
    Next
  EndIf
  *s\nDash = *c\nDash
  *s\dashOffset = *c\dashOffset
  *s\clipRect = *c\clipRect
  *s\clipMask = *c\clipMask
  *s\hasClipMask = *c\hasClipMask
  If *s\clipMask
    __KRetainClipMask(*s\clipMask)
  EndIf
  *s\font = *c\font
  *s\textAlign = *c\textAlign
  *s\textAA = *c\textAA
  *s\next = *c\stateStack
  *c\stateStack = *s
  ProcedureReturn 1
EndProcedure

Procedure.i RestoreState(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *c\stateStack = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *s.__KState = *c\stateStack
  *c\stateStack = *s\next
  *c\matrix = *s\matrix
  *c\inv = *s\inv
  __KFreePaint(@*c\fill)
  __KFreePaint(@*c\stroke)
  *c\fill\kind = #__K_PAINT_SOLID
  *c\stroke\kind = #__K_PAINT_SOLID
  __KCopyPaint(@*s\fill, @*c\fill)
  __KCopyPaint(@*s\stroke, @*c\stroke)
  *c\textColor = *s\textColor
  *c\blend = *s\blend
  *c\globalAlpha = *s\globalAlpha
  *c\fillRule = *s\fillRule
  *c\strokeWidth = *s\strokeWidth
  *c\lineCap = *s\lineCap
  *c\lineJoin = *s\lineJoin
  *c\miterLimit = *s\miterLimit
  *c\nDash = *s\nDash
  If *s\nDash > 0
    ReDim *c\dash(*s\nDash - 1)
    Protected i.i
    For i = 0 To *s\nDash - 1
      *c\dash(i) = *s\dash(i)
    Next
  EndIf
  *c\dashOffset = *s\dashOffset
  If *c\clipMask
    __KReleaseClipMask(*c\clipMask)
  EndIf
  *c\clipRect = *s\clipRect
  *c\clipMask = *s\clipMask
  *c\hasClipMask = *s\hasClipMask
  *s\clipMask = 0
  *c\font = *s\font
  *c\textAlign = *s\textAlign
  *c\textAA = *s\textAA
  __KFreePaint(@*s\fill)
  __KFreePaint(@*s\stroke)
  FreeStructure(*s)
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  Transform
; ----------------------------------------------------------------------------
Procedure.i SetTransform(*m.KMatrix, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0 Or *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  MatrixCopy(*m, @*c\matrix)
  MatrixInvert(@*c\matrix, @*c\inv)
  ProcedureReturn 1
EndProcedure

Procedure.i GetTransform(*out.KMatrix, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  MatrixCopy(@*c\matrix, *out)
  ProcedureReturn 1
EndProcedure

Procedure.i ResetTransform(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  MatrixIdentity(@*c\matrix)
  MatrixIdentity(@*c\inv)
  ProcedureReturn 1
EndProcedure

Procedure.i TranslateContext(x.d, y.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  MatrixTranslate(@*c\matrix, x, y)
  MatrixInvert(@*c\matrix, @*c\inv)
  ProcedureReturn 1
EndProcedure

Procedure.i RotateContext(radians.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  MatrixRotate(@*c\matrix, radians)
  MatrixInvert(@*c\matrix, @*c\inv)
  ProcedureReturn 1
EndProcedure

Procedure.i RotateContextDeg(degrees.d, *ctx.KContext = 0)
  ProcedureReturn RotateContext(degrees * #KROMA_DEG2RAD, *ctx)
EndProcedure

Procedure.i ScaleContext(sx.d, sy.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  MatrixScale(@*c\matrix, sx, sy)
  MatrixInvert(@*c\matrix, @*c\inv)
  ProcedureReturn 1
EndProcedure

Procedure.i SkewContext(kx.d, ky.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  MatrixSkew(@*c\matrix, kx, ky)
  MatrixInvert(@*c\matrix, @*c\inv)
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  Paint setup
; ----------------------------------------------------------------------------
Procedure.i SetFillColor(color.l, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  __KFreePaint(@*c\fill)
  *c\fill\kind = #__K_PAINT_SOLID
  *c\fill\color = __KNormalizeColor(color)
  ProcedureReturn 1
EndProcedure

Procedure.i SetFillGradient(*grad.KGradient, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *c = 0 Or *g = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  ProcedureReturn __KPaintFromGradient(@*c\fill, *g)
EndProcedure

Procedure.i SetFillTexture(*img.KImage, *matrix.KMatrix = 0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  __KFreePaint(@*c\fill)
  *c\fill\kind = #__K_PAINT_TEXTURE
  *c\fill\tex = *img\handle
  __KRetainImage(*img\handle)
  If *matrix
    MatrixCopy(*matrix, @*c\fill\texMat)
    MatrixInvert(*matrix, @*c\fill\texInv)
    *c\fill\texHasMat = 1
  Else
    MatrixIdentity(@*c\fill\texMat)
    MatrixIdentity(@*c\fill\texInv)
    *c\fill\texHasMat = 0
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i SetStrokeColor(color.l, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  __KFreePaint(@*c\stroke)
  *c\stroke\kind = #__K_PAINT_SOLID
  *c\stroke\color = __KNormalizeColor(color)
  ProcedureReturn 1
EndProcedure

Procedure.i SetStrokeGradient(*grad.KGradient, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *c = 0 Or *g = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  ProcedureReturn __KPaintFromGradient(@*c\stroke, *g)
EndProcedure

Procedure.i SetStrokeTexture(*img.KImage, *matrix.KMatrix = 0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  __KFreePaint(@*c\stroke)
  *c\stroke\kind = #__K_PAINT_TEXTURE
  *c\stroke\tex = *img\handle
  __KRetainImage(*img\handle)
  If *matrix
    MatrixCopy(*matrix, @*c\stroke\texMat)
    MatrixInvert(*matrix, @*c\stroke\texInv)
    *c\stroke\texHasMat = 1
  Else
    MatrixIdentity(@*c\stroke\texMat)
    MatrixIdentity(@*c\stroke\texInv)
    *c\stroke\texHasMat = 0
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i SetFillColorAuto(color.i, *ctx.KContext = 0)
  If color = #KROMA_CURRENT
    ProcedureReturn 1
  EndIf
  ProcedureReturn SetFillColor(color, *ctx)
EndProcedure

Procedure.i SetBlendMode(mode.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If mode < #KROMA_BLEND_NORMAL Or mode > #KROMA_BLEND_REPLACE
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *c\blend = mode
  ProcedureReturn 1
EndProcedure

Procedure.i GetBlendMode(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *c\blend
EndProcedure

Procedure.i SetGlobalAlpha(alpha.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\globalAlpha = __KClampD(alpha, 0.0, 1.0)
  ProcedureReturn 1
EndProcedure

Procedure.d GetGlobalAlpha(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0.0
  EndIf
  ProcedureReturn *c\globalAlpha
EndProcedure

Procedure.i SetFillRule(rule.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\fillRule = rule
  ProcedureReturn 1
EndProcedure

Procedure.i SetStrokeWidth(width.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If width < 0.0
    width = 0.0
  EndIf
  *c\strokeWidth = width
  ProcedureReturn 1
EndProcedure

Procedure.d GetStrokeWidth(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0.0
  EndIf
  ProcedureReturn *c\strokeWidth
EndProcedure

Procedure.i SetLineCap(cap.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\lineCap = cap
  ProcedureReturn 1
EndProcedure

Procedure.i SetLineJoin(join.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\lineJoin = join
  ProcedureReturn 1
EndProcedure

Procedure.i SetMiterLimit(limit.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If limit < 1.0 : limit = 1.0 : EndIf
  *c\miterLimit = limit
  ProcedureReturn 1
EndProcedure

Procedure.i SetDash(pattern.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If pattern <= 0.0
    *c\nDash = 0
    ProcedureReturn 1
  EndIf
  ReDim *c\dash(1)
  *c\dash(0) = pattern
  *c\dash(1) = pattern
  *c\nDash = 2
  ProcedureReturn 1
EndProcedure

Procedure.i SetDashPattern(*pattern.Double, count.i, offset.d = 0.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If pattern = 0 Or count <= 0
    *c\nDash = 0
    ProcedureReturn 1
  EndIf
  If count > #KROMA_MAX_DASHES
    count = #KROMA_MAX_DASHES
  EndIf
  ReDim *c\dash(count - 1)
  Protected *patsrc.__KDoubleBuf = *pattern
  Protected i.i
  For i = 0 To count - 1
    *c\dash(i) = *patsrc\v[i]
  Next
  *c\nDash = count
  *c\dashOffset = offset
  ProcedureReturn 1
EndProcedure

Procedure.i ClearDash(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\nDash = 0
  *c\dashOffset = 0.0
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  Clipping
; ----------------------------------------------------------------------------
Procedure.i SetClipRect(*rect.KRect, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0 Or *rect = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected dev.KRect
  MatrixTransformRect(@*c\matrix, *rect, @dev)
  RectNormalize(@dev)
  If Not RectIsEmpty(@*c\clipRect)
    Protected out.KRect
    If Not RectIntersect(@*c\clipRect, @dev, @out)
      *c\clipRect\width = 0.0
      *c\clipRect\height = 0.0
      ProcedureReturn 1
    EndIf
    *c\clipRect = out
  Else
    *c\clipRect = dev
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathCoverage(*flat.__KFlat, x0.i, y0.i, w.i, h.i, *img.__KImage)
  If *flat = 0 Or *img = 0
    ProcedureReturn 0
  EndIf
  Protected *buf.__KLongBuf = *img\pixels
  Protected px.i, py.i, s.i, i.i, last.i
  Protected winding.i
  Protected x0d.d, y0d.d, x1d.d, y1d.d, xi.d, yd.d
  Protected firstX.d, firstY.d, ax.d, ay.d, bx.d, by.d
  For py = y0 To y0 + h - 1
    yd = py + 0.5
    For px = x0 To x0 + w - 1
      winding = 0
      For s = 0 To *flat\ns - 1
        If s < *flat\ns - 1
          last = *flat\start(s + 1) - 1
        Else
          last = *flat\n - 1
        EndIf
        If last - *flat\start(s) < 2
          Continue
        EndIf
        For i = *flat\start(s) To last
          ax = *flat\x(i)
          ay = *flat\y(i)
          If i < last
            bx = *flat\x(i + 1)
            by = *flat\y(i + 1)
          Else
            bx = *flat\x(*flat\start(s))
            by = *flat\y(*flat\start(s))
          EndIf
          Protected b0.i = Bool(ay <= yd)
          Protected b1.i = Bool(by > yd)
          If b0 <> b1
            xi = ax + (yd - ay) * (bx - ax) / (by - ay)
            If xi > px + 0.5
              If by > ay
                winding = winding + 1
              Else
                winding = winding - 1
              EndIf
            EndIf
          EndIf
        Next
      Next
      If winding <> 0
        *buf\v[py * *img\stride + px] = Color(255, 255, 255, 255)
      EndIf
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i __KMakeClipMaskFromPath(*context.__KContext, *path.KPath, *outRect.KRect)
  If *context = 0 Or *path = 0 Or *path\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected flat.__KFlat
  If Not __KFlattenPath(*path\handle, 0.25, @flat)
    ProcedureReturn 0
  EndIf
  __KTransformFlat(@flat, @*context\matrix)
  Protected b.KRect
  If Not __KFlatBounds(@flat, @b)
    __KFreeFlat(@flat)
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *outRect
    *outRect = b
  EndIf
  Protected *img.__KImage = *context\img
  If *img = 0
    __KFreeFlat(@flat)
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected x0.i = Int(b\x)
  Protected y0.i = Int(b\y)
  Protected x1.i = Int(b\x + b\width) + 1
  Protected y1.i = Int(b\y + b\height) + 1
  If x0 < 0 : x0 = 0 : EndIf
  If y0 < 0 : y0 = 0 : EndIf
  If x1 > *img\width : x1 = *img\width : EndIf
  If y1 > *img\height : y1 = *img\height : EndIf
  If x1 <= x0 Or y1 <= y0
    __KFreeFlat(@flat)
    If *context\clipMask
      __KReleaseClipMask(*context\clipMask)
      *context\clipMask = 0
    EndIf
    *context\hasClipMask = 1
    ProcedureReturn 1
  EndIf
  Protected *mask.__KImage = __KCreateImageRaw(*img\width, *img\height, 32, #KROMA_TRANSPARENT)
  If *mask = 0
    __KFreeFlat(@flat)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  __KPathCoverage(@flat, x0, y0, x1 - x0, y1 - y0, *mask)
  __KFreeFlat(@flat)

  If *context\hasClipMask And *context\clipMask
    Protected *mb.__KLongBuf = *mask\pixels
    Protected *ob.__KLongBuf = *context\clipMask\pixels
    Protected total.q = IntQ(*mask\width) * IntQ(*mask\height)
    Protected idx.i
    For idx = 0 To total - 1
      Protected a.i = (*mb\v[idx] >> 24) & $FF
      If a = 0
        Continue
      EndIf
      Protected oa.i = (*ob\v[idx] >> 24) & $FF
      Protected na.i = (a * oa) / 255
      If na <= 0
        *mb\v[idx] = 0
      Else
        *mb\v[idx] = Color(255, 255, 255, na)
      EndIf
    Next
    __KReleaseClipMask(*context\clipMask)
  EndIf

  *context\clipMask = *mask
  *context\hasClipMask = 1
  ProcedureReturn 1
EndProcedure

Procedure.i SetClipPath(*path.KPath, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected r.KRect
  If Not __KMakeClipMaskFromPath(*c, *path, @r)
    ProcedureReturn 0
  EndIf
  ; Intersect the clip rectangle with the path bounds for early rejection.
  Protected dev.KRect
  RectNormalize(@r)
  If Not RectIsEmpty(@*c\clipRect)
    Protected out.KRect
    If RectIntersect(@*c\clipRect, @r, @out)
      *c\clipRect = out
    EndIf
  Else
    *c\clipRect = r
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i ClearClip(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\clipRect\x = 0.0
  *c\clipRect\y = 0.0
  *c\clipRect\width = 0.0
  *c\clipRect\height = 0.0
  If *c\clipMask
    __KReleaseClipMask(*c\clipMask)
    *c\clipMask = 0
  EndIf
  *c\hasClipMask = 0
  ProcedureReturn 1
EndProcedure

Procedure __KPushClip(*c.__KContext)
  Protected *cs.__KClipState = AllocateStructure(__KClipState)
  If *cs = 0
    ProcedureReturn 0
  EndIf
  *cs\rect = *c\clipRect
  *cs\mask = *c\clipMask
  *cs\hasMask = *c\hasClipMask
  If *cs\mask
    __KRetainClipMask(*cs\mask)
  EndIf
  *cs\next = *c\clipStack
  *c\clipStack = *cs
  ProcedureReturn 1
EndProcedure

Procedure.i PushClipRect(*rect.KRect, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If Not __KPushClip(*c)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  ProcedureReturn SetClipRect(*rect, *ctx)
EndProcedure

Procedure.i PushClipPath(*path.KPath, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If Not __KPushClip(*c)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  ProcedureReturn SetClipPath(*path, *ctx)
EndProcedure

Procedure.i PopClip(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *c\clipStack = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *cs.__KClipState = *c\clipStack
  *c\clipStack = *cs\next
  If *c\clipMask
    __KReleaseClipMask(*c\clipMask)
  EndIf
  *c\clipRect = *cs\rect
  *c\clipMask = *cs\mask
  *c\hasClipMask = *cs\hasMask
  FreeStructure(*cs)
  ProcedureReturn 1
EndProcedure

Procedure.i GetClipRect(*out.KRect, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If RectIsEmpty(@*c\clipRect)
    *out\x = 0.0
    *out\y = 0.0
    *out\width = *c\img\width
    *out\height = *c\img\height
  Else
    *out\x = *c\clipRect\x
    *out\y = *c\clipRect\y
    *out\width = *c\clipRect\width
    *out\height = *c\clipRect\height
  EndIf
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  Text state
; ----------------------------------------------------------------------------
Procedure.i SetFont(*font.KFont, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *font = 0
    *c\font = @g_kromaDefaultFontWrap
  ElseIf *font\handle = 0
    *c\font = @g_kromaDefaultFontWrap
  Else
    *c\font = *font
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i GetFont(*ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  If *c\font = 0
    ProcedureReturn @g_kromaDefaultFontWrap
  EndIf
  ProcedureReturn *c\font
EndProcedure

Procedure.i SetTextColor(color.l, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\textColor = __KNormalizeColor(color)
  ProcedureReturn 1
EndProcedure

Procedure.i SetTextAlign(align.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\textAlign = align
  ProcedureReturn 1
EndProcedure

Procedure.i SetTextAntialias(enabled.i, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  *c\textAA = Bool(enabled)
  ProcedureReturn 1
EndProcedure

Procedure.i __KPushedContext(*ctx.__KContext)
  If *ctx = 0
    ProcedureReturn 0
  EndIf
  *ctx\prev = g_kromaCtxPtr
  g_kromaCtxPtr = *ctx
  ProcedureReturn 1
EndProcedure

Procedure __KPopContext()
  Protected *c.__KContext = g_kromaCtxPtr
  If *c
    g_kromaCtxPtr = *c\prev
  EndIf
EndProcedure


Procedure.i __KPaintForColor(*ctx.__KContext, color.i, isStroke.i, *temp.__KPaint)
  If color = #KROMA_CURRENT
    If isStroke
      ProcedureReturn @*ctx\stroke
    EndIf
    ProcedureReturn @*ctx\fill
  EndIf
  *temp\kind = #__K_PAINT_SOLID
  *temp\color = __KNormalizeColor(color)
  *temp\tex = 0
  *temp\gn = 0
  ProcedureReturn *temp
EndProcedure
Procedure.i __KResolvePaint(*ctx.__KContext, color.i, isStroke.i, *temp.__KPaint, *outPaint.__KPaint)
  If *ctx = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *paint.__KPaint = __KPaintForColor(*ctx, color, isStroke, *temp)
  If *outPaint
    *outPaint = *paint
  EndIf
  ProcedureReturn 1
EndProcedure
