; ============================================================================
;  Kroma - geometric drawing primitives
; ============================================================================

Procedure.i __KDrawPathRule(*ctx.__KContext, *path.KPath, *paint.__KPaint, isStroke.i, width.d, rule.i)
  If *ctx = 0 Or *path = 0 Or *path\handle = 0 Or *paint = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *ip.__KPath = *path\handle
  Protected flat.__KFlat
  If Not __KFlattenPath(*ip, 0.2, @flat)
    ProcedureReturn 0
  EndIf
  If flat\n = 0
    __KFreeFlat(@flat)
    ProcedureReturn 1
  EndIf

  If isStroke
    Protected w.d = width
    If w < 0.0
      w = *ctx\strokeWidth
    EndIf
    If w <= 0.0
      __KFreeFlat(@flat)
      ProcedureReturn 1
    EndIf
    Protected out.__KFlat
    Protected ok.i
    If *ctx\nDash > 0
      ok = __KBuildStrokeFlat(@flat, w, *ctx\lineCap, *ctx\lineJoin, *ctx\miterLimit, *ctx\dash(), *ctx\nDash, *ctx\dashOffset, @out)
    Else
      Dim nodash.d(0)
      ok = __KBuildStrokeFlat(@flat, w, *ctx\lineCap, *ctx\lineJoin, *ctx\miterLimit, nodash(), 0, 0.0, @out)
    EndIf
    __KFreeFlat(@flat)
    If Not ok
      ProcedureReturn 0
    EndIf
    __KTransformFlat(@out, @*ctx\matrix)
    Protected r.i = __KDrawFlatFill(*ctx, @out, *paint, #KROMA_FILL_NONZERO)
    __KFreeFlat(@out)
    ProcedureReturn r
  EndIf

  __KTransformFlat(@flat, @*ctx\matrix)
  Protected fr.i = __KDrawFlatFill(*ctx, @flat, *paint, rule)
  __KFreeFlat(@flat)
  ProcedureReturn fr
EndProcedure

Procedure.i __KDrawPathInternal(*ctx.__KContext, *path.KPath, *paint.__KPaint, isStroke.i, width.d)
  ProcedureReturn __KDrawPathRule(*ctx, *path, *paint, isStroke, width, *ctx\fillRule)
EndProcedure

Procedure.i __KDrawShapePath(*ctx.__KContext, *path.KPath, fillColor.i, strokeColor.i, width.d, doFill.i, doStroke.i)
  If *ctx = 0 Or *path = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected temp.__KPaint
  Protected *paint.__KPaint
  If doFill
    *paint = __KPaintForColor(*ctx, fillColor, 0, @temp)
    If Not __KDrawPathInternal(*ctx, *path, *paint, 0, -1.0)
      ProcedureReturn 0
    EndIf
  EndIf
  If doStroke
    *paint = __KPaintForColor(*ctx, strokeColor, 1, @temp)
    If Not __KDrawPathInternal(*ctx, *path, *paint, 1, width)
      ProcedureReturn 0
    EndIf
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KFillTempPath(*path.KPath, color.i, *ctx.__KContext)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  Protected temp.__KPaint
  Protected *paint.__KPaint = __KPaintForColor(*c, color, 0, @temp)
  Protected r.i = __KDrawPathInternal(*c, *path, *paint, 0, -1.0)
  FreePath(*path)
  ProcedureReturn r
EndProcedure

Procedure.i __KStrokeTempPath(*path.KPath, color.i, width.d, *ctx.__KContext)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn 0
  EndIf
  Protected temp.__KPaint
  Protected *paint.__KPaint = __KPaintForColor(*c, color, 1, @temp)
  Protected r.i = __KDrawPathInternal(*c, *path, *paint, 1, width)
  FreePath(*path)
  ProcedureReturn r
EndProcedure

Procedure.i Clear(color.l = #KROMA_BLACK, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0 Or *c\img = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *c\img\pbImage > 0 And IsImage(*c\img\pbImage)
    ClearImage(*c\img\pbImage)
  EndIf
  Protected *buf.__KLongBuf = *c\img\pixels
  Protected col.l = __KNormalizeColor(color)
  Protected total.q = IntQ(*c\img\width) * IntQ(*c\img\height)
  Protected i.i
  For i = 0 To total - 1
    *buf\v[i] = col
  Next
  *c\img\flags = *c\img\flags | #__K_IMAGE_HAS_ALPHA
  ProcedureReturn 1
EndProcedure

Procedure.i FillRect(x.d, y.d, w.d, h.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddRect(*p, x, y, w, h)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i StrokeRect(x.d, y.d, w.d, h.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddRect(*p, x, y, w, h)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i FillRoundRect(x.d, y.d, w.d, h.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddRoundRect(*p, x, y, w, h, rx, ry)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i StrokeRoundRect(x.d, y.d, w.d, h.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddRoundRect(*p, x, y, w, h, rx, ry)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i FillCircle(cx.d, cy.d, radius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddCircle(*p, cx, cy, radius)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i StrokeCircle(cx.d, cy.d, radius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddCircle(*p, cx, cy, radius)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i FillEllipse(cx.d, cy.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddEllipse(*p, cx, cy, rx, ry)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i StrokeEllipse(cx.d, cy.d, rx.d, ry.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddEllipse(*p, cx, cy, rx, ry)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i __KPolygonArray(*points.KPoint, count.i, *out.KPath)
  If *points = 0 Or count < 3
    ProcedureReturn 0
  EndIf
  PathAddPolygon(*out, *points, count, #True)
  ProcedureReturn 1
EndProcedure

Procedure.i FillTriangle(x1.d, y1.d, x2.d, y2.d, x3.d, y3.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Dim pts.KPoint(2)
  pts(0)\x = x1 : pts(0)\y = y1
  pts(1)\x = x2 : pts(1)\y = y2
  pts(2)\x = x3 : pts(2)\y = y3
  Protected *p.KPath = NewPath()
  PathAddPolygon(*p, @pts(0), 3, #True)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i StrokeTriangle(x1.d, y1.d, x2.d, y2.d, x3.d, y3.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Dim pts.KPoint(2)
  pts(0)\x = x1 : pts(0)\y = y1
  pts(1)\x = x2 : pts(1)\y = y2
  pts(2)\x = x3 : pts(2)\y = y3
  Protected *p.KPath = NewPath()
  PathAddPolygon(*p, @pts(0), 3, #True)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i FillPolygon(*points.KPoint, count.i, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *points = 0 Or count < 3
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddPolygon(*p, *points, count, #True)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i StrokePolygon(*points.KPoint, count.i, close.i = #True, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *points = 0 Or count < 2
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddPolygon(*p, *points, count, close)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i DrawLine(x1.d, y1.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathMoveTo(*p, x1, y1)
  PathLineTo(*p, x2, y2)
  ProcedureReturn __KStrokeTempPath(*p, color, width, *ctx)
EndProcedure

Procedure.i DrawPolyline(*points.KPoint, count.i, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *points = 0 Or count < 2
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *p.KPath = NewPath()
  Protected i.i
  PathMoveTo(*p, PeekD(*points), PeekD(*points + 8))
  For i = 1 To count - 1
    Protected px.d = PeekD(*points + i * SizeOf(KPoint))
    Protected py.d = PeekD(*points + i * SizeOf(KPoint) + 8)
    PathLineTo(*p, px, py)
  Next
  ProcedureReturn __KStrokeTempPath(*p, color, width, *ctx)
EndProcedure

Procedure.i DrawArc(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddArc(*p, cx, cy, rx, ry, startAngle, sweepAngle)
  ProcedureReturn __KStrokeTempPath(*p, color, width, *ctx)
EndProcedure

Procedure.i FillPie(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathMoveTo(*p, cx, cy)
  PathLineTo(*p, cx + Cos(startAngle) * rx, cy + Sin(startAngle) * ry)
  __KPathAppendArcCubic(*p\handle, cx, cy, rx, ry, startAngle, sweepAngle, 1)
  PathClose(*p)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i FillChord(cx.d, cy.d, rx.d, ry.d, startAngle.d, sweepAngle.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  __KPathAppendArcCubic(*p\handle, cx, cy, rx, ry, startAngle, sweepAngle, 0)
  PathClose(*p)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i FillRing(cx.d, cy.d, outerRadius.d, innerRadius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddCircle(*p, cx, cy, outerRadius)
  PathAddCircle(*p, cx, cy, innerRadius)
  Protected temp.__KPaint
  Protected *paint.__KPaint = __KPaintForColor(*c, color, 0, @temp)
  Protected r.i = __KDrawPathRule(*c, *p, *paint, 0, -1.0, #KROMA_FILL_EVENODD)
  FreePath(*p)
  ProcedureReturn r
EndProcedure

Procedure.i StrokeRing(cx.d, cy.d, outerRadius.d, innerRadius.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathAddCircle(*p, cx, cy, outerRadius)
  PathAddCircle(*p, cx, cy, innerRadius)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i __KStarPath(*p.KPath, cx.d, cy.d, outerRadius.d, innerRadius.d, points.i, rotation.d)
  If points < 3
    ProcedureReturn 0
  EndIf
  Dim arr.KPoint(points * 2 - 1)
  Protected i.i
  Protected angle.d
  For i = 0 To points * 2 - 1
    angle = rotation + i * #KROMA_PI / points
    If i % 2 = 0
      arr(i)\x = cx + Cos(angle) * outerRadius
      arr(i)\y = cy + Sin(angle) * outerRadius
    Else
      arr(i)\x = cx + Cos(angle) * innerRadius
      arr(i)\y = cy + Sin(angle) * innerRadius
    EndIf
  Next
  PathAddPolygon(*p, @arr(0), points * 2, #True)
  ProcedureReturn 1
EndProcedure

Procedure.i FillStar(cx.d, cy.d, outerRadius.d, innerRadius.d, points.i, rotation.d = -1.5707963267948966, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  __KStarPath(*p, cx, cy, outerRadius, innerRadius, points, rotation)
  ProcedureReturn __KFillTempPath(*p, color, *ctx)
EndProcedure

Procedure.i StrokeStar(cx.d, cy.d, outerRadius.d, innerRadius.d, points.i, rotation.d = -1.5707963267948966, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  __KStarPath(*p, cx, cy, outerRadius, innerRadius, points, rotation)
  ProcedureReturn __KStrokeTempPath(*p, color, -1.0, *ctx)
EndProcedure

Procedure.i DrawArrow(x1.d, y1.d, x2.d, y2.d, headSize.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If headSize <= 0.0 : headSize = 8.0 : EndIf
  Protected angle.d = ATan2(x2 - x1, y2 - y1)
  Protected *p.KPath = NewPath()
  PathMoveTo(*p, x1, y1)
  PathLineTo(*p, x2, y2)
  Protected a1.d = angle + #KROMA_PI * 0.75
  Protected a2.d = angle - #KROMA_PI * 0.75
  PathMoveTo(*p, x2, y2)
  PathLineTo(*p, x2 + Cos(a1) * headSize, y2 + Sin(a1) * headSize)
  PathMoveTo(*p, x2, y2)
  PathLineTo(*p, x2 + Cos(a2) * headSize, y2 + Sin(a2) * headSize)
  ProcedureReturn __KStrokeTempPath(*p, color, width, *ctx)
EndProcedure

Procedure.i DrawCubic(x1.d, y1.d, c1x.d, c1y.d, c2x.d, c2y.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathMoveTo(*p, x1, y1)
  PathCubicTo(*p, c1x, c1y, c2x, c2y, x2, y2)
  ProcedureReturn __KStrokeTempPath(*p, color, width, *ctx)
EndProcedure

Procedure.i DrawQuadratic(x1.d, y1.d, cx.d, cy.d, x2.d, y2.d, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected *p.KPath = NewPath()
  PathMoveTo(*p, x1, y1)
  PathQuadTo(*p, cx, cy, x2, y2)
  ProcedureReturn __KStrokeTempPath(*p, color, width, *ctx)
EndProcedure

Procedure.i DrawSpline(*points.KPoint, count.i, tension.d = 0.5, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *points = 0 Or count < 2
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *p.KPath = NewPath()
  Protected i.i
  PathMoveTo(*p, PeekD(*points), PeekD(*points + 8))
  For i = 0 To count - 2
    Protected p0x.d, p0y.d, p1x.d, p1y.d, p2x.d, p2y.d, p3x.d, p3y.d
    If i > 0
      p0x = PeekD(*points + (i - 1) * SizeOf(KPoint))
      p0y = PeekD(*points + (i - 1) * SizeOf(KPoint) + 8)
    Else
      p0x = PeekD(*points)
      p0y = PeekD(*points + 8)
    EndIf
    p1x = PeekD(*points + i * SizeOf(KPoint))
    p1y = PeekD(*points + i * SizeOf(KPoint) + 8)
    p2x = PeekD(*points + (i + 1) * SizeOf(KPoint))
    p2y = PeekD(*points + (i + 1) * SizeOf(KPoint) + 8)
    If i + 2 < count
      p3x = PeekD(*points + (i + 2) * SizeOf(KPoint))
      p3y = PeekD(*points + (i + 2) * SizeOf(KPoint) + 8)
    Else
      p3x = p2x
      p3y = p2y
    EndIf
    Protected c1x.d = p1x + (p2x - p0x) * tension / 6.0
    Protected c1y.d = p1y + (p2y - p0y) * tension / 6.0
    Protected c2x.d = p2x - (p3x - p1x) * tension / 6.0
    Protected c2y.d = p2y - (p3y - p1y) * tension / 6.0
    PathCubicTo(*p, c1x, c1y, c2x, c2y, p2x, p2y)
  Next
  ProcedureReturn __KStrokeTempPath(*p, color, width, *ctx)
EndProcedure

Procedure.i FillGrid(x.d, y.d, w.d, h.d, cellWidth.d, cellHeight.d, lineWidth.d, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If cellWidth <= 0.0 Or cellHeight <= 0.0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected temp.__KPaint
  Protected *paint.__KPaint = __KPaintForColor(*c, color, 1, @temp)
  Protected *p.KPath = NewPath()
  Protected gx.d = x, gy.d = y
  While gx <= x + w
    PathMoveTo(*p, gx, y)
    PathLineTo(*p, gx, y + h)
    gx = gx + cellWidth
  Wend
  While gy <= y + h
    PathMoveTo(*p, x, gy)
    PathLineTo(*p, x + w, gy)
    gy = gy + cellHeight
  Wend
  Protected lw.d = lineWidth
  If lw <= 0.0 : lw = 1.0 : EndIf
  Protected r.i = __KDrawPathInternal(*c, *p, *paint, 1, lw)
  FreePath(*p)
  ProcedureReturn r
EndProcedure

Procedure.i FillCheckerboard(x.d, y.d, w.d, h.d, cellWidth.d, cellHeight.d, color1.l, color2.l, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If cellWidth <= 0.0 Or cellHeight <= 0.0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected cx.d, cy.d
  Protected ix.i, iy.i
  cy = y
  iy = 0
  While cy < y + h - 0.0001
    ix = 0
    cx = x
    While cx < x + w - 0.0001
      Protected cw.d = cellWidth
      Protected ch.d = cellHeight
      If cx + cw > x + w : cw = x + w - cx : EndIf
      If cy + ch > y + h : ch = y + h - cy : EndIf
      If ((ix + iy) % 2) = 0
        FillRect(cx, cy, cw, ch, color1, *ctx)
      Else
        FillRect(cx, cy, cw, ch, color2, *ctx)
      EndIf
      cx = cx + cellWidth
      ix = ix + 1
    Wend
    cy = cy + cellHeight
    iy = iy + 1
  Wend
  ProcedureReturn 1
EndProcedure

Procedure.i FillShape(*path.KPath, color.i = #KROMA_CURRENT, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected temp.__KPaint
  Protected *paint.__KPaint = __KPaintForColor(*c, color, 0, @temp)
  ProcedureReturn __KDrawPathInternal(*c, *path, *paint, 0, -1.0)
EndProcedure

Procedure.i StrokeShape(*path.KPath, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected temp.__KPaint
  Protected *paint.__KPaint = __KPaintForColor(*c, color, 1, @temp)
  ProcedureReturn __KDrawPathInternal(*c, *path, *paint, 1, width)
EndProcedure

Procedure.i DrawShape(*path.KPath, color.i = #KROMA_CURRENT, width.d = -1.0, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected r.i = FillShape(*path, color, *ctx)
  If r = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn StrokeShape(*path, color, width, *ctx)
EndProcedure

Procedure.i FillShadowRect(x.d, y.d, w.d, h.d, radius.d, blur.d, offsetX.d, offsetY.d, color.l = $80000000, *ctx.KContext = 0)
  Protected *c.__KContext = __KCtx(*ctx)
  If *c = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If blur < 0.0 : blur = 0.0 : EndIf
  Protected col.l = __KNormalizeColor(color)
  Protected baseA.i = (col >> 24) & $FF
  Protected layers.i = 8
  Protected i.i
  For i = layers To 1 Step -1
    Protected e.d = blur * i / layers
    Protected a.i = Int(baseA * (1.0 / layers) + 0.5)
    Protected lc.l = ColorWithAlpha(col, a)
    FillRoundRect(x + offsetX - e, y + offsetY - e, w + e * 2.0, h + e * 2.0, radius + e, radius + e, lc, *ctx)
  Next
  ProcedureReturn 1
EndProcedure
