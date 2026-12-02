; ============================================================================
;  Kroma - 8-bit masks
; ============================================================================

Procedure.i __KMaskCreate(width.i, height.i, value.i)
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *m.__KMask = AllocateStructure(__KMask)
  If *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *m\width = width
  *m\height = height
  *m\stride = width
  *m\bits = AllocateMemory(IntQ(width) * IntQ(height))
  If *m\bits = 0
    FreeStructure(*m)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *m\refCount = 1
  *m\lock = CreateMutex()
  FillMemory(*m\bits, IntQ(width) * IntQ(height), __KClampI(value, 0, 255))
  ProcedureReturn *m
EndProcedure

Procedure.i __KMaskRetain(*m.__KMask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  If *m\lock : LockMutex(*m\lock) : EndIf
  *m\refCount = *m\refCount + 1
  If *m\lock : UnlockMutex(*m\lock) : EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KMaskRelease(*m.__KMask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  Protected freeIt.i = 0
  If *m\lock : LockMutex(*m\lock) : EndIf
  *m\refCount = *m\refCount - 1
  If *m\refCount <= 0 : freeIt = 1 : EndIf
  If *m\lock : UnlockMutex(*m\lock) : EndIf
  If freeIt
    If *m\bits : FreeMemory(*m\bits) : EndIf
    If *m\lock : FreeMutex(*m\lock) : EndIf
    FreeStructure(*m)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KMaskInternal(*mask.KMask)
  If *mask = 0 Or *mask\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  ProcedureReturn *mask\handle
EndProcedure

Procedure.i NewMask(width.i, height.i, value.i = 255)
  __KEnsureInit()
  Protected *m.__KMask = __KMaskCreate(width, height, value)
  If *m = 0
    ProcedureReturn 0
  EndIf
  Protected *w.KMask = AllocateStructure(KMask)
  If *w = 0
    __KMaskRelease(*m)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *w\handle = *m
  ProcedureReturn *w
EndProcedure

Procedure.i CloneMask(*mask.KMask)
  Protected *src.__KMask = __KMaskInternal(*mask)
  If *src = 0
    ProcedureReturn 0
  EndIf
  Protected *dst.__KMask = __KMaskCreate(*src\width, *src\height, 0)
  If *dst = 0
    ProcedureReturn 0
  EndIf
  CopyMemory(*src\bits, *dst\bits, IntQ(*src\width) * IntQ(*src\height))
  Protected *w.KMask = AllocateStructure(KMask)
  If *w = 0
    __KMaskRelease(*dst)
    ProcedureReturn 0
  EndIf
  *w\handle = *dst
  ProcedureReturn *w
EndProcedure

Procedure.i FreeMask(*mask.KMask)
  If *mask = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If *mask\handle
    __KMaskRelease(*mask\handle)
  EndIf
  FreeStructure(*mask)
  ProcedureReturn 1
EndProcedure

Procedure.i MaskWidth(*mask.KMask)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *m\width
EndProcedure

Procedure.i MaskHeight(*mask.KMask)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *m\height
EndProcedure

Procedure.i MaskBits(*mask.KMask)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *m\bits
EndProcedure

Procedure.i MaskGet(*mask.KMask, x.i, y.i)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  If x < 0 Or y < 0 Or x >= *m\width Or y >= *m\height
    ProcedureReturn 0
  EndIf
  Protected *b.__KByteBuf = *m\bits
  ProcedureReturn *b\v[y * *m\stride + x]
EndProcedure

Procedure.i MaskSet(*mask.KMask, x.i, y.i, value.i)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  If x < 0 Or y < 0 Or x >= *m\width Or y >= *m\height
    ProcedureReturn 0
  EndIf
  Protected *b.__KByteBuf = *m\bits
  *b\v[y * *m\stride + x] = __KClampI(value, 0, 255)
  ProcedureReturn 1
EndProcedure

Procedure.i MaskFill(*mask.KMask, value.i)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  FillMemory(*m\bits, IntQ(*m\width) * IntQ(*m\height), __KClampI(value, 0, 255))
  ProcedureReturn 1
EndProcedure

Procedure.i MaskFillRect(*mask.KMask, x.d, y.d, w.d, h.d, value.i = 255)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  If w < 0.0 : x = x + w : w = -w : EndIf
  If h < 0.0 : y = y + h : h = -h : EndIf
  Protected x0.i = __KClampI(Int(x), 0, *m\width)
  Protected y0.i = __KClampI(Int(y), 0, *m\height)
  Protected x1.i = __KClampI(Int(x + w + 0.9999), 0, *m\width)
  Protected y1.i = __KClampI(Int(y + h + 0.9999), 0, *m\height)
  Protected v.a = __KClampI(value, 0, 255)
  Protected *b.__KByteBuf = *m\bits
  Protected px.i, py.i
  For py = y0 To y1 - 1
    For px = x0 To x1 - 1
      *b\v[py * *m\stride + px] = v
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i MaskFillEllipse(*mask.KMask, cx.d, cy.d, rx.d, ry.d, value.i = 255)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  If rx <= 0.0 Or ry <= 0.0
    ProcedureReturn 0
  EndIf
  Protected x0.i = __KClampI(Int(cx - rx - 1.0), 0, *m\width)
  Protected y0.i = __KClampI(Int(cy - ry - 1.0), 0, *m\height)
  Protected x1.i = __KClampI(Int(cx + rx + 1.0), 0, *m\width)
  Protected y1.i = __KClampI(Int(cy + ry + 1.0), 0, *m\height)
  Protected *b.__KByteBuf = *m\bits
  Protected px.i, py.i
  Protected nx.d, ny.d, dist.d, aa.d
  Protected v.i = __KClampI(value, 0, 255)
  For py = y0 To y1 - 1
    For px = x0 To x1 - 1
      nx = (px + 0.5 - cx) / rx
      ny = (py + 0.5 - cy) / ry
      dist = Sqr(nx * nx + ny * ny)
      aa = (1.0 - dist) * Sqr(rx * ry) * 0.5 + 0.5
      If aa > 1.0 : aa = 1.0 : EndIf
      If aa > 0.0
        Protected old.i = *b\v[py * *m\stride + px]
        Protected nv.i = old + Int((v - old) * aa + 0.5)
        *b\v[py * *m\stride + px] = __KClampI(nv, 0, 255)
      EndIf
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i MaskFillPath(*mask.KMask, *path.KPath, value.i = 255)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0 Or *path = 0 Or *path\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected flat.__KFlat
  If Not __KFlattenPath(*path\handle, 0.25, @flat)
    ProcedureReturn 0
  EndIf
  Protected *b.__KByteBuf = *m\bits
  Protected px.i, py.i
  Protected v.i = __KClampI(value, 0, 255)
  Protected winding.i
  Protected s.i, i.i, last.i, x0.d, y0.d, x1.d, y1.d, xi.d
  For py = 0 To *m\height - 1
    For px = 0 To *m\width - 1
      winding = 0
      For s = 0 To flat\ns - 1
        If s < flat\ns - 1
          last = flat\start(s + 1) - 1
        Else
          last = flat\n - 1
        EndIf
        For i = flat\start(s) To last
          x0 = flat\x(i) : y0 = flat\y(i)
          If i < last
            x1 = flat\x(i + 1) : y1 = flat\y(i + 1)
          Else
            x1 = flat\x(flat\start(s)) : y1 = flat\y(flat\start(s))
          EndIf
          If (Bool(y0 > py + 0.5) ! Bool(y1 > py + 0.5))
            xi = x0 + (py + 0.5 - y0) * (x1 - x0) / (y1 - y0)
            If xi > px + 0.5
              If y1 > y0
                winding = winding + 1
              Else
                winding = winding - 1
              EndIf
            EndIf
          EndIf
        Next
      Next
      If winding <> 0
        *b\v[py * *m\stride + px] = v
      EndIf
    Next
  Next
  __KFreeFlat(@flat)
  ProcedureReturn 1
EndProcedure

Procedure.i MaskFromImage(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  Protected *m.__KMask = __KMaskCreate(*internal\width, *internal\height, 0)
  If *m = 0
    ProcedureReturn 0
  EndIf
  Protected *src.__KLongBuf = *internal\pixels
  Protected *b.__KByteBuf = *m\bits
  Protected total.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i, c.l, r.i, g.i, bl.i
  For i = 0 To total - 1
    c = *src\v[i]
    r = c & $FF
    g = (c >> 8) & $FF
    bl = (c >> 16) & $FF
    ; Perceptual luminance of the colour channels.  Use MaskFromAlpha when the
    ; intent is explicitly the alpha channel.
    *b\v[i] = (r * 299 + g * 587 + bl * 114) / 1000
  Next
  Protected *w.KMask = AllocateStructure(KMask)
  If *w = 0
    __KMaskRelease(*m)
    ProcedureReturn 0
  EndIf
  *w\handle = *m
  ProcedureReturn *w
EndProcedure

Procedure.i MaskFromAlpha(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  Protected *m.__KMask = __KMaskCreate(*internal\width, *internal\height, 0)
  If *m = 0
    ProcedureReturn 0
  EndIf
  Protected *src.__KLongBuf = *internal\pixels
  Protected *b.__KByteBuf = *m\bits
  Protected total.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i, c.l
  For i = 0 To total - 1
    c = *src\v[i]
    *b\v[i] = (c >> 24) & $FF
  Next
  Protected *w.KMask = AllocateStructure(KMask)
  If *w = 0
    __KMaskRelease(*m)
    ProcedureReturn 0
  EndIf
  *w\handle = *m
  ProcedureReturn *w
EndProcedure

Procedure.i MaskInvert(*mask.KMask)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  Protected *b.__KByteBuf = *m\bits
  Protected total.q = IntQ(*m\width) * IntQ(*m\height)
  Protected i.i
  For i = 0 To total - 1
    *b\v[i] = 255 - *b\v[i]
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i MaskBlur(*mask.KMask, radius.d)
  Protected *m.__KMask = __KMaskInternal(*mask)
  If *m = 0
    ProcedureReturn 0
  EndIf
  Protected r.i = Int(radius + 0.5)
  If r < 1
    ProcedureReturn 1
  EndIf
  If r > 256 : r = 256 : EndIf
  Protected count.q = IntQ(*m\width) * IntQ(*m\height)
  Protected *tmp = AllocateMemory(count.q)
  If *tmp = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *src.__KByteBuf = *m\bits
  Protected *dst.__KByteBuf = *tmp
  Protected x.i, y.i, k.i, sum.i, n.i
  ; Horizontal pass.
  For y = 0 To *m\height - 1
    For x = 0 To *m\width - 1
      sum = 0 : n = 0
      For k = x - r To x + r
        If k >= 0 And k < *m\width
          sum = sum + *src\v[y * *m\stride + k]
          n = n + 1
        EndIf
      Next
      *dst\v[y * *m\width + x] = sum / n
    Next
  Next
  ; Vertical pass.
  For y = 0 To *m\height - 1
    For x = 0 To *m\width - 1
      sum = 0 : n = 0
      For k = y - r To y + r
        If k >= 0 And k < *m\height
          sum = sum + *dst\v[k * *m\width + x]
          n = n + 1
        EndIf
      Next
      *src\v[y * *m\stride + x] = sum / n
    Next
  Next
  FreeMemory(*tmp)
  ProcedureReturn 1
EndProcedure

Procedure.i MaskCombine(*dst.KMask, *src.KMask, mode.i = #KROMA_MASK_MULTIPLY, opacity.d = 1.0)
  Protected *d.__KMask = __KMaskInternal(*dst)
  Protected *s.__KMask = __KMaskInternal(*src)
  If *d = 0 Or *s = 0
    ProcedureReturn 0
  EndIf
  Protected w.i = *d\width
  Protected h.i = *d\height
  If *s\width < w : w = *s\width : EndIf
  If *s\height < h : h = *s\height : EndIf
  Protected *bd.__KByteBuf = *d\bits
  Protected *bs.__KByteBuf = *s\bits
  Protected x.i, y.i, a.i, b.i, r.i
  opacity = __KClampD(opacity, 0.0, 1.0)
  For y = 0 To h - 1
    For x = 0 To w - 1
      a = *bd\v[y * *d\stride + x]
      b = *bs\v[y * *s\stride + x]
      Select mode
        Case #KROMA_MASK_ADD
          r = a + b
        Case #KROMA_MASK_SUBTRACT
          r = a - b
        Case #KROMA_MASK_MULTIPLY
          r = (a * b) / 255
        Case #KROMA_MASK_SCREEN
          r = 255 - ((255 - a) * (255 - b)) / 255
        Default
          r = b
      EndSelect
      r = a + Int((r - a) * opacity)
      *bd\v[y * *d\stride + x] = __KClampI(r, 0, 255)
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i MaskGradient(*mask.KMask, *grad.KGradient)
  Protected *m.__KMask = __KMaskInternal(*mask)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *m = 0 Or *g = 0
    ProcedureReturn 0
  EndIf
  Protected paint.__KPaint
  paint\kind = #__K_PAINT_SOLID
  paint\color = #KROMA_WHITE
  __KPaintFromGradient(@paint, *g)
  Protected identity.KMatrix
  MatrixIdentity(@identity)
  Protected col.__KColorRef
  Protected *b.__KByteBuf = *m\bits
  Protected x.i, y.i
  For y = 0 To *m\height - 1
    For x = 0 To *m\width - 1
      __KPaintSample(@paint, @identity, x + 0.5, y + 0.5, @col)
      *b\v[y * *m\stride + x] = (col\value >> 24) & $FF
    Next
  Next
  __KFreePaint(@paint)
  ProcedureReturn 1
EndProcedure
