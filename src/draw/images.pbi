; ============================================================================
;  Kroma - image blitting
; ============================================================================

Procedure.i __KBlitImageMatrix(*ctx.__KContext, *src.__KImage, *srcRect.KRect, *dstRect.KRect, *imgMat.KMatrix, opacity.d, filter.i)
  If *ctx = 0 Or *src = 0 Or *srcRect = 0 Or *dstRect = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If Not __KImageValid(*src)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If *srcRect\width <= 0.0 Or *srcRect\height <= 0.0
    ProcedureReturn 1
  EndIf
  If *dstRect\width = 0.0 Or *dstRect\height = 0.0
    ProcedureReturn 1
  EndIf
  opacity = __KClampD(opacity, 0.0, 1.0)
  If opacity <= 0.0001 Or *ctx\globalAlpha <= 0.0001
    ProcedureReturn 1
  EndIf

  Protected m.KMatrix
  If *imgMat
    MatrixMultiply(@*ctx\matrix, *imgMat, @m)
  Else
    Protected base.KMatrix
    MatrixIdentity(@base)
    MatrixTranslate(@base, *dstRect\x, *dstRect\y)
    MatrixScale(@base, *dstRect\width / *srcRect\width, *dstRect\height / *srcRect\height)
    MatrixTranslate(@base, -*srcRect\x, -*srcRect\y)
    MatrixMultiply(@*ctx\matrix, @base, @m)
  EndIf
  Protected inv.KMatrix
  If Not MatrixInvert(@m, @inv)
    ProcedureReturn 1
  EndIf

  ; Bounding box of the transformed source rectangle.
  Protected pt.KPoint
  Protected minX.d = 1.0e30, minY.d = 1.0e30, maxX.d = -1.0e30, maxY.d = -1.0e30
  MatrixTransformPoint(@m, *srcRect\x, *srcRect\y, @pt)
  minX = pt\x : maxX = pt\x : minY = pt\y : maxY = pt\y
  MatrixTransformPoint(@m, *srcRect\x + *srcRect\width, *srcRect\y, @pt)
  If pt\x < minX : minX = pt\x : EndIf
  If pt\x > maxX : maxX = pt\x : EndIf
  If pt\y < minY : minY = pt\y : EndIf
  If pt\y > maxY : maxY = pt\y : EndIf
  MatrixTransformPoint(@m, *srcRect\x, *srcRect\y + *srcRect\height, @pt)
  If pt\x < minX : minX = pt\x : EndIf
  If pt\x > maxX : maxX = pt\x : EndIf
  If pt\y < minY : minY = pt\y : EndIf
  If pt\y > maxY : maxY = pt\y : EndIf
  MatrixTransformPoint(@m, *srcRect\x + *srcRect\width, *srcRect\y + *srcRect\height, @pt)
  If pt\x < minX : minX = pt\x : EndIf
  If pt\x > maxX : maxX = pt\x : EndIf
  If pt\y < minY : minY = pt\y : EndIf
  If pt\y > maxY : maxY = pt\y : EndIf

  Protected *img.__KImage = *ctx\img
  If *img = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected x0.i = Int(minX)
  Protected y0.i = Int(minY)
  Protected x1.i = Int(maxX) + 1
  Protected y1.i = Int(maxY) + 1
  If x0 < 0 : x0 = 0 : EndIf
  If y0 < 0 : y0 = 0 : EndIf
  If x1 > *img\width : x1 = *img\width : EndIf
  If y1 > *img\height : y1 = *img\height : EndIf
  If Not RectIsEmpty(@*ctx\clipRect)
    Protected cx0.i = Int(*ctx\clipRect\x)
    Protected cy0.i = Int(*ctx\clipRect\y)
    Protected cx1.i = Int(*ctx\clipRect\x + *ctx\clipRect\width + 0.9999)
    Protected cy1.i = Int(*ctx\clipRect\y + *ctx\clipRect\height + 0.9999)
    If cx0 > x0 : x0 = cx0 : EndIf
    If cy0 > y0 : y0 = cy0 : EndIf
    If cx1 < x1 : x1 = cx1 : EndIf
    If cy1 < y1 : y1 = cy1 : EndIf
  EndIf
  If x1 <= x0 Or y1 <= y0
    ProcedureReturn 1
  EndIf

  Protected *dbuf.__KLongBuf = *img\pixels
  Protected useMask.i = Bool(*ctx\hasClipMask And *ctx\clipMask <> 0)
  Protected *mbuf.__KByteBuf
  If useMask
    *mbuf = *ctx\clipMask\pixels
  EndIf
  Protected right.d = *srcRect\x + *srcRect\width
  Protected bottom.d = *srcRect\y + *srcRect\height
  Protected px.i, py.i, idx.i
  Protected u.d, v.d
  Protected sample.l, sampleA.i, a.d
  Protected gA.d = *ctx\globalAlpha * opacity

  For py = y0 To y1 - 1
    For px = x0 To x1 - 1
      u = inv\a * (px + 0.5) + inv\c * (py + 0.5) + inv\e
      v = inv\b * (px + 0.5) + inv\d * (py + 0.5) + inv\f
      If u < *srcRect\x Or v < *srcRect\y Or u >= right Or v >= bottom
        Continue
      EndIf
      sample = __KSampleKernel(*src, u - 0.5, v - 0.5, filter)
      sampleA = (sample >> 24) & $FF
      If sampleA = 0
        Continue
      EndIf
      a = sampleA * gA
      If useMask
        Protected ma.i = *mbuf\v[(py * *ctx\clipMask\stride + px) * 4 + 3]
        If ma = 0
          Continue
        EndIf
        a = a * (ma / 255.0)
      EndIf
      If a < 0.5
        Continue
      EndIf
      idx = py * *img\stride + px
      __KBlendPixelPtr(@*dbuf\v[idx], sample, Int(a + 0.5), *ctx\blend)
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i BlitImage(*img.KImage, x.d, y.d, width.d = 0.0, height.d = 0.0, opacity.d = 1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *src.__KImage = *img\handle
  If width <= 0.0 : width = *src\width : EndIf
  If height <= 0.0 : height = *src\height : EndIf
  Protected srcRect.KRect
  MakeRect(0, 0, *src\width, *src\height, @srcRect)
  Protected dstRect.KRect
  MakeRect(x, y, width, height, @dstRect)
  ProcedureReturn __KBlitImageMatrix(*c, *src, @srcRect, @dstRect, 0, opacity, #KROMA_FILTER_BILINEAR)
EndProcedure

Procedure.i BlitImageRect(*img.KImage, *src.KRect, *dst.KRect, opacity.d = 1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  ProcedureReturn __KBlitImageMatrix(*c, *img\handle, *src, *dst, 0, opacity, #KROMA_FILTER_BILINEAR)
EndProcedure

Procedure.i BlitImageTransformed(*img.KImage, *matrix.KMatrix, opacity.d = 1.0, filter.i = #KROMA_FILTER_BILINEAR, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *img = 0 Or *img\handle = 0 Or *matrix = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *src.__KImage = *img\handle
  Protected srcRect.KRect
  MakeRect(0, 0, *src\width, *src\height, @srcRect)
  Protected dstRect.KRect
  MakeRect(0, 0, *src\width, *src\height, @dstRect)
  ProcedureReturn __KBlitImageMatrix(*c, *src, @srcRect, @dstRect, *matrix, opacity, filter)
EndProcedure

Procedure.i BlitImageTiled(*img.KImage, x.d, y.d, w.d, h.d, opacity.d = 1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If w <= 0.0 Or h <= 0.0
    ProcedureReturn 1
  EndIf
  Protected *src.__KImage = *img\handle
  If *src\width <= 0 Or *src\height <= 0
    ProcedureReturn 1
  EndIf
  opacity = __KClampD(opacity, 0.0, 1.0)
  If opacity <= 0.0001 Or *c\globalAlpha <= 0.0001
    ProcedureReturn 1
  EndIf

  Protected pt.KPoint
  Protected minX.d = 1.0e30, minY.d = 1.0e30, maxX.d = -1.0e30, maxY.d = -1.0e30
  MatrixTransformPoint(@*c\matrix, x, y, @pt)
  minX = pt\x : maxX = pt\x : minY = pt\y : maxY = pt\y
  MatrixTransformPoint(@*c\matrix, x + w, y, @pt)
  If pt\x < minX : minX = pt\x : EndIf
  If pt\x > maxX : maxX = pt\x : EndIf
  If pt\y < minY : minY = pt\y : EndIf
  If pt\y > maxY : maxY = pt\y : EndIf
  MatrixTransformPoint(@*c\matrix, x, y + h, @pt)
  If pt\x < minX : minX = pt\x : EndIf
  If pt\x > maxX : maxX = pt\x : EndIf
  If pt\y < minY : minY = pt\y : EndIf
  If pt\y > maxY : maxY = pt\y : EndIf
  MatrixTransformPoint(@*c\matrix, x + w, y + h, @pt)
  If pt\x < minX : minX = pt\x : EndIf
  If pt\x > maxX : maxX = pt\x : EndIf
  If pt\y < minY : minY = pt\y : EndIf
  If pt\y > maxY : maxY = pt\y : EndIf

  Protected *canvas.__KImage = *c\img
  Protected x0.i = Int(minX)
  Protected y0.i = Int(minY)
  Protected x1.i = Int(maxX) + 1
  Protected y1.i = Int(maxY) + 1
  If x0 < 0 : x0 = 0 : EndIf
  If y0 < 0 : y0 = 0 : EndIf
  If x1 > *canvas\width : x1 = *canvas\width : EndIf
  If y1 > *canvas\height : y1 = *canvas\height : EndIf
  If x1 <= x0 Or y1 <= y0
    ProcedureReturn 1
  EndIf
  Protected *dbuf.__KLongBuf = *canvas\pixels
  Protected useMask.i = Bool(*c\hasClipMask And *c\clipMask <> 0)
  Protected *mbuf.__KByteBuf
  If useMask
    *mbuf = *c\clipMask\pixels
  EndIf
  Protected sw.d = *src\width
  Protected sh.d = *src\height
  Protected px.i, py.i, ux.d, uy.d, u.d, v.d, idx.i
  Protected sample.l, sampleA.i, a.d
  Protected gA.d = *c\globalAlpha * opacity
  For py = y0 To y1 - 1
    For px = x0 To x1 - 1
      ux = *c\inv\a * (px + 0.5) + *c\inv\c * (py + 0.5) + *c\inv\e
      uy = *c\inv\b * (px + 0.5) + *c\inv\d * (py + 0.5) + *c\inv\f
      If ux < x Or uy < y Or ux >= x + w Or uy >= y + h
        Continue
      EndIf
      u = (ux - x) / sw
      u = (u - Int(u)) * sw
      v = (uy - y) / sh
      v = (v - Int(v)) * sh
      sample = __KSampleKernel(*src, u, v, #KROMA_FILTER_BILINEAR)
      sampleA = (sample >> 24) & $FF
      If sampleA = 0
        Continue
      EndIf
      a = sampleA * gA
      If useMask
        Protected ma.i = *mbuf\v[(py * *c\clipMask\stride + px) * 4 + 3]
        If ma = 0
          Continue
        EndIf
        a = a * (ma / 255.0)
      EndIf
      If a < 0.5
        Continue
      EndIf
      idx = py * *canvas\stride + px
      __KBlendPixelPtr(@*dbuf\v[idx], sample, Int(a + 0.5), *c\blend)
    Next
  Next
  ProcedureReturn 1
EndProcedure
