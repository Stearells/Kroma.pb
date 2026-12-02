; ============================================================================
;  Kroma example 02 - primitive gallery
;
;  Demonstrates every built-in drawing primitive: rectangles, rounded
;  rectangles, circles, ellipses, triangles, polygons, lines, arcs, pies,
;  chords, rings, stars, arrows, curves, splines, grids, checkerboards,
;  path shapes and shadows.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1200
#H = 1040

Procedure Label(text.s, x.d, y.d, color.l = $FFC6A496)
  Kroma::SetTextColor(color)
  Kroma::SetFillColor(color)
  Kroma::DrawString(text, x, y)
EndProcedure

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(12, 16, 30))
Define *ctx = Kroma::Begin(*img)

Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(13, 17, 32))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(24, 20, 44))
Kroma::GradientSetLinear(*bg, 0, 0, 0, #H)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)

Define *titleFont = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Define *labelFont = Kroma::NewFont("Segoe UI", 14, Kroma::#KROMA_TEXT_NONE)

Kroma::SetFont(*titleFont, *ctx)
Label("Primitive gallery", 56, 76, Kroma::#KROMA_WHITE)
Kroma::SetFont(*labelFont, *ctx)
Label("Every Kroma drawing primitive, rendered by the software rasterizer.", 58, 126)

; --- Row 1: rectangles and rounded rectangles ---------------------------------
Kroma::FillRect(56, 150, 150, 96, Kroma::Color(90, 168, 255), *ctx)
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::SetStrokeWidth(3.0, *ctx)
Kroma::StrokeRect(236, 150, 150, 96, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(176, 107, 255), *ctx)
Kroma::FillRoundRect(416, 150, 150, 96, 26, 26, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::StrokeRoundRect(596, 150, 150, 96, 26, 26, Kroma::#KROMA_CURRENT, *ctx)
Label("FillRect", 56, 266)
Label("StrokeRect", 236, 266)
Label("FillRoundRect", 416, 266)
Label("StrokeRoundRect", 596, 266)

; --- Row 2: circles and ellipses ---------------------------------------------
Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::FillCircle(131, 340, 46, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::SetStrokeWidth(4.0, *ctx)
Kroma::StrokeCircle(311, 340, 46, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 92, 138), *ctx)
Kroma::FillEllipse(478, 340, 62, 36, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 236, 180), *ctx)
Kroma::StrokeEllipse(658, 340, 62, 36, Kroma::#KROMA_CURRENT, *ctx)
Label("FillCircle", 56, 404)
Label("StrokeCircle", 236, 404)
Label("FillEllipse", 416, 404)
Label("StrokeEllipse", 596, 404)

; --- Row 3: triangles and polygons -------------------------------------------
Kroma::SetFillColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::FillTriangle(56, 512, 150, 432, 206, 512, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 92, 138), *ctx)
Kroma::StrokeTriangle(236, 512, 330, 432, 386, 512, Kroma::#KROMA_CURRENT, *ctx)

Dim penta.Kroma::KPoint(5)
penta(0)\x = 416 : penta(0)\y = 442
penta(1)\x = 476 : penta(1)\y = 432
penta(2)\x = 526 : penta(2)\y = 470
penta(3)\x = 506 : penta(3)\y = 516
penta(4)\x = 438 : penta(4)\y = 512
Kroma::SetFillColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::FillPolygon(@penta(0), 5, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::StrokePolygon(@penta(0), 5, #True, Kroma::#KROMA_CURRENT, *ctx)
Label("FillTriangle", 56, 540)
Label("StrokeTriangle", 236, 540)
Label("FillPolygon", 416, 540)
Label("StrokePolygon", 596, 540)

; --- Row 4: lines, polylines, arrows -----------------------------------------
Kroma::SetStrokeColor(Kroma::Color(196, 208, 236), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::DrawLine(56, 590, 206, 640, Kroma::#KROMA_CURRENT, 3.0, *ctx)
Dim zigzag.Kroma::KPoint(4)
zigzag(0)\x = 246 : zigzag(0)\y = 640
zigzag(1)\x = 286 : zigzag(1)\y = 586
zigzag(2)\x = 326 : zigzag(2)\y = 640
zigzag(3)\x = 366 : zigzag(3)\y = 586
Kroma::DrawPolyline(@zigzag(0), 4, Kroma::Color(94, 242, 214), 3.0, *ctx)
Kroma::DrawArrow(426, 616, 566, 600, 16, Kroma::Color(255, 179, 92), 3.0, *ctx)
Kroma::DrawCubic(626, 620, 666, 560, 726, 680, 766, 610, Kroma::Color(176, 107, 255), 3.0, *ctx)
Label("DrawLine", 56, 668)
Label("DrawPolyline", 236, 668)
Label("DrawArrow", 416, 668)
Label("DrawCubic", 596, 668)

; --- Row 5: arcs, pies, chords, rings -----------------------------------------
Kroma::SetStrokeWidth(8.0, *ctx)
Kroma::DrawArc(136, 772, 62, 46, 200, 220, Kroma::Color(90, 168, 255), -1, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 92, 138), *ctx)
Kroma::FillPie(326, 772, 56, 46, 20, 110, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::FillChord(506, 772, 58, 46, 200, 140, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(176, 107, 255), *ctx)
Kroma::FillRing(696, 772, 52, 28, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::StrokeRing(796, 772, 52, 28, Kroma::#KROMA_CURRENT, *ctx)
Label("DrawArc", 56, 848)
Label("FillPie", 236, 848)
Label("FillChord", 416, 848)
Label("FillRing / StrokeRing", 596, 848)

; --- Row 6: stars, curves, splines, grid --------------------------------------
Kroma::SetFillColor(Kroma::Color(255, 236, 180), *ctx)
Kroma::FillStar(110, 930, 34, 15, 5, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 236, 180), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::StrokeStar(230, 930, 34, 15, 6, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawQuadratic(300, 950, 350, 900, 400, 950, Kroma::Color(90, 168, 255), 3.0, *ctx)
Dim spl.Kroma::KPoint(5)
spl(0)\x = 440 : spl(0)\y = 942
spl(1)\x = 470 : spl(1)\y = 910
spl(2)\x = 500 : spl(2)\y = 952
spl(3)\x = 530 : spl(3)\y = 910
spl(4)\x = 560 : spl(4)\y = 942
Kroma::DrawSpline(@spl(0), 5, 0.5, Kroma::Color(94, 242, 214), 3.0, *ctx)
Kroma::FillGrid(620, 902, 190, 48, 16, 16, 1.0, Kroma::Color(70, 82, 116), *ctx)
Label("FillStar / StrokeStar", 56, 982)
Label("DrawQuadratic", 300, 982)
Label("DrawSpline", 440, 982)
Label("FillGrid", 620, 982)

; --- Decorative checkerboard and shadow --------------------------------------
Kroma::FillCheckerboard(880, 150, 264, 96, 16, 16, Kroma::Color(52, 58, 82), Kroma::Color(32, 36, 52), *ctx)
Kroma::FillShadowRect(880, 300, 264, 150, 20, 22, 6, 12, Kroma::Color(0, 0, 0, 160), *ctx)
Kroma::SetFillColor(Kroma::Color(255, 255, 255, 18), *ctx)
Kroma::FillRoundRect(880, 300, 264, 150, 20, 20, Kroma::#KROMA_CURRENT, *ctx)
Label("FillCheckerboard", 880, 266)
Label("FillShadowRect", 880, 476)

; --- Paths: FillShape, StrokeShape, DrawShape -------------------------------
Define *path = Kroma::NewPath()
Kroma::PathAddCircle(*path, 990, 610, 54)
Kroma::SetFillColor(Kroma::Color(90, 168, 255, 90), *ctx)
Kroma::FillShape(*path, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::DrawShape(*path, Kroma::#KROMA_CURRENT, -1, *ctx)
Kroma::PathReset(*path)
Kroma::PathMoveTo(*path, 900, 610)
Kroma::PathCubicTo(*path, 930, 540, 1050, 680, 1080, 610)
Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::StrokeShape(*path, Kroma::#KROMA_CURRENT, 4.0, *ctx)
Label("FillShape / StrokeShape / DrawShape", 880, 500)
Kroma::FreePath(*path)

; --- Footer ------------------------------------------------------------------
Kroma::SetFont(*labelFont, *ctx)
Label("Kroma  -  software 2D graphics for PureBasic", 56, 1018, Kroma::Color(110, 124, 158))

Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "02_primitives.png")
Kroma::Shutdown()
