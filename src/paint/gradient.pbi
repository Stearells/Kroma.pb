; ============================================================================
;  Kroma - gradients and paint sampling
; ============================================================================

Procedure.i __KGradientCreate(type.i)
  Protected *g.__KGradient = AllocateStructure(__KGradient)
  If *g = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *g\type = type
  *g\spread = #KROMA_SPREAD_PAD
  *g\opacity = 1.0
  *g\radius = 100.0
  *g\refCount = 1
  *g\lock = CreateMutex()
  ProcedureReturn *g
EndProcedure

Procedure.i __KGradientRelease(*g.__KGradient)
  If *g = 0
    ProcedureReturn 0
  EndIf
  Protected freeIt.i = 0
  If *g\lock : LockMutex(*g\lock) : EndIf
  *g\refCount = *g\refCount - 1
  If *g\refCount <= 0 : freeIt = 1 : EndIf
  If *g\lock : UnlockMutex(*g\lock) : EndIf
  If freeIt
    If *g\lock : FreeMutex(*g\lock) : EndIf
    FreeStructure(*g)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i NewGradient(type.i = #KROMA_GRADIENT_LINEAR)
  __KEnsureInit()
  If type < #KROMA_GRADIENT_LINEAR Or type > #KROMA_GRADIENT_DIAMOND
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *g.__KGradient = __KGradientCreate(type)
  If *g = 0
    ProcedureReturn 0
  EndIf
  Protected *w.KGradient = AllocateStructure(KGradient)
  If *w = 0
    __KGradientRelease(*g)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *w\handle = *g
  ProcedureReturn *w
EndProcedure

Procedure.i __KGradientInternal(*grad.KGradient)
  If *grad = 0 Or *grad\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  ProcedureReturn *grad\handle
EndProcedure

Procedure.i CloneGradient(*grad.KGradient)
  Protected *src.__KGradient = __KGradientInternal(*grad)
  If *src = 0
    ProcedureReturn 0
  EndIf
  Protected *dst.__KGradient = __KGradientCreate(*src\type)
  If *dst = 0
    ProcedureReturn 0
  EndIf
  *dst\x1 = *src\x1 : *dst\y1 = *src\y1 : *dst\x2 = *src\x2 : *dst\y2 = *src\y2
  *dst\cx = *src\cx : *dst\cy = *src\cy : *dst\radius = *src\radius
  *dst\focusX = *src\focusX : *dst\focusY = *src\focusY
  *dst\startAngle = *src\startAngle : *dst\spread = *src\spread : *dst\opacity = *src\opacity
  If *src\nStops > 0
    ReDim *dst\stops(*src\nStops - 1)
    CopyMemory(@*src\stops(0), @*dst\stops(0), *src\nStops * SizeOf(__KStop))
  EndIf
  *dst\nStops = *src\nStops
  *dst\capStops = *src\nStops
  Protected *w.KGradient = AllocateStructure(KGradient)
  If *w = 0
    __KGradientRelease(*dst)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *w\handle = *dst
  ProcedureReturn *w
EndProcedure

Procedure.i FreeGradient(*grad.KGradient)
  If *grad = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If *grad\handle
    __KGradientRelease(*grad\handle)
  EndIf
  FreeStructure(*grad)
  ProcedureReturn 1
EndProcedure

Procedure.i GradientClearStops(*grad.KGradient)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  *g\nStops = 0
  ProcedureReturn 1
EndProcedure

Procedure.i GradientAddStop(*grad.KGradient, position.d, color.l)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  If *g\nStops >= #KROMA_MAX_STOPS
    ProcedureReturn __KError(#KROMA_ERROR_LIMIT)
  EndIf
  If *g\nStops + 1 > *g\capStops
    Protected newCap.i = *g\capStops
    If newCap < 8 : newCap = 8 : EndIf
    While newCap < *g\nStops + 1
      newCap = newCap * 2
    Wend
    ReDim *g\stops(newCap - 1)
    *g\capStops = newCap
  EndIf
  If position < 0.0 : position = 0.0 : EndIf
  If position > 1.0 : position = 1.0 : EndIf
  ; Insert sorted by position.
  Protected i.i = *g\nStops - 1
  While i >= 0 And *g\stops(i)\pos > position
    *g\stops(i + 1)\pos = *g\stops(i)\pos
    *g\stops(i + 1)\color = *g\stops(i)\color
    i = i - 1
  Wend
  *g\stops(i + 1)\pos = position
  *g\stops(i + 1)\color = __KNormalizeColor(color)
  *g\nStops = *g\nStops + 1
  ProcedureReturn 1
EndProcedure

Procedure.i GradientStopCount(*grad.KGradient)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *g\nStops
EndProcedure

Procedure.i GradientSetLinear(*grad.KGradient, x1.d, y1.d, x2.d, y2.d)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  *g\type = #KROMA_GRADIENT_LINEAR
  *g\x1 = x1 : *g\y1 = y1 : *g\x2 = x2 : *g\y2 = y2
  ProcedureReturn 1
EndProcedure

Procedure.i GradientSetRadial(*grad.KGradient, cx.d, cy.d, radius.d, focusX.d = 0.0, focusY.d = 0.0)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  *g\type = #KROMA_GRADIENT_RADIAL
  *g\cx = cx : *g\cy = cy : *g\radius = radius
  *g\focusX = focusX : *g\focusY = focusY
  ProcedureReturn 1
EndProcedure

Procedure.i GradientSetSweep(*grad.KGradient, cx.d, cy.d, startAngle.d = 0.0)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  *g\type = #KROMA_GRADIENT_SWEEP
  *g\cx = cx : *g\cy = cy : *g\startAngle = startAngle
  ProcedureReturn 1
EndProcedure

Procedure.i GradientSetDiamond(*grad.KGradient, cx.d, cy.d, radius.d)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  *g\type = #KROMA_GRADIENT_DIAMOND
  *g\cx = cx : *g\cy = cy : *g\radius = radius
  ProcedureReturn 1
EndProcedure

Procedure.i GradientSetSpread(*grad.KGradient, spread.i)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  If spread < #KROMA_SPREAD_PAD Or spread > #KROMA_SPREAD_REFLECT
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *g\spread = spread
  ProcedureReturn 1
EndProcedure

Procedure.i GradientSetOpacity(*grad.KGradient, opacity.d)
  Protected *g.__KGradient = __KGradientInternal(*grad)
  If *g = 0
    ProcedureReturn 0
  EndIf
  *g\opacity = __KClampD(opacity, 0.0, 1.0)
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  Paint helpers
; ----------------------------------------------------------------------------
Procedure __KFreePaint(*p.__KPaint)
  If *p = 0
    ProcedureReturn
  EndIf
  If *p\tex
    __KReleaseImage(*p\tex)
    *p\tex = 0
  EndIf
  *p\kind = #__K_PAINT_SOLID
  *p\color = #KROMA_BLACK
  *p\gn = 0
  *p\texHasMat = 0
EndProcedure

Procedure.i __KCopyPaint(*src.__KPaint, *dst.__KPaint)
  If *src = 0 Or *dst = 0
    ProcedureReturn 0
  EndIf
  If *dst\tex
    __KReleaseImage(*dst\tex)
    *dst\tex = 0
  EndIf
  *dst\kind = *src\kind
  *dst\color = *src\color
  *dst\gn = *src\gn
  If *src\gn > 0
    ReDim *dst\gpos(*src\gn - 1)
    ReDim *dst\gcol(*src\gn - 1)
    CopyMemory(@*src\gpos(0), @*dst\gpos(0), *src\gn * 8)
    CopyMemory(@*src\gcol(0), @*dst\gcol(0), *src\gn * 4)
  EndIf
  *dst\gtype = *src\gtype
  *dst\gx1 = *src\gx1 : *dst\gy1 = *src\gy1
  *dst\gx2 = *src\gx2 : *dst\gy2 = *src\gy2
  *dst\gcx = *src\gcx : *dst\gcy = *src\gcy : *dst\gr = *src\gr
  *dst\gfocusX = *src\gfocusX : *dst\gfocusY = *src\gfocusY
  *dst\gstart = *src\gstart
  *dst\gspread = *src\gspread
  *dst\gopacity = *src\gopacity
  *dst\tex = *src\tex
  If *dst\tex
    __KRetainImage(*dst\tex)
  EndIf
  *dst\texMat = *src\texMat
  *dst\texInv = *src\texInv
  *dst\texHasMat = *src\texHasMat
  ProcedureReturn 1
EndProcedure

Procedure.i __KPaintFromGradient(*p.__KPaint, *g.__KGradient)
  If *p = 0 Or *g = 0
    ProcedureReturn 0
  EndIf
  __KFreePaint(*p)
  *p\kind = #__K_PAINT_GRADIENT
  *p\gtype = *g\type
  *p\gx1 = *g\x1 : *p\gy1 = *g\y1 : *p\gx2 = *g\x2 : *p\gy2 = *g\y2
  *p\gcx = *g\cx : *p\gcy = *g\cy : *p\gr = *g\radius
  *p\gfocusX = *g\focusX : *p\gfocusY = *g\focusY
  *p\gstart = *g\startAngle
  *p\gspread = *g\spread
  *p\gopacity = *g\opacity
  *p\gn = *g\nStops
  If *p\gn > 0
    ReDim *p\gpos(*p\gn - 1)
    ReDim *p\gcol(*p\gn - 1)
    Protected i.i
    For i = 0 To *p\gn - 1
      *p\gpos(i) = *g\stops(i)\pos
      *p\gcol(i) = *g\stops(i)\color
    Next
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.d __KGradientSpreadT(t.d, spread.i)
  If spread = #KROMA_SPREAD_REPEAT
    t = t - Int(t)
    If t < 0.0
      t = t + 1.0
    EndIf
    ProcedureReturn t
  EndIf
  If spread = #KROMA_SPREAD_REFLECT
    t = t - Int(t / 2.0) * 2.0
    If t < 0.0
      t = t + 2.0
    EndIf
    If t > 1.0
      t = 2.0 - t
    EndIf
    ProcedureReturn t
  EndIf
  If t < 0.0
    ProcedureReturn 0.0
  EndIf
  If t > 1.0
    ProcedureReturn 1.0
  EndIf
  ProcedureReturn t
EndProcedure

Procedure.l __KPaintGradientColor(*p.__KPaint, t.d)
  If *p\gn <= 0
    ProcedureReturn 0
  EndIf
  If *p\gn = 1
    ProcedureReturn *p\gcol(0)
  EndIf
  t = __KGradientSpreadT(t, *p\gspread)
  If t <= *p\gpos(0)
    ProcedureReturn *p\gcol(0)
  EndIf
  If t >= *p\gpos(*p\gn - 1)
    ProcedureReturn *p\gcol(*p\gn - 1)
  EndIf
  Protected i.i
  For i = 0 To *p\gn - 2
    If t >= *p\gpos(i) And t <= *p\gpos(i + 1)
      Protected span.d = *p\gpos(i + 1) - *p\gpos(i)
      If span <= 0.0000001
        ProcedureReturn *p\gcol(i + 1)
      EndIf
      ProcedureReturn ColorLerp(*p\gcol(i), *p\gcol(i + 1), (t - *p\gpos(i)) / span)
    EndIf
  Next
  ProcedureReturn *p\gcol(*p\gn - 1)
EndProcedure

Procedure.i __KSampleImageBilinear(*img.__KImage, u.d, v.d, *out.__KColorRef)
  If Not __KImageValid(*img)
    *out\value = 0
    ProcedureReturn 0
  EndIf
  Protected x.d = u - 0.5
  Protected y.d = v - 0.5
  Protected x0.i = Int(x)
  Protected y0.i = Int(y)
  Protected fx.d = x - x0
  Protected fy.d = y - y0
  If fx < 0.0 : fx = 0.0 : EndIf
  If fy < 0.0 : fy = 0.0 : EndIf
  If x0 < 0 : x0 = 0 : EndIf
  If y0 < 0 : y0 = 0 : EndIf
  If x0 >= *img\width - 1 : x0 = *img\width - 2 : EndIf
  If y0 >= *img\height - 1 : y0 = *img\height - 2 : EndIf
  If x0 < 0 : x0 = 0 : EndIf
  If y0 < 0 : y0 = 0 : EndIf
  Protected x1.i = x0 + 1
  Protected y1.i = y0 + 1
  If x1 >= *img\width : x1 = *img\width - 1 : EndIf
  If y1 >= *img\height : y1 = *img\height - 1 : EndIf
  Protected *buf.__KLongBuf = *img\pixels
  Protected c00.l = *buf\v[y0 * *img\stride + x0]
  Protected c10.l = *buf\v[y0 * *img\stride + x1]
  Protected c01.l = *buf\v[y1 * *img\stride + x0]
  Protected c11.l = *buf\v[y1 * *img\stride + x1]
  Protected r00.i = c00 & $FF
  Protected g00.i = (c00 >> 8) & $FF
  Protected b00.i = (c00 >> 16) & $FF
  Protected a00.i = (c00 >> 24) & $FF
  Protected r10.i = c10 & $FF
  Protected g10.i = (c10 >> 8) & $FF
  Protected b10.i = (c10 >> 16) & $FF
  Protected a10.i = (c10 >> 24) & $FF
  Protected r01.i = c01 & $FF
  Protected g01.i = (c01 >> 8) & $FF
  Protected b01.i = (c01 >> 16) & $FF
  Protected a01.i = (c01 >> 24) & $FF
  Protected r11.i = c11 & $FF
  Protected g11.i = (c11 >> 8) & $FF
  Protected b11.i = (c11 >> 16) & $FF
  Protected a11.i = (c11 >> 24) & $FF
  Protected r0.d = r00 * (1.0 - fx) + r10 * fx
  Protected g0.d = g00 * (1.0 - fx) + g10 * fx
  Protected b0.d = b00 * (1.0 - fx) + b10 * fx
  Protected a0.d = a00 * (1.0 - fx) + a10 * fx
  Protected r1.d = r01 * (1.0 - fx) + r11 * fx
  Protected g1.d = g01 * (1.0 - fx) + g11 * fx
  Protected b1.d = b01 * (1.0 - fx) + b11 * fx
  Protected a1.d = a01 * (1.0 - fx) + a11 * fx
  Protected rr.d = r0 * (1.0 - fy) + r1 * fy
  Protected gg.d = g0 * (1.0 - fy) + g1 * fy
  Protected bb.d = b0 * (1.0 - fy) + b1 * fy
  Protected aa.d = a0 * (1.0 - fy) + a1 * fy
  *out\value = Color(Int(rr + 0.5), Int(gg + 0.5), Int(bb + 0.5), Int(aa + 0.5))
  ProcedureReturn 1
EndProcedure

Procedure.i __KPaintSample(*p.__KPaint, *inv.KMatrix, x.d, y.d, *outColor.__KColorRef)
  If *p = 0 Or *outColor = 0
    ProcedureReturn 0
  EndIf
  Select *p\kind
    Case #__K_PAINT_SOLID
      *outColor\value = *p\color
      ProcedureReturn 1

    Case #__K_PAINT_GRADIENT
      Protected t.d = 0.0
      Select *p\gtype
        Case #KROMA_GRADIENT_LINEAR
          Protected dx.d = *p\gx2 - *p\gx1
          Protected dy.d = *p\gy2 - *p\gy1
          Protected len2.d = dx * dx + dy * dy
          If len2 > 0.0000001
            t = ((x - *p\gx1) * dx + (y - *p\gy1) * dy) / len2
          EndIf
        Case #KROMA_GRADIENT_RADIAL
          Protected fdx.d = x - (*p\gcx + *p\gfocusX)
          Protected fdy.d = y - (*p\gcy + *p\gfocusY)
          Protected rr.d = *p\gr
          If rr > 0.0000001
            t = Sqr(fdx * fdx + fdy * fdy) / rr
          EndIf
        Case #KROMA_GRADIENT_SWEEP
          t = (ATan2(x - *p\gcx, y - *p\gcy) - *p\gstart) / #KROMA_TAU
        Case #KROMA_GRADIENT_DIAMOND
          If *p\gr > 0.0000001
            t = (Abs(x - *p\gcx) + Abs(y - *p\gcy)) / *p\gr
          EndIf
      EndSelect
      Protected c.l = __KPaintGradientColor(*p, t)
      If *p\gopacity < 0.999
        Protected ga.i = (c >> 24) & $FF
        c = ColorWithAlpha(c, Int(ga * *p\gopacity + 0.5))
      EndIf
      *outColor\value = c
      ProcedureReturn 1

    Case #__K_PAINT_TEXTURE
      If *p\tex = 0
        *outColor\value = 0
        ProcedureReturn 0
      EndIf
      Protected u.d = x
      Protected v.d = y
      If *p\texHasMat
        u = *p\texInv\a * x + *p\texInv\c * y + *p\texInv\e
        v = *p\texInv\b * x + *p\texInv\d * y + *p\texInv\f
      EndIf
      ; Texture brushes repeat across the painted area.
      If *p\tex\width > 0
        u = u - Int(u / *p\tex\width) * *p\tex\width
        If u < 0.0 : u = u + *p\tex\width : EndIf
      EndIf
      If *p\tex\height > 0
        v = v - Int(v / *p\tex\height) * *p\tex\height
        If v < 0.0 : v = v + *p\tex\height : EndIf
      EndIf
      ProcedureReturn __KSampleImageBilinear(*p\tex, u, v, *outColor)
  EndSelect
  *outColor\value = 0
  ProcedureReturn 0
EndProcedure
