; ============================================================================
;  Kroma - text rendering and text-on-path
; ============================================================================

Procedure.i __KTextComposite(*ctx.__KContext, *alpha, bw.i, bh.i, x.d, y.d, *paint.__KPaint)
  If *ctx = 0 Or *alpha = 0 Or *paint = 0
    ProcedureReturn 0
  EndIf
  If bw <= 0 Or bh <= 0
    ProcedureReturn 1
  EndIf
  Protected *img.__KImage = *ctx\img
  If Not __KImageValid(*img)
    ProcedureReturn 0
  EndIf
  If *ctx\globalAlpha <= 0.0001
    ProcedureReturn 1
  EndIf

  Protected corners.KPoint
  Protected minX.d = 1.0e30, minY.d = 1.0e30, maxX.d = -1.0e30, maxY.d = -1.0e30
  MatrixTransformPoint(@*ctx\matrix, x, y, @corners)
  minX = corners\x : maxX = corners\x : minY = corners\y : maxY = corners\y
  MatrixTransformPoint(@*ctx\matrix, x + bw, y, @corners)
  If corners\x < minX : minX = corners\x : EndIf
  If corners\x > maxX : maxX = corners\x : EndIf
  If corners\y < minY : minY = corners\y : EndIf
  If corners\y > maxY : maxY = corners\y : EndIf
  MatrixTransformPoint(@*ctx\matrix, x, y + bh, @corners)
  If corners\x < minX : minX = corners\x : EndIf
  If corners\x > maxX : maxX = corners\x : EndIf
  If corners\y < minY : minY = corners\y : EndIf
  If corners\y > maxY : maxY = corners\y : EndIf
  MatrixTransformPoint(@*ctx\matrix, x + bw, y + bh, @corners)
  If corners\x < minX : minX = corners\x : EndIf
  If corners\x > maxX : maxX = corners\x : EndIf
  If corners\y < minY : minY = corners\y : EndIf
  If corners\y > maxY : maxY = corners\y : EndIf

  Protected x0.i = Int(minX) - 1
  Protected y0.i = Int(minY) - 1
  Protected x1.i = Int(maxX) + 2
  Protected y1.i = Int(maxY) + 2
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

  Protected *abuf.__KByteBuf = *alpha
  Protected *dbuf.__KLongBuf = *img\pixels
  Protected useMask.i = Bool(*ctx\hasClipMask And *ctx\clipMask <> 0)
  Protected *mbuf.__KByteBuf
  If useMask
    *mbuf = *ctx\clipMask\pixels
  EndIf
  Protected solid.i = Bool(*paint\kind = #__K_PAINT_SOLID)
  Protected solidColor.l = *paint\color
  Protected col.__KColorRef
  Protected px.i, py.i, idx.i
  Protected ux.d, uy.d, su.d, sv.d
  Protected ix.i, iy.i, fx.d, fy.d
  Protected a00.i, a10.i, a01.i, a11.i
  Protected cov.d, sample.l, sampleA.i, a.d
  Protected gA.d = *ctx\globalAlpha

  For py = y0 To y1 - 1
    For px = x0 To x1 - 1
      ux = *ctx\inv\a * (px + 0.5) + *ctx\inv\c * (py + 0.5) + *ctx\inv\e
      uy = *ctx\inv\b * (px + 0.5) + *ctx\inv\d * (py + 0.5) + *ctx\inv\f
      su = ux - x - 0.5
      sv = uy - y - 0.5
      ix = Int(su)
      iy = Int(sv)
      If ix < -1 Or iy < -1 Or ix >= bw Or iy >= bh
        Continue
      EndIf
      fx = su - ix
      fy = sv - iy
      Protected ix0.i = ix, iy0.i = iy
      Protected ix1.i = ix + 1, iy1.i = iy + 1
      If ix0 < 0 : ix0 = 0 : EndIf
      If iy0 < 0 : iy0 = 0 : EndIf
      If ix1 >= bw : ix1 = bw - 1 : EndIf
      If iy1 >= bh : iy1 = bh - 1 : EndIf
      If ix >= bw : ix = bw - 1 : EndIf
      If iy >= bh : iy = bh - 1 : EndIf
      a00 = *abuf\v[iy0 * bw + ix0]
      a10 = *abuf\v[iy0 * bw + ix1]
      a01 = *abuf\v[iy1 * bw + ix0]
      a11 = *abuf\v[iy1 * bw + ix1]
      cov = (a00 * (1.0 - fx) + a10 * fx) * (1.0 - fy) + (a01 * (1.0 - fx) + a11 * fx) * fy
      cov = cov / 255.0
      If cov <= 0.002
        Continue
      EndIf
      If useMask
        Protected ma.i = *mbuf\v[(py * *ctx\clipMask\stride + px) * 4 + 3]
        If ma = 0
          Continue
        EndIf
        cov = cov * (ma / 255.0)
      EndIf
      If solid
        sample = solidColor
      Else
        __KPaintSample(*paint, @*ctx\inv, ux, uy, @col)
        sample = col\value
      EndIf
      sampleA = (sample >> 24) & $FF
      If sampleA = 0
        Continue
      EndIf
      a = sampleA * cov * gA
      If a < 0.5
        Continue
      EndIf
      idx = py * *img\stride + px
      __KBlendPixelPtr(@*dbuf\v[idx], sample, Int(a + 0.5), *ctx\blend)
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i __KTextDrawBitmap(*ctx.__KContext, *alpha, bw.i, bh.i, x.d, y.d, color.l)
  Protected paint.__KPaint
  paint\kind = #__K_PAINT_SOLID
  paint\color = color
  ProcedureReturn __KTextComposite(*ctx, *alpha, bw, bh, x, y, @paint)
EndProcedure

Procedure.i DrawString(text.s, x.d, y.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  If text = ""
    ProcedureReturn 1
  EndIf
  Protected *font.__KFont = __KFontInternal(*c\font)
  Protected w.KIntRef
  Protected h.KIntRef
  Protected *alpha = __KTextGetBitmap(*c, text, *font, @w, @h)
  If *alpha = 0
    ProcedureReturn 0
  EndIf
  Protected col.i = color
  If col = #KROMA_CURRENT
    col = *c\textColor
  EndIf
  ProcedureReturn __KTextDrawBitmap(*c, *alpha, w\value, h\value, x, y, col)
EndProcedure

Procedure.i DrawStringRotated(text.s, x.d, y.d, degrees.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  Protected saved.KMatrix
  MatrixCopy(@*c\matrix, @saved)
  Protected inv.KMatrix
  MatrixTranslate(@*c\matrix, x, y)
  MatrixRotateDeg(@*c\matrix, degrees)
  MatrixTranslate(@*c\matrix, -x, -y)
  MatrixInvert(@*c\matrix, @*c\inv)
  Protected result.i = DrawString(text, x, y, color, *ctx)
  MatrixCopy(@saved, @*c\matrix)
  MatrixInvert(@*c\matrix, @*c\inv)
  ProcedureReturn result
EndProcedure

Procedure.i DrawStringBox(text.s, *rect.KRect, align.i = #KROMA_ALIGN_LEFT, valign.i = #KROMA_VALIGN_TOP, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  If *rect = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *font.__KFont = __KFontInternal(*c\font)
  Protected tw.d = MeasureTextWidth(text, 0)
  If *c\font <> 0
    tw = MeasureTextWidth(text, *c\font)
  EndIf
  Protected th.d = MeasureTextHeight(text, 0)
  If *c\font <> 0
    th = MeasureTextHeight(text, *c\font)
  EndIf
  Protected tx.d = *rect\x
  Protected ty.d = *rect\y
  Select align
    Case #KROMA_ALIGN_CENTER : tx = *rect\x + (*rect\width - tw) * 0.5
    Case #KROMA_ALIGN_RIGHT  : tx = *rect\x + *rect\width - tw
  EndSelect
  Select valign
    Case #KROMA_VALIGN_MIDDLE : ty = *rect\y + (*rect\height - th) * 0.5
    Case #KROMA_VALIGN_BOTTOM : ty = *rect\y + *rect\height - th
    Case #KROMA_VALIGN_BASELINE : ty = *rect\y + TextAscent(*c\font)
  EndSelect
  ProcedureReturn DrawString(text, tx, ty, color, *ctx)
EndProcedure

Procedure.i DrawStringOnPath(text.s, *path.KPath, offset.d = 0.0, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  If *path = 0 Or *path\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If text = ""
    ProcedureReturn 1
  EndIf
  Protected *font.__KFont = __KFontInternal(*c\font)
  Protected total.d = PathTotalLength(*path)
  If total <= 0.0
    ProcedureReturn 1
  EndIf
  Protected dist.d = offset
  Protected saved.KMatrix
  MatrixCopy(@*c\matrix, @saved)
  Protected i.i, ch.s, cw.d, cw2.d
  Protected pt.KPoint
  Protected angle.KDoubleRef
  Protected ascent.d = TextAscent(*c\font)
  For i = 1 To Len(text)
    ch = Mid(text, i, 1)
    cw = __KTextLineWidth(ch, *font)
    If cw <= 0.0
      cw = *font\size * 0.5
    EndIf
    cw2 = cw * 0.5
    Protected d2.d = dist + cw2
    If d2 > total
      d2 = total
    EndIf
    PathPointAt(*path, d2, @pt, @angle)
    MatrixCopy(@saved, @*c\matrix)
    MatrixTranslate(@*c\matrix, pt\x, pt\y)
    MatrixRotate(@*c\matrix, angle\value)
    MatrixInvert(@*c\matrix, @*c\inv)
    DrawString(ch, -cw2, -ascent, color, *ctx)
    dist = dist + cw
    If dist >= total
      Break
    EndIf
  Next
  MatrixCopy(@saved, @*c\matrix)
  MatrixInvert(@*c\matrix, @*c\inv)
  ProcedureReturn 1
EndProcedure

Procedure.i FillString(text.s, x.d, y.d, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  If text = ""
    ProcedureReturn 1
  EndIf
  Protected *font.__KFont = __KFontInternal(*c\font)
  Protected w.KIntRef
  Protected h.KIntRef
  Protected *alpha = __KTextGetBitmap(*c, text, *font, @w, @h)
  If *alpha = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KTextComposite(*c, *alpha, w\value, h\value, x, y, @*c\fill)
EndProcedure
