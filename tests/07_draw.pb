; ============================================================================
;  Kroma tests - 2D primitives, shapes, curves and blend modes
; ============================================================================

#TESTING_ASCII = 1

XIncludeFile "../Libs/Testing.pb-main/Testing.pbi"
XIncludeFile "../Kroma.pbi"
XIncludeFile "test_helpers.pbi"

Suite("Kroma / draw")

Test(ClearAndRect)
  Define *img = Kroma::NewImage(32, 32, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::Clear(Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 0, 0), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 31, 31), Kroma::#KROMA_RED))
  Assert(Kroma::FillRect(4, 4, 8, 8, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 8, 8), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 0, 0), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 14, 14), Kroma::#KROMA_RED))
  Assert(Kroma::SetStrokeWidth(2.0, *ctx))
  Assert(Kroma::StrokeRect(16, 16, 8, 8, Kroma::#KROMA_GREEN, *ctx))
  Assert(KromaTestHasColor(*img, 16, 16, 24, 24, Kroma::#KROMA_GREEN))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 20, 20), Kroma::#KROMA_RED))
  Assert(Kroma::FillRect(4, 4, 0, 8, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(ClearAndRect)

Test(RoundRectCircleEllipse)
  Define *img = Kroma::NewImage(96, 32, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::FillRoundRect(0, 0, 32, 32, 8, 8, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 16, 16), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 0, 0), Kroma::#KROMA_BLACK))
  Assert(Kroma::StrokeRoundRect(0, 0, 32, 32, 8, 8, Kroma::#KROMA_GREEN, *ctx))
  Assert(Kroma::FillCircle(48, 16, 12, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 48, 16), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 48, 0), Kroma::#KROMA_BLACK))
  Assert(Kroma::StrokeCircle(48, 16, 12, Kroma::#KROMA_WHITE, *ctx))
  Assert(Kroma::FillEllipse(80, 16, 14, 6, Kroma::#KROMA_YELLOW, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 80, 16), Kroma::#KROMA_YELLOW))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 80, 2), Kroma::#KROMA_BLACK))
  Assert(Kroma::StrokeEllipse(80, 16, 14, 6, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(RoundRectCircleEllipse)

Test(TrianglesAndPolygons)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::FillTriangle(2, 2, 30, 2, 2, 30, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 6, 6), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 28, 28), Kroma::#KROMA_BLACK))
  Assert(Kroma::StrokeTriangle(2, 2, 30, 2, 2, 30, Kroma::#KROMA_GREEN, *ctx))

  Dim pts.Kroma::KPoint(3)
  pts(0)\x = 40.0 : pts(0)\y = 10.0
  pts(1)\x = 52.0 : pts(1)\y = 10.0
  pts(2)\x = 58.0 : pts(2)\y = 40.0
  pts(3)\x = 34.0 : pts(3)\y = 40.0
  Assert(Kroma::FillPolygon(@pts(0), 4, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 46, 25), Kroma::#KROMA_BLUE))
  Assert(Kroma::StrokePolygon(@pts(0), 4, #True, Kroma::#KROMA_WHITE, *ctx))
  Assert(Kroma::StrokePolygon(@pts(0), 3, #False, Kroma::#KROMA_YELLOW, *ctx))
  Assert(Kroma::DrawPolyline(@pts(0), 4, Kroma::#KROMA_RED, 2.0, *ctx))
  AssertEqual(Kroma::FillPolygon(0, 4, Kroma::#KROMA_BLUE, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::StrokePolygon(@pts(0), 0, #True, Kroma::#KROMA_BLUE, *ctx), 0)
  AssertEqual(Kroma::DrawPolyline(0, 3, Kroma::#KROMA_BLUE, 1.0, *ctx), 0)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(TrianglesAndPolygons)

Test(LinesArrowsAndCurves)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::DrawLine(0, 4, 63, 4, Kroma::#KROMA_WHITE, 3.0, *ctx))
  Assert(KromaTestHasColor(*img, 0, 2, 64, 7, Kroma::#KROMA_WHITE))
  Assert(Kroma::SetStrokeColor(Kroma::#KROMA_GREEN, *ctx))
  Assert(Kroma::SetStrokeWidth(2.0, *ctx))
  Assert(Kroma::DrawLine(0, 12, 63, 12, Kroma::#KROMA_CURRENT, -1.0, *ctx))
  Assert(KromaTestHasColor(*img, 0, 11, 64, 14, Kroma::#KROMA_GREEN))
  Assert(Kroma::DrawArrow(4, 20, 60, 20, 8, Kroma::#KROMA_RED, 2.0, *ctx))
  Assert(KromaTestHasColor(*img, 4, 18, 64, 30, Kroma::#KROMA_RED))
  Assert(Kroma::DrawCubic(0, 40, 16, 30, 48, 50, 63, 40, Kroma::#KROMA_BLUE, 2.0, *ctx))
  Assert(KromaTestCountInk(*img, 0, 34, 64, 46, Kroma::#KROMA_BLACK) > 20)
  Assert(Kroma::DrawQuadratic(0, 52, 32, 44, 63, 52, Kroma::#KROMA_YELLOW, 2.0, *ctx))
  Assert(KromaTestCountInk(*img, 0, 46, 64, 58, Kroma::#KROMA_BLACK) > 20)
  Dim pts.Kroma::KPoint(3)
  pts(0)\x = 4.0 : pts(0)\y = 60.0
  pts(1)\x = 20.0 : pts(1)\y = 56.0
  pts(2)\x = 40.0 : pts(2)\y = 62.0
  pts(3)\x = 60.0 : pts(3)\y = 58.0
  Assert(Kroma::DrawSpline(@pts(0), 4, 0.5, Kroma::#KROMA_WHITE, 2.0, *ctx))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(LinesArrowsAndCurves)

Test(ArcsPiesChordsRingsStars)
  Define *img = Kroma::NewImage(96, 96, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Kroma::Clear(Kroma::#KROMA_BLACK, *ctx)
  Assert(Kroma::FillPie(32, 32, 20, 20, 0.0, Kroma::#KROMA_PI * 0.5, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 42, 42), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 20, 20), Kroma::#KROMA_BLACK))
  Assert(Kroma::FillChord(32, 32, 20, 20, 0.0, Kroma::#KROMA_PI * 0.5, Kroma::#KROMA_GREEN, *ctx))
  Assert(Kroma::DrawArc(32, 32, 24, 24, 0.0, Kroma::#KROMA_PI, Kroma::#KROMA_BLUE, 2.0, *ctx))
  Assert(KromaTestHasColor(*img, 50, 28, 60, 38, Kroma::#KROMA_BLUE))
  Assert(Kroma::FillRing(72, 24, 20, 10, Kroma::#KROMA_YELLOW, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 72, 9), Kroma::#KROMA_YELLOW))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 72, 24), Kroma::#KROMA_BLACK))
  Assert(Kroma::StrokeRing(72, 72, 20, 10, Kroma::#KROMA_RED, *ctx))
  Assert(KromaTestCountInk(*img, 52, 64, 92, 84, Kroma::#KROMA_BLACK) > 20)
  Assert(Kroma::FillStar(24, 72, 20, 8, 5, -1.5707963, Kroma::#KROMA_WHITE, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 24, 72), Kroma::#KROMA_WHITE))
  Assert(Kroma::StrokeStar(24, 72, 20, 8, 5, -1.5707963, Kroma::#KROMA_GREEN, *ctx))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(ArcsPiesChordsRingsStars)

Test(GridAndCheckerboard)
  Define *img = Kroma::NewImage(40, 40, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::FillCheckerboard(0, 0, 32, 32, 8, 8, Kroma::#KROMA_RED, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 4, 4), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 12, 4), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 4, 12), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 12, 12), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 36, 36), Kroma::#KROMA_BLACK))
  Assert(Kroma::Clear(Kroma::#KROMA_BLACK, *ctx))
  Assert(Kroma::FillGrid(0, 0, 32, 32, 8, 8, 1, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTestCountInk(*img, 7, 1, 10, 31, Kroma::#KROMA_BLACK) > 0)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(GridAndCheckerboard)

Test(PathShapesAndShadow)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Define *circle = Kroma::NewPath()
  Assert(Kroma::PathAddCircle(*circle, 20, 20, 12))
  Assert(Kroma::FillShape(*circle, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 20, 20), Kroma::#KROMA_RED))
  AssertEqual(Kroma::FillShape(0, Kroma::#KROMA_RED, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)

  Define *ring = Kroma::NewPath()
  Assert(Kroma::PathAddCircle(*ring, 48, 20, 12))
  Assert(Kroma::StrokeShape(*ring, Kroma::#KROMA_GREEN, 3.0, *ctx))
  Assert(KromaTestHasColor(*img, 34, 16, 62, 24, Kroma::#KROMA_GREEN))

  Define *square = Kroma::NewPath()
  Assert(Kroma::PathAddRect(*square, 8, 40, 20, 16))
  Assert(Kroma::DrawShape(*square, Kroma::#KROMA_BLUE, 2.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 18, 48), Kroma::#KROMA_BLUE))

  Assert(Kroma::FillShadowRect(40, 36, 20, 20, 3, 5, 2, 2, Kroma::Color(0, 0, 0, 160), *ctx))
  Assert(KromaTestCountInk(*img, 34, 30, 64, 64, Kroma::#KROMA_BLACK) > 0)

  Assert(Kroma::FreePath(*circle))
  Assert(Kroma::FreePath(*ring))
  Assert(Kroma::FreePath(*square))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(PathShapesAndShadow)

Test(BlendModes)
  Define *img = Kroma::NewImage(32, 32, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Define bg.l = Kroma::Color(128, 128, 128)
  Define fg.l = Kroma::Color(64, 64, 64)
  Define modes.i
  Dim allModes.i(14)
  allModes(0) = Kroma::#KROMA_BLEND_NORMAL
  allModes(1) = Kroma::#KROMA_BLEND_ADD
  allModes(2) = Kroma::#KROMA_BLEND_SUBTRACT
  allModes(3) = Kroma::#KROMA_BLEND_MULTIPLY
  allModes(4) = Kroma::#KROMA_BLEND_SCREEN
  allModes(5) = Kroma::#KROMA_BLEND_OVERLAY
  allModes(6) = Kroma::#KROMA_BLEND_DARKEN
  allModes(7) = Kroma::#KROMA_BLEND_LIGHTEN
  allModes(8) = Kroma::#KROMA_BLEND_COLOR_DODGE
  allModes(9) = Kroma::#KROMA_BLEND_COLOR_BURN
  allModes(10) = Kroma::#KROMA_BLEND_HARD_LIGHT
  allModes(11) = Kroma::#KROMA_BLEND_SOFT_LIGHT
  allModes(12) = Kroma::#KROMA_BLEND_DIFFERENCE
  allModes(13) = Kroma::#KROMA_BLEND_EXCLUSION
  allModes(14) = Kroma::#KROMA_BLEND_REPLACE

  For modes = 0 To 14
    Kroma::Clear(bg, *ctx)
    Assert(Kroma::SetBlendMode(allModes(modes), *ctx))
    Assert(Kroma::FillRect(0, 0, 32, 32, fg, *ctx))
    Define px.l = Kroma::GetPixel(*img, 16, 16)
    AssertInRange(Red(px), 255, 0)
    AssertInRange(Green(px), 255, 0)
    AssertInRange(Blue(px), 255, 0)
  Next

  Kroma::Clear(bg, *ctx)
  Assert(Kroma::SetBlendMode(Kroma::#KROMA_BLEND_NORMAL, *ctx))
  Assert(Kroma::FillRect(0, 0, 32, 32, fg, *ctx))
  AssertInRange(Red(Kroma::GetPixel(*img, 16, 16)), 65, 63)

  Kroma::Clear(bg, *ctx)
  Assert(Kroma::SetBlendMode(Kroma::#KROMA_BLEND_ADD, *ctx))
  Assert(Kroma::FillRect(0, 0, 32, 32, fg, *ctx))
  AssertInRange(Red(Kroma::GetPixel(*img, 16, 16)), 193, 191)

  Kroma::Clear(bg, *ctx)
  Assert(Kroma::SetBlendMode(Kroma::#KROMA_BLEND_MULTIPLY, *ctx))
  Assert(Kroma::FillRect(0, 0, 32, 32, fg, *ctx))
  AssertInRange(Red(Kroma::GetPixel(*img, 16, 16)), 33, 31)

  Kroma::Clear(bg, *ctx)
  Assert(Kroma::SetBlendMode(Kroma::#KROMA_BLEND_DARKEN, *ctx))
  Assert(Kroma::FillRect(0, 0, 32, 32, fg, *ctx))
  AssertInRange(Red(Kroma::GetPixel(*img, 16, 16)), 65, 63)

  Kroma::Clear(bg, *ctx)
  Assert(Kroma::SetBlendMode(Kroma::#KROMA_BLEND_LIGHTEN, *ctx))
  Assert(Kroma::FillRect(0, 0, 32, 32, fg, *ctx))
  AssertInRange(Red(Kroma::GetPixel(*img, 16, 16)), 129, 127)

  Kroma::Clear(bg, *ctx)
  Assert(Kroma::SetBlendMode(Kroma::#KROMA_BLEND_REPLACE, *ctx))
  Assert(Kroma::FillRect(0, 0, 32, 32, fg, *ctx))
  AssertInRange(Red(Kroma::GetPixel(*img, 16, 16)), 65, 63)

  AssertEqual(Kroma::SetBlendMode(999, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(BlendModes)

Test(DrawingOnTransformedContext)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::TranslateContext(32, 0, *ctx))
  Assert(Kroma::FillRect(0, 0, 16, 16, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 40, 8), Kroma::#KROMA_RED))
  Assert(Kroma::ResetTransform(*ctx))
  Assert(Kroma::ScaleContext(2, 2, *ctx))
  Assert(Kroma::FillCircle(8, 8, 4, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 16, 16), Kroma::#KROMA_BLUE))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(DrawingOnTransformedContext)

RunAll()
