; ============================================================================
;  Kroma - path flattening (curves to polylines)
; ============================================================================

Procedure.i __KFlatEnsurePoints(*flat.__KFlat, need.i)
  If *flat\n + need <= *flat\cap
    ProcedureReturn 1
  EndIf
  Protected newCap.i = *flat\cap
  If newCap < 64 : newCap = 64 : EndIf
  While newCap < *flat\n + need
    newCap = newCap * 2
  Wend
  ReDim *flat\x(newCap - 1)
  ReDim *flat\y(newCap - 1)
  *flat\cap = newCap
  ProcedureReturn 1
EndProcedure

Procedure.i __KFlatEnsureSub(*flat.__KFlat, need.i)
  If *flat\ns + need <= *flat\capStart
    ProcedureReturn 1
  EndIf
  Protected newCap.i = *flat\capStart
  If newCap < 16 : newCap = 16 : EndIf
  While newCap < *flat\ns + need
    newCap = newCap * 2
  Wend
  ReDim *flat\start(newCap - 1)
  ReDim *flat\closed(newCap - 1)
  *flat\capStart = newCap
  ProcedureReturn 1
EndProcedure

Procedure.i __KFlatAppend(*flat.__KFlat, x.d, y.d)
  If Not __KFlatEnsurePoints(*flat, 1)
    ProcedureReturn 0
  EndIf
  *flat\x(*flat\n) = x
  *flat\y(*flat\n) = y
  *flat\n = *flat\n + 1
  ProcedureReturn 1
EndProcedure

Procedure.i __KFlatBeginSub(*flat.__KFlat, x.d, y.d)
  If Not __KFlatEnsureSub(*flat, 1)
    ProcedureReturn 0
  EndIf
  *flat\start(*flat\ns) = *flat\n
  *flat\closed(*flat\ns) = 0
  *flat\ns = *flat\ns + 1
  ProcedureReturn __KFlatAppend(*flat, x, y)
EndProcedure

Procedure __KFlatMarkClosed(*flat.__KFlat)
  If *flat\ns > 0
    *flat\closed(*flat\ns - 1) = 1
  EndIf
EndProcedure

Procedure.i __KFlattenPath(*path.__KPath, tolerance.d, *out.__KFlat)
  If *path = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\n = 0
  *out\ns = 0

  Protected havePoint.i = 0
  Protected cx.d = 0.0, cy.d = 0.0
  Protected sx.d = 0.0, sy.d = 0.0
  Protected ni.i = 0
  Protected i.i, j.i
  Protected stepLen.d = 1.5
  If tolerance > 0.01
    stepLen = tolerance * 4.0
  EndIf
  If stepLen < 0.5 : stepLen = 0.5 : EndIf

  For i = 0 To *path\ncmd - 1
    Select *path\cmd(i)
      Case #__K_PATH_MOVE
        cx = *path\num(ni) : cy = *path\num(ni + 1) : ni = ni + 2
        sx = cx : sy = cy
        __KFlatBeginSub(*out, cx, cy)
        havePoint = 1

      Case #__K_PATH_LINE
        Protected lx.d = *path\num(ni)
        Protected ly.d = *path\num(ni + 1)
        ni = ni + 2
        If Not havePoint
          sx = lx : sy = ly
          __KFlatBeginSub(*out, lx, ly)
          havePoint = 1
        Else
          __KFlatAppend(*out, lx, ly)
          cx = lx : cy = ly
        EndIf

      Case #__K_PATH_QUAD
        Protected qcx.d = *path\num(ni)
        Protected qcy.d = *path\num(ni + 1)
        Protected qx.d = *path\num(ni + 2)
        Protected qy.d = *path\num(ni + 3)
        ni = ni + 4
        If Not havePoint
          sx = qcx : sy = qcy
          __KFlatBeginSub(*out, qcx, qcy)
          cx = qcx : cy = qcy
          havePoint = 1
        EndIf
        Protected qlen.d = Sqr(PointDistanceSquared(cx, cy, qcx, qcy)) + Sqr(PointDistanceSquared(qcx, qcy, qx, qy))
        Protected qsteps.i = Int(qlen / stepLen + 0.9999)
        If qsteps < 2 : qsteps = 2 : EndIf
        If qsteps > 128 : qsteps = 128 : EndIf
        Protected t.d, mt.d
        For j = 1 To qsteps
          t = j / qsteps
          mt = 1.0 - t
          __KFlatAppend(*out, mt * mt * cx + 2.0 * mt * t * qcx + t * t * qx, mt * mt * cy + 2.0 * mt * t * qcy + t * t * qy)
        Next
        cx = qx : cy = qy

      Case #__K_PATH_CUBIC
        Protected c1x.d = *path\num(ni)
        Protected c1y.d = *path\num(ni + 1)
        Protected c2x.d = *path\num(ni + 2)
        Protected c2y.d = *path\num(ni + 3)
        Protected ex.d = *path\num(ni + 4)
        Protected ey.d = *path\num(ni + 5)
        ni = ni + 6
        If Not havePoint
          sx = c1x : sy = c1y
          __KFlatBeginSub(*out, c1x, c1y)
          cx = c1x : cy = c1y
          havePoint = 1
        EndIf
        Protected clen.d = Sqr(PointDistanceSquared(cx, cy, c1x, c1y)) + Sqr(PointDistanceSquared(c1x, c1y, c2x, c2y)) + Sqr(PointDistanceSquared(c2x, c2y, ex, ey))
        Protected csteps.i = Int(clen / stepLen + 0.9999)
        If csteps < 3 : csteps = 3 : EndIf
        If csteps > 192 : csteps = 192 : EndIf
        Protected mt2.d, mt3.d, t2.d, t3.d
        For j = 1 To csteps
          t = j / csteps
          mt = 1.0 - t
          mt2 = mt * mt
          mt3 = mt2 * mt
          t2 = t * t
          t3 = t2 * t
          __KFlatAppend(*out, mt3 * cx + 3.0 * mt2 * t * c1x + 3.0 * mt * t2 * c2x + t3 * ex, mt3 * cy + 3.0 * mt2 * t * c1y + 3.0 * mt * t2 * c2y + t3 * ey)
        Next
        cx = ex : cy = ey

      Case #__K_PATH_CLOSE
        __KFlatMarkClosed(*out)
        cx = sx : cy = sy
        havePoint = 0
    EndSelect
  Next
  ProcedureReturn *out\n
EndProcedure

Procedure __KFreeFlat(*flat.__KFlat)
  If *flat = 0
    ProcedureReturn
  EndIf
  *flat\n = 0
  *flat\ns = 0
EndProcedure

Procedure.i __KTransformFlat(*flat.__KFlat, *m.KMatrix)
  If *flat = 0 Or *m = 0
    ProcedureReturn 0
  EndIf
  Protected i.i
  Protected x.d, y.d
  For i = 0 To *flat\n - 1
    x = *flat\x(i)
    y = *flat\y(i)
    *flat\x(i) = *m\a * x + *m\c * y + *m\e
    *flat\y(i) = *m\b * x + *m\d * y + *m\f
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i __KFlatBounds(*flat.__KFlat, *out.KRect)
  If *flat = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If *flat\n = 0
    *out\x = 0.0 : *out\y = 0.0 : *out\width = 0.0 : *out\height = 0.0
    ProcedureReturn 0
  EndIf
  Protected minX.d = *flat\x(0), maxX.d = *flat\x(0)
  Protected minY.d = *flat\y(0), maxY.d = *flat\y(0)
  Protected i.i
  For i = 1 To *flat\n - 1
    If *flat\x(i) < minX : minX = *flat\x(i) : EndIf
    If *flat\x(i) > maxX : maxX = *flat\x(i) : EndIf
    If *flat\y(i) < minY : minY = *flat\y(i) : EndIf
    If *flat\y(i) > maxY : maxY = *flat\y(i) : EndIf
  Next
  *out\x = minX
  *out\y = minY
  *out\width = maxX - minX
  *out\height = maxY - minY
  ProcedureReturn 1
EndProcedure
