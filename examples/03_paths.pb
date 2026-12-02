; ============================================================================
;  Kroma example 03 - paths and vector shapes
;
;  Shows path construction, arcs, bezier curves, SVG path data, bounds,
;  hit-testing, length sampling, transforms, dash patterns and fill rules.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1200
#H = 900

Procedure PLabel(text.s, x.d, y.d, color.l = $FF96A4C6)
  Kroma::SetTextColor(color)
  Kroma::SetFillColor(color)
  Kroma::DrawString(text, x, y)
EndProcedure

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(11, 15, 28))
Define *ctx = Kroma::Begin(*img)

Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(12, 16, 32))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(24, 20, 44))
Kroma::GradientSetLinear(*bg, 0, 0, #W, #H)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)

Define *titleFont = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Define *labelFont = Kroma::NewFont("Segoe UI", 14, Kroma::#KROMA_TEXT_NONE)
Kroma::SetFont(*titleFont, *ctx)
PLabel("Paths", 56, 62, Kroma::#KROMA_WHITE)
Kroma::SetFont(*labelFont, *ctx)
PLabel("Bezier curves, arcs, SVG data, hit-testing and precise sampling.", 58, 112)

; ============================================================================
;  Panel 1 - a blended flower built from curves
; ============================================================================
Define *flower = Kroma::NewPath()
Kroma::PathMoveTo(*flower, 230, 300)
Kroma::PathCubicTo(*flower, 150, 210, 110, 330, 210, 366)
Kroma::PathQuadTo(*flower, 230, 390, 250, 366)
Kroma::PathCubicTo(*flower, 350, 330, 310, 210, 230, 300)
Kroma::PathClose(*flower)

Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::SetLineCap(Kroma::#KROMA_CAP_ROUND, *ctx)
Kroma::SetLineJoin(Kroma::#KROMA_JOIN_ROUND, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 92, 138, 70), *ctx)
Kroma::FillShape(*flower, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 92, 138), *ctx)
Kroma::StrokeShape(*flower, Kroma::#KROMA_CURRENT, 3.0, *ctx)

; Inner outline drawn with a dash.
Kroma::PathReset(*flower)
Kroma::PathMoveTo(*flower, 230, 320)
Kroma::PathCubicTo(*flower, 190, 270, 170, 330, 230, 350)
Kroma::PathCubicTo(*flower, 290, 330, 270, 270, 230, 320)
Kroma::SetDash(6.0, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 236, 180), *ctx)
Kroma::StrokeShape(*flower, Kroma::#KROMA_CURRENT, 2.0, *ctx)
Kroma::ClearDash(*ctx)

PLabel("Cubic + quadratic beziers", 96, 412)
PLabel("PathTotalLength: " + StrD(Kroma::PathTotalLength(*flower), 1) + " px", 96, 432)

; ============================================================================
;  Panel 2 - arcs, clone, even-odd holes
; ============================================================================
Define *ring = Kroma::NewPath()
Kroma::PathAddCircle(*ring, 700, 300, 92)
Kroma::PathAddCircle(*ring, 700, 300, 48)

Kroma::SetFillRule(Kroma::#KROMA_FILL_EVENODD, *ctx)
Kroma::SetFillColor(Kroma::Color(94, 242, 214, 90), *ctx)
Kroma::FillShape(*ring, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214), *ctx)
Dim dashes.d(3)
dashes(0) = 10.0 : dashes(1) = 6.0 : dashes(2) = 2.0 : dashes(3) = 6.0
Kroma::SetDashPattern(@dashes(0), 4, 2.0, *ctx)
Kroma::StrokeShape(*ring, Kroma::#KROMA_CURRENT, 2.0, *ctx)
Kroma::ClearDash(*ctx)

Define *arcs = Kroma::ClonePath(*ring)
Kroma::PathReset(*arcs)
Kroma::PathAddArc(*arcs, 700, 300, 128, 128, 0.0, Kroma::#KROMA_PI)
Kroma::PathAddArc(*arcs, 700, 300, 128, 128, Kroma::#KROMA_PI, Kroma::#KROMA_PI)
Kroma::SetStrokeColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::SetLineCap(Kroma::#KROMA_CAP_SQUARE, *ctx)
Kroma::StrokeShape(*arcs, Kroma::#KROMA_CURRENT, 4.0, *ctx)

; Elliptical SVG arc commands.
Kroma::PathReset(*arcs)
Kroma::PathMoveTo(*arcs, 420, 226)
Kroma::PathArcTo(*arcs, 36, 22, 0, 0, 1, 490, 226)
Kroma::PathArcTo(*arcs, 36, 22, 0, 0, 0, 560, 226)
Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::SetLineCap(Kroma::#KROMA_CAP_ROUND, *ctx)
Kroma::StrokeShape(*arcs, Kroma::#KROMA_CURRENT, 3.0, *ctx)

PLabel("Even-odd holes, arcs and clone", 560, 452)

; ============================================================================
;  Panel 3 - SVG path data and geometric primitives in one path
; ============================================================================
Define *shape = Kroma::PathFromSVG("M 80 560 C 80 500 160 500 160 560 L 160 640 L 80 640 Z M 104 560 C 104 528 136 528 136 560 L 136 616 L 104 616 Z")
If *shape
  Kroma::SetFillColor(Kroma::Color(176, 107, 255, 150), *ctx)
  Kroma::SetFillRule(Kroma::#KROMA_FILL_NONZERO, *ctx)
  Kroma::FillShape(*shape, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(176, 107, 255), *ctx)
  Kroma::StrokeShape(*shape, Kroma::#KROMA_CURRENT, 2.0, *ctx)

  Define bounds.Kroma::KRect
  Kroma::PathBounds(*shape, @bounds)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 80), *ctx)
  Kroma::SetDash(4.0, *ctx)
  Kroma::StrokeRect(bounds\x, bounds\y, bounds\width, bounds\height, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::ClearDash(*ctx)
  Define inside.i = Kroma::PathContains(*shape, bounds\x + bounds\width * 0.5, bounds\y + bounds\height * 0.5)
  PLabel("PathFromSVG / PathBounds", 80, 676)
  PLabel("PathContains(center) = " + Str(inside), 80, 696)
  Kroma::FreePath(*shape)
EndIf

; Compose primitives into a single path.
Define *combo = Kroma::NewPath()
Dim pts.Kroma::KPoint(3)
pts(0)\x = 330 : pts(0)\y = 560
pts(1)\x = 410 : pts(1)\y = 520
pts(2)\x = 400 : pts(2)\y = 620
Kroma::PathAddRoundRect(*combo, 280, 530, 92, 110, 18, 18)
Kroma::PathAddEllipse(*combo, 430, 585, 54, 34)
Kroma::PathAddPolygon(*combo, @pts(0), 3, #True)
Kroma::PathAddRect(*combo, 490, 538, 46, 46)
Kroma::SetFillColor(Kroma::Color(90, 168, 255, 110), *ctx)
Kroma::FillShape(*combo, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::StrokeShape(*combo, Kroma::#KROMA_CURRENT, 2.0, *ctx)

; PathAddPath and PathIsEmpty.
Define *combined = Kroma::NewPath()
Kroma::PathAddPath(*combined, *combo)
Kroma::PathReset(*combo)
If Kroma::PathIsEmpty(*combo)
  PLabel("PathAddPath / PathIsEmpty / PathReset", 280, 722)
EndIf

; ============================================================================
;  Panel 4 - length sampling, transforms, dashed stroke
; ============================================================================
Define *wave = Kroma::NewPath()
Kroma::PathMoveTo(*wave, 700, 650)
Kroma::PathCubicTo(*wave, 780, 520, 860, 760, 940, 620)
Kroma::PathCubicTo(*wave, 1000, 520, 1060, 700, 1110, 640)

Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 60), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::StrokeShape(*wave, Kroma::#KROMA_CURRENT, 2.0, *ctx)

Define total.d = Kroma::PathTotalLength(*wave)
Define i.i
Define pt.Kroma::KPoint
Define angle.Kroma::KDoubleRef
For i = 0 To 20
  If Kroma::PathPointAt(*wave, total * i / 20.0, @pt, @angle)
    Kroma::SetFillColor(Kroma::Color(94, 242, 214, 80 + i * 6), *ctx)
    Kroma::FillCircle(pt\x, pt\y, 3.0 + i * 0.12, Kroma::#KROMA_CURRENT, *ctx)
  EndIf
Next

; Sample the midpoint and mark its tangent.
If Kroma::PathPointAt(*wave, total * 0.5, @pt, @angle)
  Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
  Kroma::SetStrokeWidth(2.0, *ctx)
  Kroma::DrawLine(pt\x - Cos(angle\value) * 26, pt\y - Sin(angle\value) * 26, pt\x + Cos(angle\value) * 26, pt\y + Sin(angle\value) * 26, Kroma::#KROMA_CURRENT, 2.0, *ctx)
  Kroma::SetFillColor(Kroma::Color(255, 179, 92), *ctx)
  Kroma::FillCircle(pt\x, pt\y, 6, Kroma::#KROMA_CURRENT, *ctx)
EndIf

; Transform a copy of a path.
Define *moved = Kroma::ClonePath(*wave)
Kroma::PathReset(*moved)
Kroma::PathAddCircle(*moved, 0, 0, 40)
Define m.Kroma::KMatrix
Kroma::MatrixIdentity(@m)
Kroma::MatrixTranslate(@m, 1030, 760)
Kroma::MatrixScale(@m, 1.6, 1.0)
Kroma::PathTransform(*moved, @m)
Kroma::SetFillColor(Kroma::Color(255, 236, 180, 90), *ctx)
Kroma::FillShape(*moved, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 236, 180), *ctx)
Kroma::StrokeShape(*moved, Kroma::#KROMA_CURRENT, 2.0, *ctx)

PLabel("PathPointAt + tangent  /  PathTransform", 700, 806)

Kroma::FreePath(*moved)
Kroma::FreePath(*wave)
Kroma::FreePath(*combined)
Kroma::FreePath(*combo)
Kroma::FreePath(*arcs)
Kroma::FreePath(*ring)
Kroma::FreePath(*flower)
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "03_paths.png")
Kroma::Shutdown()
