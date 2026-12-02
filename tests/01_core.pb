; ============================================================================
;  Kroma tests - core runtime, colors, geometry and matrices
; ============================================================================

#TESTING_ASCII = 1

XIncludeFile "../Libs/Testing.pb-main/Testing.pbi"
XIncludeFile "../Kroma.pbi"
XIncludeFile "test_helpers.pbi"

Suite("Kroma / core")

Test(RuntimeVersion)
  AssertStrEqual(Kroma::Version(), "1.0.0")
  AssertEqual(Kroma::#KROMA_VERSION_MAJOR, 1)
  AssertEqual(Kroma::#KROMA_VERSION_MINOR, 0)
  AssertEqual(Kroma::#KROMA_VERSION_PATCH, 0)
  Kroma::Init()
  Kroma::ClearError()
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_OK)
  AssertStrEqual(Kroma::LastErrorText(), "ok")
  Assert(Kroma::NowMicroseconds() > 0)
EndTest(RuntimeVersion)

Test(ColorConstruction)
  AssertEqual(Red(Kroma::Color(10, 20, 30)), 10)
  AssertEqual(Green(Kroma::Color(10, 20, 30)), 20)
  AssertEqual(Blue(Kroma::Color(10, 20, 30)), 30)
  AssertEqual(Alpha(Kroma::Color(10, 20, 30)), 255)
  AssertEqual(Alpha(Kroma::Color(10, 20, 30, 42)), 42)
  AssertEqual(Kroma::Color(300, -5, 999), Kroma::Color(255, 0, 255))
  AssertEqual(Kroma::#KROMA_TRANSPARENT, 0)
  AssertEqual(Red(Kroma::#KROMA_RED), 255)
  AssertEqual(Green(Kroma::#KROMA_GREEN), 255)
  AssertEqual(Blue(Kroma::#KROMA_BLUE), 255)
EndTest(ColorConstruction)

Test(ColorHexParsing)
  AssertEqual(Kroma::ColorHex("#FF8000"), Kroma::Color(255, 128, 0))
  AssertEqual(Kroma::ColorHex("FF8000"), Kroma::Color(255, 128, 0))
  AssertEqual(Kroma::ColorHex("#F80"), Kroma::Color(255, 136, 0))
  AssertEqual(Alpha(Kroma::ColorHex("#102030", 128)), 128)
  AssertEqual(Kroma::ColorHex("#GGGGGG"), Kroma::#KROMA_TRANSPARENT)
  AssertEqual(Kroma::ColorHex(""), Kroma::#KROMA_TRANSPARENT)
EndTest(ColorHexParsing)

Test(ColorAdjustments)
  AssertEqual(Alpha(Kroma::ColorWithAlpha(Kroma::#KROMA_WHITE, 33)), 33)
  AssertEqual(Red(Kroma::ColorLerp(Kroma::#KROMA_BLACK, Kroma::#KROMA_WHITE, 0.0)), 0)
  AssertEqual(Red(Kroma::ColorLerp(Kroma::#KROMA_BLACK, Kroma::#KROMA_WHITE, 1.0)), 255)
  AssertEqual(Red(Kroma::ColorMultiply(Kroma::Color(100, 50, 25), 0.5)), 50)
  AssertEqual(Red(Kroma::ColorLighten(Kroma::Color(100, 100, 100), 0.2)), 131)
  AssertEqual(Red(Kroma::ColorDarken(Kroma::Color(100, 100, 100), 0.2)), 80)
  AssertEqual(Green(Kroma::ColorGrayscale(Kroma::Color(255, 0, 0))), 76)
  AssertApproxEqual(Kroma::ColorLuminance(Kroma::#KROMA_WHITE), 1.0, 0.01)
EndTest(ColorAdjustments)

Test(ColorSaturation)
  Define saturated.l = Kroma::ColorSaturate(Kroma::Color(128, 100, 80), 0.5)
  Define desaturated.l = Kroma::ColorDesaturate(Kroma::Color(200, 20, 20), 1.0)
  Assert(Red(saturated) >= Red(Kroma::Color(128, 100, 80)))
  AssertEqual(Red(desaturated), Green(desaturated))
  AssertEqual(Green(desaturated), Blue(desaturated))
EndTest(ColorSaturation)

Test(ColorHslRoundTrip)
  Define hsl.Kroma::KColorHSL
  Kroma::ColorToHSL(Kroma::Color(255, 0, 0), @hsl)
  AssertApproxEqual(hsl\l, 0.5, 0.01)
  AssertApproxEqual(hsl\s, 1.0, 0.01)
  AssertApproxEqual(hsl\a, 1.0, 0.01)
  Define back.l = Kroma::ColorFromHSL(hsl\h, hsl\s, hsl\l, 200)
  AssertApproxEqual(Red(back), 255, 1)
  AssertApproxEqual(Green(back), 0, 1)
  AssertApproxEqual(Blue(back), 0, 1)
  AssertEqual(Alpha(back), 200)
EndTest(ColorHslRoundTrip)

Test(ColorComposition)
  Assert(Kroma::ColorEqual(Kroma::ColorBlendOver(Kroma::Color(0, 0, 0), Kroma::Color(255, 255, 255)), Kroma::Color(255, 255, 255)))
  Assert(Kroma::ColorEqual(Kroma::ColorBlendOver(Kroma::#KROMA_RED, Kroma::ColorWithAlpha(Kroma::#KROMA_BLUE, 0)), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::Color(1, 2, 3, 4), Kroma::Color(1, 2, 3, 4)))
  AssertNotEqual(Kroma::ColorEqual(Kroma::Color(1, 2, 3), Kroma::Color(3, 2, 1)), 1)
  AssertEqual(Alpha(Kroma::ColorRandom()), 255)
EndTest(ColorComposition)

Test(GeometryConstruction)
  Define pt.Kroma::KPoint
  Define sz.Kroma::KSize
  Define rc.Kroma::KRect
  Assert(Kroma::MakePoint(4, 5, @pt))
  AssertApproxEqual(pt\x, 4.0, 0.0001)
  AssertApproxEqual(pt\y, 5.0, 0.0001)
  Assert(Kroma::MakeSize(7, 9, @sz))
  AssertApproxEqual(sz\width, 7.0, 0.0001)
  AssertApproxEqual(sz\height, 9.0, 0.0001)
  Assert(Kroma::MakeRect(1, 2, 3, 4, @rc))
  AssertApproxEqual(rc\x, 1.0, 0.0001)
  AssertApproxEqual(rc\width, 3.0, 0.0001)
  AssertNull(Kroma::MakePoint(0, 0, 0))
  AssertNull(Kroma::MakeRect(0, 0, 0, 0, 0))
EndTest(GeometryConstruction)

Test(GeometryDistances)
  AssertApproxEqual(Kroma::PointDistance(0, 0, 3, 4), 5.0, 0.0001)
  AssertApproxEqual(Kroma::PointDistanceSquared(0, 0, 3, 4), 25.0, 0.0001)
  AssertApproxEqual(Kroma::PointDistance(-2, -2, 1, 2), 5.0, 0.0001)
EndTest(GeometryDistances)

Test(RectangleQueries)
  Define rc.Kroma::KRect
  Define pt.Kroma::KPoint
  Kroma::MakeRect(10, 20, 30, 40, @rc)
  Kroma::MakePoint(15, 25, @pt)
  Assert(Kroma::PointInRect(@pt, @rc))
  Assert(Kroma::RectContains(@rc, 10, 20))
  Assert(Kroma::RectContains(@rc, 39, 59))
  AssertEqual(Kroma::RectContains(@rc, 9, 20), 0)
  AssertEqual(Kroma::RectIsEmpty(@rc), 0)
  Define empty.Kroma::KRect
  Kroma::MakeRect(0, 0, 0, 10, @empty)
  Assert(Kroma::RectIsEmpty(@empty))
EndTest(RectangleQueries)

Test(RectangleOperations)
  Define a.Kroma::KRect
  Define b.Kroma::KRect
  Define out.Kroma::KRect
  Define bounds.Kroma::KRect
  Kroma::MakeRect(0, 0, 10, 10, @a)
  Kroma::MakeRect(5, 5, 10, 10, @b)
  Assert(Kroma::RectIntersect(@a, @b, @out))
  AssertApproxEqual(out\x, 5.0, 0.0001)
  AssertApproxEqual(out\width, 5.0, 0.0001)
  Assert(Kroma::RectUnion(@a, @b, @out))
  AssertApproxEqual(out\x, 0.0, 0.0001)
  AssertApproxEqual(out\width, 15.0, 0.0001)
  Assert(Kroma::RectInflate(@a, 2, 3))
  AssertApproxEqual(a\x, -2.0, 0.0001)
  AssertApproxEqual(a\height, 16.0, 0.0001)
  Assert(Kroma::RectOffset(@a, 2, 3))
  AssertApproxEqual(a\x, 0.0, 0.0001)
  Kroma::MakeRect(0, 0, 100, 100, @bounds)
  Kroma::MakeRect(-10, -10, 30, 30, @a)
  Assert(Kroma::RectClamp(@a, @bounds, @out))
  AssertApproxEqual(out\x, 0.0, 0.0001)
  AssertApproxEqual(out\width, 20.0, 0.0001)
EndTest(RectangleOperations)

Test(RectangleNormalize)
  Define rc.Kroma::KRect
  Kroma::MakeRectFromPoints(50, 40, 10, 5, @rc)
  AssertApproxEqual(rc\width, 40.0, 0.0001)
  AssertApproxEqual(rc\height, 35.0, 0.0001)
  rc\x = 50.0
  rc\y = 40.0
  rc\width = -40.0
  rc\height = -35.0
  Assert(Kroma::RectNormalize(@rc))
  AssertApproxEqual(rc\x, 10.0, 0.0001)
  AssertApproxEqual(rc\y, 5.0, 0.0001)
  AssertApproxEqual(rc\width, 40.0, 0.0001)
  AssertApproxEqual(rc\height, 35.0, 0.0001)
EndTest(RectangleNormalize)

Test(MatrixBasics)
  Define m.Kroma::KMatrix
  Define copy.Kroma::KMatrix
  Assert(Kroma::MatrixIdentity(@m))
  Assert(Kroma::MatrixIsIdentity(@m))
  Assert(Kroma::MatrixTranslate(@m, 5, 7))
  AssertEqual(Kroma::MatrixIsIdentity(@m), 0)
  Assert(Kroma::MatrixCopy(@m, @copy))
  AssertApproxEqual(copy\e, 5.0, 0.0001)
  AssertApproxEqual(copy\f, 7.0, 0.0001)
EndTest(MatrixBasics)

Test(MatrixTransformPoint)
  Define m.Kroma::KMatrix
  Define pt.Kroma::KPoint
  Kroma::MatrixIdentity(@m)
  Kroma::MatrixTranslate(@m, 5, 7)
  Assert(Kroma::MatrixTransformPoint(@m, 1, 1, @pt))
  AssertApproxEqual(pt\x, 6.0, 0.0001)
  AssertApproxEqual(pt\y, 8.0, 0.0001)
  Kroma::MatrixIdentity(@m)
  Kroma::MatrixScale(@m, 2, 3)
  Kroma::MatrixTransformPoint(@m, 4, 5, @pt)
  AssertApproxEqual(pt\x, 8.0, 0.0001)
  AssertApproxEqual(pt\y, 15.0, 0.0001)
EndTest(MatrixTransformPoint)

Test(MatrixRotation)
  Define m.Kroma::KMatrix
  Define pt.Kroma::KPoint
  Kroma::MatrixIdentity(@m)
  Kroma::MatrixRotate(@m, Kroma::#KROMA_PI * 0.5)
  Kroma::MatrixTransformPoint(@m, 10, 0, @pt)
  AssertApproxEqual(pt\x, 0.0, 0.001)
  AssertApproxEqual(pt\y, 10.0, 0.001)
  Kroma::MatrixIdentity(@m)
  Kroma::MatrixRotateDeg(@m, 180)
  Kroma::MatrixTransformPoint(@m, 4, 0, @pt)
  AssertApproxEqual(pt\x, -4.0, 0.001)
  AssertApproxEqual(pt\y, 0.0, 0.001)
EndTest(MatrixRotation)

Test(MatrixSkewMultiply)
  Define a.Kroma::KMatrix
  Define b.Kroma::KMatrix
  Define out.Kroma::KMatrix
  Define pt.Kroma::KPoint
  Kroma::MatrixIdentity(@a)
  Kroma::MatrixSkew(@a, 1.0, 0.0)
  Kroma::MatrixTransformPoint(@a, 0, 10, @pt)
  AssertApproxEqual(pt\x, 10.0, 0.001)
  Kroma::MatrixIdentity(@a)
  Kroma::MatrixIdentity(@b)
  Kroma::MatrixTranslate(@a, 10, 0)
  Kroma::MatrixScale(@b, 2, 2)
  Assert(Kroma::MatrixMultiply(@a, @b, @out))
  Kroma::MatrixTransformPoint(@out, 1, 1, @pt)
  AssertApproxEqual(pt\x, 12.0, 0.001)
EndTest(MatrixSkewMultiply)

Test(MatrixInvertDecompose)
  Define m.Kroma::KMatrix
  Define inv.Kroma::KMatrix
  Define back.Kroma::KMatrix
  Define pt.Kroma::KPoint
  Define rc.Kroma::KRect
  Define out.Kroma::KRect
  Define tr.Kroma::KPoint
  Define sc.Kroma::KPoint
  Define rot.Kroma::KDoubleRef
  Kroma::MatrixIdentity(@m)
  Kroma::MatrixTranslate(@m, 30, 40)
  Kroma::MatrixScale(@m, 2, 3)
  Assert(Kroma::MatrixInvert(@m, @inv))
  Assert(Kroma::MatrixMultiply(@m, @inv, @back))
  Assert(Kroma::MatrixIsIdentity(@back))
  Kroma::MakeRect(0, 0, 10, 10, @rc)
  Assert(Kroma::MatrixTransformRect(@m, @rc, @out))
  AssertApproxEqual(out\x, 30.0, 0.001)
  AssertApproxEqual(out\width, 20.0, 0.001)
  Assert(Kroma::MatrixDecompose(@m, @tr, @sc, @rot))
  AssertApproxEqual(tr\x, 30.0, 0.001)
  AssertApproxEqual(sc\y, 3.0, 0.001)
EndTest(MatrixInvertDecompose)

Test(MatrixMakeAndGuard)
  Define m.Kroma::KMatrix
  Assert(Kroma::MakeMatrix(1, 0, 0, 1, 0, 0, @m))
  Assert(Kroma::MatrixIsIdentity(@m))
  AssertNull(Kroma::MatrixIdentity(0))
  AssertNull(Kroma::MatrixInvert(0, @m))
  AssertEqual(Kroma::MatrixIsIdentity(0), 0)
EndTest(MatrixMakeAndGuard)

RunAll()
