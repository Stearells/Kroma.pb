; ============================================================================
;  Kroma - path construction
; ============================================================================

Procedure.i __KPathCreate()
  Protected *p.__KPath = AllocateStructure(__KPath)
  If *p = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *p\refCount = 1
  *p\lock = CreateMutex()
  ProcedureReturn *p
EndProcedure

Procedure.i __KPathRetain(*p.__KPath)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If *p\lock : LockMutex(*p\lock) : EndIf
  *p\refCount = *p\refCount + 1
  If *p\lock : UnlockMutex(*p\lock) : EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathRelease(*p.__KPath)
  If *p = 0
    ProcedureReturn 0
  EndIf
  Protected freeIt.i = 0
  If *p\lock : LockMutex(*p\lock) : EndIf
  *p\refCount = *p\refCount - 1
  If *p\refCount <= 0 : freeIt = 1 : EndIf
  If *p\lock : UnlockMutex(*p\lock) : EndIf
  If freeIt
    If *p\lock : FreeMutex(*p\lock) : EndIf
    FreeStructure(*p)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathEnsureCmd(*p.__KPath, need.i)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If *p\ncmd + need <= *p\capCmd
    ProcedureReturn 1
  EndIf
  Protected newCap.i = *p\capCmd
  If newCap < 32 : newCap = 32 : EndIf
  While newCap < *p\ncmd + need
    newCap = newCap * 2
  Wend
  ReDim *p\cmd(newCap - 1)
  *p\capCmd = newCap
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathEnsureNum(*p.__KPath, need.i)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If *p\nnum + need <= *p\capNum
    ProcedureReturn 1
  EndIf
  Protected newCap.i = *p\capNum
  If newCap < 64 : newCap = 64 : EndIf
  While newCap < *p\nnum + need
    newCap = newCap * 2
  Wend
  ReDim *p\num(newCap - 1)
  *p\capNum = newCap
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathCmd(*p.__KPath, cmd.i)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If Not __KPathEnsureCmd(*p, 1)
    ProcedureReturn 0
  EndIf
  *p\cmd(*p\ncmd) = cmd
  *p\ncmd = *p\ncmd + 1
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathNum(*p.__KPath, value.d)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If Not __KPathEnsureNum(*p, 1)
    ProcedureReturn 0
  EndIf
  *p\num(*p\nnum) = value
  *p\nnum = *p\nnum + 1
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathPush(*p.__KPath, cmd.i, count.i)
  If Not __KPathCmd(*p, cmd)
    ProcedureReturn 0
  EndIf
  If Not __KPathEnsureNum(*p, count)
    ProcedureReturn 0
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i NewPath()
  __KEnsureInit()
  Protected *p.__KPath = __KPathCreate()
  If *p = 0
    ProcedureReturn 0
  EndIf
  Protected *w.KPath = AllocateStructure(KPath)
  If *w = 0
    __KPathRelease(*p)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *w\handle = *p
  ProcedureReturn *w
EndProcedure

Procedure.i __KPathInternal(*path.KPath)
  If *path = 0 Or *path\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  ProcedureReturn *path\handle
EndProcedure

Procedure.i ClonePath(*path.KPath)
  Protected *src.__KPath = __KPathInternal(*path)
  If *src = 0
    ProcedureReturn 0
  EndIf
  Protected *dst.__KPath = __KPathCreate()
  If *dst = 0
    ProcedureReturn 0
  EndIf
  If *src\ncmd > 0
    ReDim *dst\cmd(*src\ncmd - 1)
    CopyMemory(@*src\cmd(0), @*dst\cmd(0), *src\ncmd)
  EndIf
  If *src\nnum > 0
    ReDim *dst\num(*src\nnum - 1)
    CopyMemory(@*src\num(0), @*dst\num(0), *src\nnum * 8)
  EndIf
  *dst\capCmd = *src\ncmd
  *dst\capNum = *src\nnum
  *dst\ncmd = *src\ncmd
  *dst\nnum = *src\nnum
  Protected *w.KPath = AllocateStructure(KPath)
  If *w = 0
    __KPathRelease(*dst)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *w\handle = *dst
  ProcedureReturn *w
EndProcedure

Procedure.i FreePath(*path.KPath)
  If *path = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If *path\handle
    __KPathRelease(*path\handle)
  EndIf
  FreeStructure(*path)
  ProcedureReturn 1
EndProcedure

Procedure.i PathReset(*path.KPath)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  *p\ncmd = 0
  *p\nnum = 0
  ProcedureReturn 1
EndProcedure

Procedure.i PathIsEmpty(*path.KPath)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn Bool(*p\ncmd = 0)
EndProcedure

Procedure.i __KPathMoveTo(*p.__KPath, x.d, y.d)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If Not __KPathPush(*p, #__K_PATH_MOVE, 2)
    ProcedureReturn 0
  EndIf
  __KPathNum(*p, x)
  __KPathNum(*p, y)
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathLineTo(*p.__KPath, x.d, y.d)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If Not __KPathPush(*p, #__K_PATH_LINE, 2)
    ProcedureReturn 0
  EndIf
  __KPathNum(*p, x)
  __KPathNum(*p, y)
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathQuadTo(*p.__KPath, cx.d, cy.d, x.d, y.d)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If Not __KPathPush(*p, #__K_PATH_QUAD, 4)
    ProcedureReturn 0
  EndIf
  __KPathNum(*p, cx)
  __KPathNum(*p, cy)
  __KPathNum(*p, x)
  __KPathNum(*p, y)
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathCubicTo(*p.__KPath, c1x.d, c1y.d, c2x.d, c2y.d, x.d, y.d)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If Not __KPathPush(*p, #__K_PATH_CUBIC, 6)
    ProcedureReturn 0
  EndIf
  __KPathNum(*p, c1x)
  __KPathNum(*p, c1y)
  __KPathNum(*p, c2x)
  __KPathNum(*p, c2y)
  __KPathNum(*p, x)
  __KPathNum(*p, y)
  ProcedureReturn 1
EndProcedure

Procedure.i PathMoveTo(*path.KPath, x.d, y.d)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KPathMoveTo(*p, x, y)
EndProcedure

Procedure.i PathLineTo(*path.KPath, x.d, y.d)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KPathLineTo(*p, x, y)
EndProcedure

Procedure.i PathQuadTo(*path.KPath, cx.d, cy.d, x.d, y.d)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KPathQuadTo(*p, cx, cy, x, y)
EndProcedure

Procedure.i PathCubicTo(*path.KPath, c1x.d, c1y.d, c2x.d, c2y.d, x.d, y.d)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KPathCubicTo(*p, c1x, c1y, c2x, c2y, x, y)
EndProcedure

Procedure.i PathClose(*path.KPath)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn __KPathCmd(*p, #__K_PATH_CLOSE)
EndProcedure

Procedure.i __KPathAppendArcCubic(*p.__KPath, cx.d, cy.d, rx.d, ry.d, start.d, sweep.d, lineTo.i)
  If *p = 0
    ProcedureReturn 0
  EndIf
  If rx <= 0.0 Or ry <= 0.0 Or Abs(sweep) < 0.000001
    ProcedureReturn 1
  EndIf
  Protected segs.i = Int(Abs(sweep) / (#KROMA_PI * 0.5) + 0.9999)
  If segs < 1 : segs = 1 : EndIf
  Protected stp.d = sweep / segs
  Protected angle.d = start
  Protected i.i
  Protected k.d = 4.0 / 3.0 * Tan(stp / 4.0)
  Protected px.d = cx + Cos(angle) * rx
  Protected py.d = cy + Sin(angle) * ry
  If lineTo
    __KPathLineTo(*p, px, py)
  Else
    __KPathMoveTo(*p, px, py)
  EndIf
  For i = 1 To segs
    Protected a2.d = angle + stp
    Protected nx.d = cx + Cos(a2) * rx
    Protected ny.d = cy + Sin(a2) * ry
    Protected c1x.d = px - Sin(angle) * rx * k
    Protected c1y.d = py + Cos(angle) * ry * k
    Protected c2x.d = nx + Sin(a2) * rx * k
    Protected c2y.d = ny - Cos(a2) * ry * k
    __KPathCubicTo(*p, c1x, c1y, c2x, c2y, nx, ny)
    px = nx : py = ny : angle = a2
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i PathAddRect(*path.KPath, x.d, y.d, w.d, h.d)
  PathMoveTo(*path, x, y)
  PathLineTo(*path, x + w, y)
  PathLineTo(*path, x + w, y + h)
  PathLineTo(*path, x, y + h)
  PathClose(*path)
  ProcedureReturn 1
EndProcedure

Procedure.i PathAddRoundRect(*path.KPath, x.d, y.d, w.d, h.d, rx.d, ry.d)
  If w < 0.0
    x = x + w : w = -w
  EndIf
  If h < 0.0
    y = y + h : h = -h
  EndIf
  If rx < 0.0 : rx = 0.0 : EndIf
  If ry < 0.0 : ry = 0.0 : EndIf
  If rx > w * 0.5 : rx = w * 0.5 : EndIf
  If ry > h * 0.5 : ry = h * 0.5 : EndIf
  If rx <= 0.0 Or ry <= 0.0
    ProcedureReturn PathAddRect(*path, x, y, w, h)
  EndIf
  PathMoveTo(*path, x + rx, y)
  PathLineTo(*path, x + w - rx, y)
  __KPathAppendArcCubic(__KPathInternal(*path), x + w - rx, y + ry, rx, ry, -#KROMA_PI * 0.5, #KROMA_PI * 0.5, 1)
  PathLineTo(*path, x + w, y + h - ry)
  __KPathAppendArcCubic(__KPathInternal(*path), x + w - rx, y + h - ry, rx, ry, 0.0, #KROMA_PI * 0.5, 1)
  PathLineTo(*path, x + rx, y + h)
  __KPathAppendArcCubic(__KPathInternal(*path), x + rx, y + h - ry, rx, ry, #KROMA_PI * 0.5, #KROMA_PI * 0.5, 1)
  PathLineTo(*path, x, y + ry)
  __KPathAppendArcCubic(__KPathInternal(*path), x + rx, y + ry, rx, ry, #KROMA_PI, #KROMA_PI * 0.5, 1)
  PathClose(*path)
  ProcedureReturn 1
EndProcedure

Procedure.i PathAddCircle(*path.KPath, cx.d, cy.d, radius.d)
  ProcedureReturn PathAddEllipse(*path, cx, cy, radius, radius)
EndProcedure

Procedure.i PathAddEllipse(*path.KPath, cx.d, cy.d, rx.d, ry.d)
  If rx <= 0.0 Or ry <= 0.0
    ProcedureReturn 1
  EndIf
  PathMoveTo(*path, cx + rx, cy)
  __KPathAppendArcCubic(__KPathInternal(*path), cx, cy, rx, ry, 0.0, #KROMA_PI * 0.5, 1)
  __KPathAppendArcCubic(__KPathInternal(*path), cx, cy, rx, ry, #KROMA_PI * 0.5, #KROMA_PI * 0.5, 1)
  __KPathAppendArcCubic(__KPathInternal(*path), cx, cy, rx, ry, #KROMA_PI, #KROMA_PI * 0.5, 1)
  __KPathAppendArcCubic(__KPathInternal(*path), cx, cy, rx, ry, #KROMA_PI * 1.5, #KROMA_PI * 0.5, 1)
  PathClose(*path)
  ProcedureReturn 1
EndProcedure

Procedure.i PathAddPolygon(*path.KPath, *points.KPoint, count.i, close.i = #True)
  If *points = 0 Or count <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *p.KPoint = *points
  PathMoveTo(*path, *p\x, *p\y)
  Protected i.i
  For i = 1 To count - 1
    *p = *points + i * SizeOf(KPoint)
    PathLineTo(*path, *p\x, *p\y)
  Next
  If close
    PathClose(*path)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i PathAddPath(*path.KPath, *other.KPath)
  Protected *dst.__KPath = __KPathInternal(*path)
  Protected *src.__KPath = __KPathInternal(*other)
  If *dst = 0 Or *src = 0
    ProcedureReturn 0
  EndIf
  If *src\ncmd <= 0
    ProcedureReturn 1
  EndIf
  If Not __KPathEnsureCmd(*dst, *src\ncmd)
    ProcedureReturn 0
  EndIf
  If Not __KPathEnsureNum(*dst, *src\nnum)
    ProcedureReturn 0
  EndIf
  CopyMemory(@*src\cmd(0), @*dst\cmd(*dst\ncmd), *src\ncmd)
  If *src\nnum > 0
    CopyMemory(@*src\num(0), @*dst\num(*dst\nnum), *src\nnum * 8)
  EndIf
  *dst\ncmd = *dst\ncmd + *src\ncmd
  *dst\nnum = *dst\nnum + *src\nnum
  ProcedureReturn 1
EndProcedure

Procedure.i PathAddArc(*path.KPath, cx.d, cy.d, rx.d, ry.d, startRadians.d, sweepRadians.d)
  __KPathAppendArcCubic(__KPathInternal(*path), cx, cy, rx, ry, startRadians, sweepRadians, 0)
  ProcedureReturn 1
EndProcedure

Procedure.i PathTransform(*path.KPath, *matrix.KMatrix)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0 Or *matrix = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected i.i
  Protected x.d, y.d
  For i = 0 To *p\nnum - 1 Step 2
    x = *p\num(i)
    y = *p\num(i + 1)
    *p\num(i) = *matrix\a * x + *matrix\c * y + *matrix\e
    *p\num(i + 1) = *matrix\b * x + *matrix\d * y + *matrix\f
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i PathArcTo(*path.KPath, rx.d, ry.d, rotation.d, largeArc.i, sweep.i, x.d, y.d)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  ; Determine the current point.
  Protected cx.d = 0.0, cy.d = 0.0
  Protected k.i, ni.i = 0
  For k = 0 To *p\ncmd - 1
    Select *p\cmd(k)
      Case #__K_PATH_MOVE, #__K_PATH_LINE
        cx = *p\num(ni) : cy = *p\num(ni + 1)
        ni = ni + 2
      Case #__K_PATH_QUAD
        cx = *p\num(ni + 2) : cy = *p\num(ni + 3)
        ni = ni + 4
      Case #__K_PATH_CUBIC
        cx = *p\num(ni + 4) : cy = *p\num(ni + 5)
        ni = ni + 6
      Case #__K_PATH_CLOSE
        ; Current point is left as-is; the caller normally re-issues MoveTo.
    EndSelect
  Next

  rx = Abs(rx) : ry = Abs(ry)
  If rx < 0.000001 Or ry < 0.000001 Or (Abs(x - cx) < 0.000001 And Abs(y - cy) < 0.000001)
    ProcedureReturn __KPathLineTo(*p, x, y)
  EndIf

  Protected phi.d = rotation * #KROMA_DEG2RAD
  Protected cphi.d = Cos(phi)
  Protected sphi.d = Sin(phi)
  Protected dx2.d = (cx - x) * 0.5
  Protected dy2.d = (cy - y) * 0.5
  Protected x1p.d = cphi * dx2 + sphi * dy2
  Protected y1p.d = -sphi * dx2 + cphi * dy2

  Protected lambda.d = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
  If lambda > 1.0
    Protected sl.d = Sqr(lambda)
    rx = rx * sl
    ry = ry * sl
  EndIf

  Protected rx2.d = rx * rx
  Protected ry2.d = ry * ry
  Protected num.d = rx2 * ry2 - rx2 * y1p * y1p - ry2 * x1p * x1p
  If num < 0.0 : num = 0.0 : EndIf
  Protected den.d = rx2 * y1p * y1p + ry2 * x1p * x1p
  Protected coef.d = 0.0
  If den > 0.0000001
    coef = Sqr(num / den)
  EndIf
  If Bool(largeArc) = Bool(sweep)
    coef = -coef
  EndIf
  Protected cxp.d = coef * rx * y1p / ry
  Protected cyp.d = -coef * ry * x1p / rx
  Protected ccx.d = cphi * cxp - sphi * cyp + (cx + x) * 0.5
  Protected ccy.d = sphi * cxp + cphi * cyp + (cy + y) * 0.5

  Protected ux.d = (x1p - cxp) / rx
  Protected uy.d = (y1p - cyp) / ry
  Protected vx.d = (-x1p - cxp) / rx
  Protected vy.d = (-y1p - cyp) / ry
  Protected theta1.d = ATan2(ux, uy)
  Protected dtheta.d = ATan2(ux * vx + uy * vy, ux * vy - uy * vx)
  If Not sweep And dtheta > 0.0
    dtheta = dtheta - #KROMA_TAU
  ElseIf sweep And dtheta < 0.0
    dtheta = dtheta + #KROMA_TAU
  EndIf

  Protected steps.i = Int(Abs(dtheta) / (0.12) + 0.9999)
  If steps < 2 : steps = 2 : EndIf
  If steps > 256 : steps = 256 : EndIf
  Protected t.d, tt.d, px.d, py.d
  Protected i.i
  For i = 1 To steps
    t = theta1 + dtheta * (i / steps)
    px = ccx + cphi * rx * Cos(t) - sphi * ry * Sin(t)
    py = ccy + sphi * rx * Cos(t) + cphi * ry * Sin(t)
    __KPathLineTo(*p, px, py)
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i PathBounds(*path.KPath, *out.KRect)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected flat.__KFlat
  If Not __KFlattenPath(*p, 0.25, @flat)
    ProcedureReturn 0
  EndIf
  If flat\n = 0
    *out\x = 0.0 : *out\y = 0.0 : *out\width = 0.0 : *out\height = 0.0
    __KFreeFlat(@flat)
    ProcedureReturn 0
  EndIf
  Protected minX.d = flat\x(0), maxX.d = flat\x(0)
  Protected minY.d = flat\y(0), maxY.d = flat\y(0)
  Protected i.i
  For i = 1 To flat\n - 1
    If flat\x(i) < minX : minX = flat\x(i) : EndIf
    If flat\x(i) > maxX : maxX = flat\x(i) : EndIf
    If flat\y(i) < minY : minY = flat\y(i) : EndIf
    If flat\y(i) > maxY : maxY = flat\y(i) : EndIf
  Next
  *out\x = minX
  *out\y = minY
  *out\width = maxX - minX
  *out\height = maxY - minY
  __KFreeFlat(@flat)
  ProcedureReturn 1
EndProcedure

Procedure.d PathTotalLength(*path.KPath)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0.0
  EndIf
  Protected flat.__KFlat
  If Not __KFlattenPath(*p, 0.25, @flat)
    ProcedureReturn 0.0
  EndIf
  Protected total.d = 0.0
  Protected s.i, i.i, last.i
  For s = 0 To flat\ns - 1
    If s < flat\ns - 1
      last = flat\start(s + 1) - 1
    Else
      last = flat\n - 1
    EndIf
    For i = flat\start(s) To last - 1
      total = total + Sqr(PointDistanceSquared(flat\x(i), flat\y(i), flat\x(i + 1), flat\y(i + 1)))
    Next
    If flat\closed(s) And last > flat\start(s)
      total = total + Sqr(PointDistanceSquared(flat\x(last), flat\y(last), flat\x(flat\start(s)), flat\y(flat\start(s))))
    EndIf
  Next
  __KFreeFlat(@flat)
  ProcedureReturn total
EndProcedure

Procedure.i PathPointAt(*path.KPath, distance.d, *out.KPoint, *outAngle.KDoubleRef = 0)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected flat.__KFlat
  If Not __KFlattenPath(*p, 0.25, @flat) Or flat\n = 0
    ProcedureReturn 0
  EndIf
  If distance < 0.0 : distance = 0.0 : EndIf
  Protected remain.d = distance
  Protected s.i, i.i, last.i
  For s = 0 To flat\ns - 1
    If s < flat\ns - 1
      last = flat\start(s + 1) - 1
    Else
      last = flat\n - 1
    EndIf
    For i = flat\start(s) To last - 1
      Protected ax.d = flat\x(i), ay.d = flat\y(i)
      Protected bx.d = flat\x(i + 1), by.d = flat\y(i + 1)
      Protected seg.d = Sqr(PointDistanceSquared(ax, ay, bx, by))
      If seg > 0.0000001
        If remain <= seg
          Protected t.d = remain / seg
          *out\x = ax + (bx - ax) * t
          *out\y = ay + (by - ay) * t
          If *outAngle : *outAngle\value = ATan2(bx - ax, by - ay) : EndIf
          __KFreeFlat(@flat)
          ProcedureReturn 1
        EndIf
        remain = remain - seg
      EndIf
    Next
  Next
  *out\x = flat\x(flat\n - 1)
  *out\y = flat\y(flat\n - 1)
  If *outAngle
    If flat\n >= 2
      *outAngle\value = ATan2(flat\x(flat\n - 1) - flat\x(flat\n - 2), flat\y(flat\n - 1) - flat\y(flat\n - 2))
    Else
      *outAngle\value = 0.0
    EndIf
  EndIf
  __KFreeFlat(@flat)
  ProcedureReturn 0
EndProcedure

Procedure.i PathContains(*path.KPath, x.d, y.d, fillRule.i = #KROMA_FILL_NONZERO)
  Protected *p.__KPath = __KPathInternal(*path)
  If *p = 0
    ProcedureReturn 0
  EndIf
  Protected flat.__KFlat
  If Not __KFlattenPath(*p, 0.25, @flat)
    ProcedureReturn 0
  EndIf
  Protected winding.i = 0
  Protected crossings.i = 0
  Protected s.i, i.i, last.i, x0.d, y0.d, x1.d, y1.d, xi.d
  For s = 0 To flat\ns - 1
    If s < flat\ns - 1
      last = flat\start(s + 1) - 1
    Else
      last = flat\n - 1
    EndIf
    If last <= flat\start(s)
      Continue
    EndIf
    For i = flat\start(s) To last
      x0 = flat\x(i)
      y0 = flat\y(i)
      If i < last
        x1 = flat\x(i + 1)
        y1 = flat\y(i + 1)
      Else
        x1 = flat\x(flat\start(s))
        y1 = flat\y(flat\start(s))
      EndIf
      Protected a0.i = Bool(y0 > y)
      Protected a1.i = Bool(y1 > y)
      If a0 <> a1
        xi = x0 + (y - y0) * (x1 - x0) / (y1 - y0)
        If xi > x
          If y1 > y
            winding = winding + 1
          Else
            winding = winding - 1
          EndIf
          crossings = crossings + 1
        EndIf
      EndIf
    Next
  Next
  __KFreeFlat(@flat)
  If fillRule = #KROMA_FILL_EVENODD
    ProcedureReturn Bool((crossings & 1) <> 0)
  EndIf
  ProcedureReturn Bool(winding <> 0)
EndProcedure

Procedure.i PathFromSVG(svgPathData.s)
  ProcedureReturn __KPathFromSVGData(svgPathData)
EndProcedure
