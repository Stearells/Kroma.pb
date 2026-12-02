; ============================================================================
;  Kroma - basic geometry and affine matrices
; ============================================================================

Procedure.i MakePoint(x.d, y.d, *out.KPoint)
  If *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\x = x
  *out\y = y
  ProcedureReturn 1
EndProcedure

Procedure.i MakeSize(w.d, h.d, *out.KSize)
  If *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\width = w
  *out\height = h
  ProcedureReturn 1
EndProcedure

Procedure.i MakeRect(x.d, y.d, w.d, h.d, *out.KRect)
  If *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\x = x
  *out\y = y
  *out\width = w
  *out\height = h
  ProcedureReturn 1
EndProcedure

Procedure.i MakeMatrix(a.d, b.d, c.d, d.d, e.d, f.d, *out.KMatrix)
  If *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\a = a
  *out\b = b
  *out\c = c
  *out\d = d
  *out\e = e
  *out\f = f
  ProcedureReturn 1
EndProcedure

Procedure.d PointDistanceSquared(x1.d, y1.d, x2.d, y2.d)
  Protected dx.d = x2 - x1
  Protected dy.d = y2 - y1
  ProcedureReturn dx * dx + dy * dy
EndProcedure

Procedure.d PointDistance(x1.d, y1.d, x2.d, y2.d)
  ProcedureReturn Sqr(PointDistanceSquared(x1, y1, x2, y2))
EndProcedure

Procedure.i PointInRect(*pt.KPoint, *rect.KRect)
  If *pt = 0 Or *rect = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn Bool(*pt\x >= *rect\x And *pt\x <= *rect\x + *rect\width And *pt\y >= *rect\y And *pt\y <= *rect\y + *rect\height)
EndProcedure

Procedure.i RectIsEmpty(*rect.KRect)
  If *rect = 0
    ProcedureReturn 1
  EndIf
  ProcedureReturn Bool(*rect\width <= 0.0 Or *rect\height <= 0.0)
EndProcedure

Procedure.i RectContains(*rect.KRect, x.d, y.d)
  If *rect = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn Bool(x >= *rect\x And x <= *rect\x + *rect\width And y >= *rect\y And y <= *rect\y + *rect\height)
EndProcedure

Procedure.i RectNormalize(*rect.KRect)
  If *rect = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If *rect\width < 0.0
    *rect\x = *rect\x + *rect\width
    *rect\width = -*rect\width
  EndIf
  If *rect\height < 0.0
    *rect\y = *rect\y + *rect\height
    *rect\height = -*rect\height
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i MakeRectFromPoints(x1.d, y1.d, x2.d, y2.d, *out.KRect)
  If *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\x = x1
  *out\y = y1
  *out\width = x2 - x1
  *out\height = y2 - y1
  RectNormalize(*out)
  ProcedureReturn 1
EndProcedure

Procedure.i RectIntersect(*a.KRect, *b.KRect, *out.KRect)
  If *a = 0 Or *b = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected x1.d = *a\x
  If *b\x > x1 : x1 = *b\x : EndIf
  Protected y1.d = *a\y
  If *b\y > y1 : y1 = *b\y : EndIf
  Protected x2.d = *a\x + *a\width
  If *b\x + *b\width < x2 : x2 = *b\x + *b\width : EndIf
  Protected y2.d = *a\y + *a\height
  If *b\y + *b\height < y2 : y2 = *b\y + *b\height : EndIf
  If x2 <= x1 Or y2 <= y1
    *out\x = 0.0 : *out\y = 0.0 : *out\width = 0.0 : *out\height = 0.0
    ProcedureReturn 0
  EndIf
  *out\x = x1
  *out\y = y1
  *out\width = x2 - x1
  *out\height = y2 - y1
  ProcedureReturn 1
EndProcedure

Procedure.i RectUnion(*a.KRect, *b.KRect, *out.KRect)
  If *a = 0 Or *b = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If RectIsEmpty(*a)
    *out\x = *b\x : *out\y = *b\y : *out\width = *b\width : *out\height = *b\height
    ProcedureReturn 1
  EndIf
  If RectIsEmpty(*b)
    *out\x = *a\x : *out\y = *a\y : *out\width = *a\width : *out\height = *a\height
    ProcedureReturn 1
  EndIf
  Protected x1.d = *a\x
  If *b\x < x1 : x1 = *b\x : EndIf
  Protected y1.d = *a\y
  If *b\y < y1 : y1 = *b\y : EndIf
  Protected x2.d = *a\x + *a\width
  If *b\x + *b\width > x2 : x2 = *b\x + *b\width : EndIf
  Protected y2.d = *a\y + *a\height
  If *b\y + *b\height > y2 : y2 = *b\y + *b\height : EndIf
  *out\x = x1
  *out\y = y1
  *out\width = x2 - x1
  *out\height = y2 - y1
  ProcedureReturn 1
EndProcedure

Procedure.i RectInflate(*rect.KRect, dx.d, dy.d)
  If *rect = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *rect\x = *rect\x - dx
  *rect\y = *rect\y - dy
  *rect\width = *rect\width + dx * 2.0
  *rect\height = *rect\height + dy * 2.0
  If *rect\width < 0.0 : *rect\width = 0.0 : EndIf
  If *rect\height < 0.0 : *rect\height = 0.0 : EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i RectOffset(*rect.KRect, dx.d, dy.d)
  If *rect = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *rect\x = *rect\x + dx
  *rect\y = *rect\y + dy
  ProcedureReturn 1
EndProcedure

Procedure.i RectClamp(*rect.KRect, *bounds.KRect, *out.KRect)
  ProcedureReturn RectIntersect(*rect, *bounds, *out)
EndProcedure

; ----------------------------------------------------------------------------
;  Matrices
; ----------------------------------------------------------------------------
Procedure.i MatrixIdentity(*m.KMatrix)
  If *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *m\a = 1.0 : *m\b = 0.0 : *m\c = 0.0 : *m\d = 1.0 : *m\e = 0.0 : *m\f = 0.0
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixCopy(*src.KMatrix, *dst.KMatrix)
  If *src = 0 Or *dst = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *dst\a = *src\a : *dst\b = *src\b : *dst\c = *src\c
  *dst\d = *src\d : *dst\e = *src\e : *dst\f = *src\f
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixTranslate(*m.KMatrix, tx.d, ty.d)
  If *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *m\e = *m\e + *m\a * tx + *m\c * ty
  *m\f = *m\f + *m\b * tx + *m\d * ty
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixScale(*m.KMatrix, sx.d, sy.d)
  If *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *m\a = *m\a * sx
  *m\b = *m\b * sx
  *m\c = *m\c * sy
  *m\d = *m\d * sy
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixRotate(*m.KMatrix, radians.d)
  If *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected cs.d = Cos(radians)
  Protected sn.d = Sin(radians)
  Protected na.d = *m\a * cs + *m\c * sn
  Protected nb.d = *m\b * cs + *m\d * sn
  Protected nc.d = -*m\a * sn + *m\c * cs
  Protected nd.d = -*m\b * sn + *m\d * cs
  *m\a = na : *m\b = nb : *m\c = nc : *m\d = nd
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixRotateDeg(*m.KMatrix, degrees.d)
  ProcedureReturn MatrixRotate(*m, degrees * #KROMA_DEG2RAD)
EndProcedure

Procedure.i MatrixSkew(*m.KMatrix, kx.d, ky.d)
  If *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected na.d = *m\a + *m\c * ky
  Protected nb.d = *m\b + *m\d * ky
  Protected nc.d = *m\a * kx + *m\c
  Protected nd.d = *m\b * kx + *m\d
  *m\a = na : *m\b = nb : *m\c = nc : *m\d = nd
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixMultiply(*a.KMatrix, *b.KMatrix, *out.KMatrix)
  If *a = 0 Or *b = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected a1.d = *a\a : Protected b1.d = *a\b : Protected c1.d = *a\c
  Protected d1.d = *a\d : Protected e1.d = *a\e : Protected f1.d = *a\f
  Protected a2.d = *b\a : Protected b2.d = *b\b : Protected c2.d = *b\c
  Protected d2.d = *b\d : Protected e2.d = *b\e : Protected f2.d = *b\f
  *out\a = a1 * a2 + c1 * b2
  *out\b = b1 * a2 + d1 * b2
  *out\c = a1 * c2 + c1 * d2
  *out\d = b1 * c2 + d1 * d2
  *out\e = a1 * e2 + c1 * f2 + e1
  *out\f = b1 * e2 + d1 * f2 + f1
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixInvert(*m.KMatrix, *out.KMatrix)
  If *m = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected det.d = *m\a * *m\d - *m\b * *m\c
  If Abs(det) < #KROMA_EPSILON
    MatrixIdentity(*out)
    ProcedureReturn 0
  EndIf
  Protected inv.d = 1.0 / det
  Protected a.d = *m\a : Protected b.d = *m\b : Protected c.d = *m\c
  Protected d.d = *m\d : Protected e.d = *m\e : Protected f.d = *m\f
  *out\a = d * inv
  *out\b = -b * inv
  *out\c = -c * inv
  *out\d = a * inv
  *out\e = (c * f - d * e) * inv
  *out\f = (b * e - a * f) * inv
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixTransformPoint(*m.KMatrix, x.d, y.d, *out.KPoint)
  If *m = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected tx.d = *m\a * x + *m\c * y + *m\e
  Protected ty.d = *m\b * x + *m\d * y + *m\f
  *out\x = tx
  *out\y = ty
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixTransformRect(*m.KMatrix, *rect.KRect, *out.KRect)
  If *m = 0 Or *rect = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected x1.d = *rect\x : Protected y1.d = *rect\y
  Protected x2.d = *rect\x + *rect\width : Protected y2.d = *rect\y + *rect\height
  Protected p.KPoint
  MatrixTransformPoint(*m, x1, y1, @p)
  Protected minx.d = p\x : Protected maxx.d = p\x
  Protected miny.d = p\y : Protected maxy.d = p\y
  MatrixTransformPoint(*m, x2, y1, @p)
  If p\x < minx : minx = p\x : EndIf
  If p\x > maxx : maxx = p\x : EndIf
  If p\y < miny : miny = p\y : EndIf
  If p\y > maxy : maxy = p\y : EndIf
  MatrixTransformPoint(*m, x2, y2, @p)
  If p\x < minx : minx = p\x : EndIf
  If p\x > maxx : maxx = p\x : EndIf
  If p\y < miny : miny = p\y : EndIf
  If p\y > maxy : maxy = p\y : EndIf
  MatrixTransformPoint(*m, x1, y2, @p)
  If p\x < minx : minx = p\x : EndIf
  If p\x > maxx : maxx = p\x : EndIf
  If p\y < miny : miny = p\y : EndIf
  If p\y > maxy : maxy = p\y : EndIf
  *out\x = minx
  *out\y = miny
  *out\width = maxx - minx
  *out\height = maxy - miny
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixDecompose(*m.KMatrix, *translation.KPoint, *scale.KPoint, *rotation.KDoubleRef)
  If *m = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If *translation
    *translation\x = *m\e
    *translation\y = *m\f
  EndIf
  Protected sx.d = Sqr(*m\a * *m\a + *m\b * *m\b)
  Protected det.d = *m\a * *m\d - *m\b * *m\c
  Protected sy.d = 0.0
  If sx > #KROMA_EPSILON
    sy = det / sx
  EndIf
  If *scale
    *scale\x = sx
    *scale\y = sy
  EndIf
  If *rotation
    *rotation\value = ATan2(*m\a, *m\b)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i MatrixIsIdentity(*m.KMatrix)
  If *m = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn Bool(Abs(*m\a - 1.0) < #KROMA_EPSILON And Abs(*m\b) < #KROMA_EPSILON And Abs(*m\c) < #KROMA_EPSILON And Abs(*m\d - 1.0) < #KROMA_EPSILON And Abs(*m\e) < #KROMA_EPSILON And Abs(*m\f) < #KROMA_EPSILON)
EndProcedure
