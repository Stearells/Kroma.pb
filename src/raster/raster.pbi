; ============================================================================
;  Kroma - anti-aliased scanline rasterizer
;
;  Coverage is computed with four vertical subsamples per pixel row and exact
;  horizontal span coverage, which gives smooth edges at a fraction of the
;  cost of full super-sampling.
; ============================================================================

Structure __KEdge
  x0.d
  y0.d
  x1.d
  y1.d
  ymin.d
  ymax.d
  dir.i
EndStructure

Procedure __KAddCovSpan(*cov.__KFloatBuf, cw.i, row.i, xa.d, xb.d)
  If xb <= xa
    ProcedureReturn
  EndIf
  If xa < 0.0 : xa = 0.0 : EndIf
  If xb > cw : xb = cw : EndIf
  If xb <= xa
    ProcedureReturn
  EndIf
  Protected ia.i = Int(xa)
  Protected ib.i = Int(xb)
  If ia >= cw : ia = cw - 1 : EndIf
  If ib >= cw : ib = cw - 1 : EndIf
  If ia < 0 : ia = 0 : EndIf
  If ib < 0 : ib = 0 : EndIf
  Protected base.i = row * cw
  If ia = ib
    *cov\v[base + ia] = *cov\v[base + ia] + (xb - xa) * 0.25
    ProcedureReturn
  EndIf
  *cov\v[base + ia] = *cov\v[base + ia] + (ia + 1 - xa) * 0.25
  Protected i.i
  For i = ia + 1 To ib - 1
    *cov\v[base + i] = *cov\v[base + i] + 0.25
  Next
  If ib < cw
    *cov\v[base + ib] = *cov\v[base + ib] + (xb - ib) * 0.25
  EndIf
EndProcedure

Procedure.i __KEnsureCov(*ctx.__KContext, bytes.q)
  If *ctx = 0
    ProcedureReturn 0
  EndIf
  If bytes <= *ctx\covCap And *ctx\covBuf <> 0
    ProcedureReturn 1
  EndIf
  If *ctx\covBuf
    FreeMemory(*ctx\covBuf)
    *ctx\covBuf = 0
    *ctx\covCap = 0
  EndIf
  Protected newCap.q = bytes
  If newCap < 65536 : newCap = 65536 : EndIf
  *ctx\covBuf = AllocateMemory(newCap)
  If *ctx\covBuf = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *ctx\covCap = newCap
  ProcedureReturn 1
EndProcedure

Procedure.i __KRasterizeToCov(*flat.__KFlat, fillRule.i, *cov.__KFloatBuf, cw.i, ch.i, ox.i, oy.i)
  If *flat = 0 Or *cov = 0 Or cw <= 0 Or ch <= 0
    ProcedureReturn 0
  EndIf
  Protected maxEdges.i = *flat\n + 8
  Protected edgeBytes.q = IntQ(maxEdges) * SizeOf(__KEdge)
  Protected *edges = AllocateMemory(edgeBytes)
  If *edges = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *crossX = AllocateMemory(IntQ(maxEdges) * 8)
  Protected *crossD = AllocateMemory(IntQ(maxEdges) * 4)
  If *crossX = 0 Or *crossD = 0
    If *edges : FreeMemory(*edges) : EndIf
    If *crossX : FreeMemory(*crossX) : EndIf
    If *crossD : FreeMemory(*crossD) : EndIf
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf

  Protected edgeCount.i = 0
  Protected *e.__KEdge
  Protected s.i, i.i, first.i, last.i, nextI.i
  Protected ax.d, ay.d, bx.d, by.d

  For s = 0 To *flat\ns - 1
    first = *flat\start(s)
    If s < *flat\ns - 1
      last = *flat\start(s + 1) - 1
    Else
      last = *flat\n - 1
    EndIf
    If last - first < 2
      Continue
    EndIf
    For i = first To last
      nextI = i + 1
      If i = last : nextI = first : EndIf
      ax = *flat\x(i)
      ay = *flat\y(i)
      bx = *flat\x(nextI)
      by = *flat\y(nextI)
      If ay = by
        Continue
      EndIf
      If edgeCount >= maxEdges
        Break
      EndIf
      *e = *edges + edgeCount * SizeOf(__KEdge)
      *e\x0 = ax : *e\y0 = ay
      *e\x1 = bx : *e\y1 = by
      If ay < by
        *e\ymin = ay : *e\ymax = by : *e\dir = 1
      Else
        *e\ymin = by : *e\ymax = ay : *e\dir = -1
      EndIf
      edgeCount = edgeCount + 1
    Next
  Next

  If edgeCount = 0
    FreeMemory(*crossD)
    FreeMemory(*crossX)
    FreeMemory(*edges)
    ProcedureReturn 0
  EndIf

  Protected *xs.__KDoubleBuf = *crossX
  Protected *ds.__KLongBuf = *crossD
  Protected row.i, sub.i, k.i, nCross.i
  Protected sy.d, xc.d
  Protected wind.i, prevWind.i, inside.i, spanStart.d
  Protected tmpX.d, tmpD.i

  For row = 0 To ch - 1
    For sub = 0 To 3
      sy = oy + row + (sub + 0.5) * 0.25
      nCross = 0
      For k = 0 To edgeCount - 1
        *e = *edges + k * SizeOf(__KEdge)
        If sy >= *e\ymin And sy < *e\ymax
          xc = *e\x0 + (sy - *e\y0) * (*e\x1 - *e\x0) / (*e\y1 - *e\y0)
          *xs\v[nCross] = xc
          *ds\v[nCross] = *e\dir
          nCross = nCross + 1
        EndIf
      Next
      If nCross = 0
        Continue
      EndIf
      ; Insertion sort crossings by x.
      For k = 1 To nCross - 1
        tmpX = *xs\v[k]
        tmpD = *ds\v[k]
        Protected m.i = k - 1
        While m >= 0 And *xs\v[m] > tmpX
          *xs\v[m + 1] = *xs\v[m]
          *ds\v[m + 1] = *ds\v[m]
          m = m - 1
        Wend
        *xs\v[m + 1] = tmpX
        *ds\v[m + 1] = tmpD
      Next

      wind = 0
      inside = 0
      spanStart = 0.0
      For k = 0 To nCross - 1
        If fillRule = #KROMA_FILL_EVENODD
          If inside
            __KAddCovSpan(*cov, cw, row, spanStart - ox, *xs\v[k] - ox)
            inside = 0
          Else
            spanStart = *xs\v[k]
            inside = 1
          EndIf
        Else
          prevWind = wind
          wind = wind + *ds\v[k]
          If prevWind = 0 And wind <> 0
            spanStart = *xs\v[k]
          ElseIf prevWind <> 0 And wind = 0
            __KAddCovSpan(*cov, cw, row, spanStart - ox, *xs\v[k] - ox)
          EndIf
        EndIf
      Next
    Next
  Next

  FreeMemory(*crossD)
  FreeMemory(*crossX)
  FreeMemory(*edges)
  ProcedureReturn edgeCount
EndProcedure

Procedure.i __KContextFillCoverage(*ctx.__KContext, *cov, x0.i, y0.i, w.i, h.i, *paint.__KPaint, *inv.KMatrix)
  If *ctx = 0 Or *cov = 0 Or *paint = 0
    ProcedureReturn 0
  EndIf
  If w <= 0 Or h <= 0
    ProcedureReturn 1
  EndIf
  Protected *img.__KImage = *ctx\img
  If Not __KImageValid(*img)
    ProcedureReturn 0
  EndIf

  Protected clipX0.i = x0
  Protected clipY0.i = y0
  Protected clipX1.i = x0 + w
  Protected clipY1.i = y0 + h
  If Not RectIsEmpty(@*ctx\clipRect)
    Protected cx0.i = Int(*ctx\clipRect\x)
    Protected cy0.i = Int(*ctx\clipRect\y)
    Protected cx1.i = Int(*ctx\clipRect\x + *ctx\clipRect\width + 0.9999)
    Protected cy1.i = Int(*ctx\clipRect\y + *ctx\clipRect\height + 0.9999)
    If cx0 > clipX0 : clipX0 = cx0 : EndIf
    If cy0 > clipY0 : clipY0 = cy0 : EndIf
    If cx1 < clipX1 : clipX1 = cx1 : EndIf
    If cy1 < clipY1 : clipY1 = cy1 : EndIf
  EndIf
  If clipX1 > *img\width : clipX1 = *img\width : EndIf
  If clipY1 > *img\height : clipY1 = *img\height : EndIf
  If clipX0 < 0 : clipX0 = 0 : EndIf
  If clipY0 < 0 : clipY0 = 0 : EndIf
  If clipX1 <= clipX0 Or clipY1 <= clipY0
    ProcedureReturn 1
  EndIf

  Protected *fbuf.__KFloatBuf = *cov
  Protected *dbuf.__KLongBuf = *img\pixels
  Protected covW.i = w
  Protected globalA.d = *ctx\globalAlpha
  If globalA <= 0.0001
    ProcedureReturn 1
  EndIf

  Protected solid.i = Bool(*paint\kind = #__K_PAINT_SOLID)
  Protected solidColor.l = *paint\color
  Protected col.__KColorRef
  Protected sample.l, sampleA.i
  Protected px.i, py.i
  Protected cov.d, a.d
  Protected idx.i
  Protected useMask.i = Bool(*ctx\hasClipMask And *ctx\clipMask <> 0)
  Protected *mbuf.__KByteBuf

  If useMask
    *mbuf = *ctx\clipMask\pixels
  EndIf

  For py = clipY0 To clipY1 - 1
    Protected rowCov = py - y0
    Protected rowBase.i = rowCov * covW
    idx = py * *img\stride
    For px = clipX0 To clipX1 - 1
      cov = *fbuf\v[rowBase + (px - x0)]
      If cov <= 0.0005
        Continue
      EndIf
      If cov > 1.0 : cov = 1.0 : EndIf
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
        __KPaintSample(*paint, *inv, px + 0.5, py + 0.5, @col)
        sample = col\value
      EndIf
      sampleA = (sample >> 24) & $FF
      If sampleA = 0
        Continue
      EndIf
      a = sampleA * cov * globalA
      If a < 0.5
        Continue
      EndIf
      __KBlendPixelPtr(@*dbuf\v[idx + px], sample, Int(a + 0.5), *ctx\blend)
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i __KDrawFlatFill(*ctx.__KContext, *flat.__KFlat, *paint.__KPaint, fillRule.i)
  If *ctx = 0 Or *flat = 0 Or *paint = 0
    ProcedureReturn 0
  EndIf
  If *flat\n = 0
    ProcedureReturn 1
  EndIf

  Protected bounds.KRect
  If Not __KFlatBounds(*flat, @bounds)
    ProcedureReturn 1
  EndIf
  bounds\x = bounds\x - 2.0
  bounds\y = bounds\y - 2.0
  bounds\width = bounds\width + 4.0
  bounds\height = bounds\height + 4.0

  Protected x0.i = Int(bounds\x)
  Protected y0.i = Int(bounds\y)
  Protected x1.i = Int(bounds\x + bounds\width) + 1
  Protected y1.i = Int(bounds\y + bounds\height) + 1
  Protected *img.__KImage = *ctx\img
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

  Protected w.i = x1 - x0
  Protected h.i = y1 - y0
  Protected bytes.q = IntQ(w) * IntQ(h) * 4
  If Not __KEnsureCov(*ctx, bytes)
    ProcedureReturn 0
  EndIf
  FillMemory(*ctx\covBuf, bytes, 0)
  Protected *cov.__KFloatBuf = *ctx\covBuf
  If __KRasterizeToCov(*flat, fillRule, *cov, w, h, x0, y0) <= 0
    ProcedureReturn 1
  EndIf
  ProcedureReturn __KContextFillCoverage(*ctx, *cov, x0, y0, w, h, *paint, @*ctx\inv)
EndProcedure

Procedure.i __KRasterizeFill(*flat.__KFlat, *ctx.__KContext, fillRule.i, *bounds.KRect)
  ; Compatibility helper: fills with the context's current fill paint.
  If *ctx = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KDrawFlatFill(*ctx, *flat, @*ctx\fill, fillRule)
EndProcedure

Procedure.i __KRasterizeStroke(*flat.__KFlat, *ctx.__KContext)
  If *ctx = 0
    ProcedureReturn 0
  EndIf
  Protected strokeFlat.__KFlat
  Protected dummy.d
  Dim nodash.d(0)
  If Not __KBuildStrokeFlat(*flat, *ctx\strokeWidth, *ctx\lineCap, *ctx\lineJoin, *ctx\miterLimit, nodash(), 0, 0.0, @strokeFlat)
    ProcedureReturn 0
  EndIf
  __KTransformFlat(@strokeFlat, @*ctx\matrix)
  Protected r.i = __KDrawFlatFill(*ctx, @strokeFlat, @*ctx\stroke, #KROMA_FILL_NONZERO)
  __KFreeFlat(@strokeFlat)
  ProcedureReturn r
EndProcedure

Procedure.i __KDrawFlatStroke(*ctx.__KContext, *flat.__KFlat, *paint.__KPaint, width.d, cap.i, join.i, miter.d, Array dash.d(1), nDash.i, dashOffset.d)
  If *ctx = 0 Or *flat = 0 Or *paint = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If width <= 0.0
    ProcedureReturn 1
  EndIf
  Protected out.__KFlat
  If Not __KBuildStrokeFlat(*flat, width, cap, join, miter, dash(), nDash, dashOffset, @out)
    ProcedureReturn 0
  EndIf
  __KTransformFlat(@out, @*ctx\matrix)
  Protected r.i = __KDrawFlatFill(*ctx, @out, *paint, #KROMA_FILL_NONZERO)
  __KFreeFlat(@out)
  ProcedureReturn r
EndProcedure