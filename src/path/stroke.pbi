; ============================================================================
;  Kroma - stroke outline generation
;
;  Strokes are converted into a union of simple closed polygons (segment
;  quads, join wedges, caps and round disks) that are all given the same
;  winding direction, then filled with the non-zero rule.  This keeps the
;  rasterizer small and gives stable results for all join and cap styles.
; ============================================================================

Procedure __KFlatReverseSub(*f.__KFlat, sub.i)
  If sub < 0 Or sub >= *f\ns
    ProcedureReturn
  EndIf
  Protected first.i = *f\start(sub)
  Protected last.i
  If sub < *f\ns - 1
    last = *f\start(sub + 1) - 1
  Else
    last = *f\n - 1
  EndIf
  Protected i.i
  Protected t.d
  While first < last
    t = *f\x(first) : *f\x(first) = *f\x(last) : *f\x(last) = t
    t = *f\y(first) : *f\y(first) = *f\y(last) : *f\y(last) = t
    first = first + 1
    last = last - 1
  Wend
EndProcedure

Procedure __KFlatOrientSub(*f.__KFlat, sub.i, wantNegative.i)
  If sub < 0 Or sub >= *f\ns
    ProcedureReturn
  EndIf
  Protected first.i = *f\start(sub)
  Protected last.i
  If sub < *f\ns - 1
    last = *f\start(sub + 1) - 1
  Else
    last = *f\n - 1
  EndIf
  If last <= first + 1
    ProcedureReturn
  EndIf
  Protected area.d = 0.0
  Protected i.i
  For i = first To last
    Protected j.i = i + 1
    If j > last : j = first : EndIf
    area = area + (*f\x(i) * *f\y(j) - *f\x(j) * *f\y(i))
  Next
  Protected isNegative.i = Bool(area < 0.0)
  If wantNegative
    If Not isNegative
      __KFlatReverseSub(*f, sub)
    EndIf
  Else
    If isNegative
      __KFlatReverseSub(*f, sub)
    EndIf
  EndIf
EndProcedure

Procedure __KStrokeAppendPoly4(*out.__KFlat, x0.d, y0.d, x1.d, y1.d, x2.d, y2.d, x3.d, y3.d)
  __KFlatBeginSub(*out, x0, y0)
  __KFlatAppend(*out, x1, y1)
  __KFlatAppend(*out, x2, y2)
  __KFlatAppend(*out, x3, y3)
  __KFlatMarkClosed(*out)
  __KFlatOrientSub(*out, *out\ns - 1, 1)
EndProcedure

Procedure __KStrokeAppendPoly3(*out.__KFlat, x0.d, y0.d, x1.d, y1.d, x2.d, y2.d)
  __KFlatBeginSub(*out, x0, y0)
  __KFlatAppend(*out, x1, y1)
  __KFlatAppend(*out, x2, y2)
  __KFlatMarkClosed(*out)
  __KFlatOrientSub(*out, *out\ns - 1, 1)
EndProcedure

Procedure __KStrokeAppendDisk(*out.__KFlat, cx.d, cy.d, r.d)
  If r <= 0.0001
    ProcedureReturn
  EndIf
  Protected segs.i = Int(r * 2.0 + 8.0)
  If segs < 12 : segs = 12 : EndIf
  If segs > 96 : segs = 96 : EndIf
  Protected i.i
  Protected a.d
  __KFlatBeginSub(*out, cx + r, cy)
  For i = 1 To segs - 1
    a = -#KROMA_TAU * (i / segs)
    __KFlatAppend(*out, cx + Cos(a) * r, cy + Sin(a) * r)
  Next
  __KFlatMarkClosed(*out)
  __KFlatOrientSub(*out, *out\ns - 1, 1)
EndProcedure

Procedure __KStrokeAddSegment(*out.__KFlat, ax.d, ay.d, bx.d, by.d, hw.d)
  Protected dx.d = bx - ax
  Protected dy.d = by - ay
  Protected len.d = Sqr(dx * dx + dy * dy)
  If len < 0.000001
    ProcedureReturn
  EndIf
  Protected nx.d = -dy / len * hw
  Protected ny.d = dx / len * hw
  __KStrokeAppendPoly4(*out, ax + nx, ay + ny, bx + nx, by + ny, bx - nx, by - ny, ax - nx, ay - ny)
EndProcedure

Procedure __KStrokeAddJoin(*out.__KFlat, px.d, py.d, d0x.d, d0y.d, d1x.d, d1y.d, hw.d, join.i, miter.d)
  Protected l0.d = Sqr(d0x * d0x + d0y * d0y)
  Protected l1.d = Sqr(d1x * d1x + d1y * d1y)
  If l0 < 0.000001 Or l1 < 0.000001
    ProcedureReturn
  EndIf
  d0x = d0x / l0 : d0y = d0y / l0
  d1x = d1x / l1 : d1y = d1y / l1
  Protected cross.d = d0x * d1y - d0y * d1x
  If Abs(cross) < 0.000001
    ProcedureReturn
  EndIf

  If join = #KROMA_JOIN_ROUND
    __KStrokeAppendDisk(*out, px, py, hw)
    ProcedureReturn
  EndIf

  Protected sign.d
  If cross > 0.0
    sign = -1.0
  Else
    sign = 1.0
  EndIf
  Protected n0x.d = -d0y * sign * hw
  Protected n0y.d = d0x * sign * hw
  Protected n1x.d = -d1y * sign * hw
  Protected n1y.d = d1x * sign * hw
  Protected op0x.d = px + n0x
  Protected op0y.d = py + n0y
  Protected op1x.d = px + n1x
  Protected op1y.d = py + n1y

  If join = #KROMA_JOIN_MITER
    Protected den.d = cross
    If Abs(den) > 0.000001
      Protected ex.d = op1x - op0x
      Protected ey.d = op1y - op0y
      Protected s.d = (ex * d1y - ey * d1x) / den
      Protected tipx.d = op0x + d0x * s
      Protected tipy.d = op0y + d0y * s
      Protected mlen.d = Sqr((tipx - px) * (tipx - px) + (tipy - py) * (tipy - py))
      Protected limit.d = miter
      If limit < 1.0 : limit = 1.0 : EndIf
      If mlen <= hw * limit
        __KStrokeAppendPoly4(*out, op0x, op0y, tipx, tipy, op1x, op1y, px, py)
        ProcedureReturn
      EndIf
    EndIf
  EndIf
  __KStrokeAppendPoly3(*out, op0x, op0y, px, py, op1x, op1y)
EndProcedure

Procedure __KStrokeAddCap(*out.__KFlat, px.d, py.d, dx.d, dy.d, hw.d, cap.i)
  Protected len.d = Sqr(dx * dx + dy * dy)
  If len < 0.000001
    ProcedureReturn
  EndIf
  dx = dx / len : dy = dy / len
  If cap = #KROMA_CAP_ROUND
    __KStrokeAppendDisk(*out, px, py, hw)
    ProcedureReturn
  EndIf
  If cap = #KROMA_CAP_SQUARE
    Protected nx.d = -dy * hw
    Protected ny.d = dx * hw
    Protected ex.d = dx * hw
    Protected ey.d = dy * hw
    __KStrokeAppendPoly4(*out, px + nx, py + ny, px + ex + nx, py + ey + ny, px + ex - nx, py + ey - ny, px - nx, py - ny)
  EndIf
EndProcedure

Procedure __KStrokeSolidSub(*src.__KFlat, sub.i, *out.__KFlat, hw.d, cap.i, join.i, miter.d)
  If sub < 0 Or sub >= *src\ns
    ProcedureReturn
  EndIf
  Protected first.i = *src\start(sub)
  Protected last.i
  If sub < *src\ns - 1
    last = *src\start(sub + 1) - 1
  Else
    last = *src\n - 1
  EndIf
  If last <= first
    __KStrokeAppendDisk(*out, *src\x(first), *src\y(first), hw)
    ProcedureReturn
  EndIf

  ; Remove duplicate consecutive points.
  Protected clean.__KFlat
  __KFlatBeginSub(@clean, *src\x(first), *src\y(first))
  Protected i.i
  For i = first + 1 To last
    Protected lx.d = clean\x(clean\n - 1)
    Protected ly.d = clean\y(clean\n - 1)
    If PointDistanceSquared(lx, ly, *src\x(i), *src\y(i)) > 0.000001
      __KFlatAppend(@clean, *src\x(i), *src\y(i))
    EndIf
  Next
  Protected closed.i = *src\closed(sub)
  If closed And clean\n > 2
    If PointDistanceSquared(clean\x(0), clean\y(0), clean\x(clean\n - 1), clean\y(clean\n - 1)) < 0.000001
      clean\n = clean\n - 1
    EndIf
  EndIf
  If clean\n < 1
    __KFreeFlat(@clean)
    ProcedureReturn
  EndIf
  If clean\n = 1
    If cap = #KROMA_CAP_ROUND
      __KStrokeAppendDisk(*out, clean\x(0), clean\y(0), hw)
    EndIf
    __KFreeFlat(@clean)
    ProcedureReturn
  EndIf

  Protected segs.i = clean\n - 1
  If closed : segs = clean\n : EndIf

  For i = 0 To segs - 1
    Protected j.i = i + 1
    If j >= clean\n : j = 0 : EndIf
    __KStrokeAddSegment(*out, clean\x(i), clean\y(i), clean\x(j), clean\y(j), hw)
  Next

  If closed
    For i = 0 To clean\n - 1
      Protected pj.i = i + 1
      If pj >= clean\n : pj = 0 : EndIf
      Protected pi.i = i - 1
      If pi < 0 : pi = clean\n - 1 : EndIf
      __KStrokeAddJoin(*out, clean\x(i), clean\y(i), clean\x(i) - clean\x(pi), clean\y(i) - clean\y(pi), clean\x(pj) - clean\x(i), clean\y(pj) - clean\y(i), hw, join, miter)
    Next
  Else
    For i = 1 To clean\n - 2
      __KStrokeAddJoin(*out, clean\x(i), clean\y(i), clean\x(i) - clean\x(i - 1), clean\y(i) - clean\y(i - 1), clean\x(i + 1) - clean\x(i), clean\y(i + 1) - clean\y(i), hw, join, miter)
    Next
    __KStrokeAddCap(*out, clean\x(0), clean\y(0), clean\x(0) - clean\x(1), clean\y(0) - clean\y(1), hw, cap)
    __KStrokeAddCap(*out, clean\x(clean\n - 1), clean\y(clean\n - 1), clean\x(clean\n - 1) - clean\x(clean\n - 2), clean\y(clean\n - 1) - clean\y(clean\n - 2), hw, cap)
  EndIf

  __KFreeFlat(@clean)
EndProcedure

Procedure __KStrokeDashedSub(*src.__KFlat, sub.i, *out.__KFlat, hw.d, cap.i, join.i, miter.d, Array dash.d(1), nDash.i, dashOffset.d)
  If nDash <= 0
    __KStrokeSolidSub(*src, sub, *out, hw, cap, join, miter)
    ProcedureReturn
  EndIf
  Protected total.d = 0.0
  Protected i.i
  For i = 0 To nDash - 1
    If dash(i) > 0.0
      total = total + dash(i)
    EndIf
  Next
  If total <= 0.000001
    ProcedureReturn
  EndIf

  Protected idx.i = 0
  Protected remain.d = dash(0)
  Protected off.d = dashOffset - Int(dashOffset / total) * total
  If off < 0.0 : off = off + total : EndIf
  While off >= remain - 0.0000001
    off = off - remain
    idx = (idx + 1) % nDash
    remain = dash(idx)
    If remain <= 0.0
      remain = 0.000001
    EndIf
  Wend
  remain = remain - off

  Protected first.i = *src\start(sub)
  Protected last.i
  If sub < *src\ns - 1
    last = *src\start(sub + 1) - 1
  Else
    last = *src\n - 1
  EndIf
  If last <= first
    ProcedureReturn
  EndIf

  Protected piece.__KFlat
  Protected active.i = 0
  Protected curX.d = *src\x(first)
  Protected curY.d = *src\y(first)
  Protected seg.i
  Protected ax.d, ay.d, bx.d, by.d, dx.d, dy.d, segLen.d, t.d, stp.d, px.d, py.d

  For seg = first To last - 1
    ax = *src\x(seg) : ay = *src\y(seg)
    bx = *src\x(seg + 1) : by = *src\y(seg + 1)
    dx = bx - ax : dy = by - ay
    segLen = Sqr(dx * dx + dy * dy)
    If segLen < 0.0000001
      Continue
    EndIf
    t = 0.0
    While t < segLen - 0.0000001
      stp = remain
      If stp > segLen - t
        stp = segLen - t
      EndIf
      t = t + stp
      remain = remain - stp
      px = ax + dx * (t / segLen)
      py = ay + dy * (t / segLen)
      If (idx & 1) = 0
        If Not active
          __KFlatBeginSub(@piece, curX, curY)
          active = 1
        EndIf
        __KFlatAppend(@piece, px, py)
      EndIf
      curX = px : curY = py
      If remain <= 0.0000001
        If (idx & 1) = 0 And active
          __KStrokeSolidSub(@piece, 0, *out, hw, cap, join, miter)
          piece\n = 0
          piece\ns = 0
          active = 0
        EndIf
        idx = (idx + 1) % nDash
        remain = dash(idx)
        If remain <= 0.0
          remain = 0.000001
        EndIf
      EndIf
    Wend
  Next

  If active
    __KStrokeSolidSub(@piece, 0, *out, hw, cap, join, miter)
  EndIf
  __KFreeFlat(@piece)
EndProcedure

Procedure.i __KBuildStrokeFlat(*src.__KFlat, width.d, cap.i, join.i, miter.d, Array dash.d(1), nDash.i, dashOffset.d, *out.__KFlat)
  If *src = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\n = 0
  *out\ns = 0
  Protected hw.d = width * 0.5
  If hw <= 0.0
    ProcedureReturn 0
  EndIf
  Protected s.i
  For s = 0 To *src\ns - 1
    If nDash > 0
      __KStrokeDashedSub(*src, s, *out, hw, cap, join, miter, dash(), nDash, dashOffset)
    Else
      __KStrokeSolidSub(*src, s, *out, hw, cap, join, miter)
    EndIf
  Next
  ProcedureReturn 1
EndProcedure
