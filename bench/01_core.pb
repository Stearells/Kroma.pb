; ============================================================================
;  Kroma benchmark - core math, matrices and paths
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "bench_common.pbi"

OpenConsole()
Kroma::Init()

BenchStart("core / colour")

Define i.i
Define c1.l = Kroma::Color(20, 140, 220)
Define c2.l = Kroma::Color(255, 120, 60)
Define r.l
Define t.d = 0.0

BenchBegin()
For i = 0 To 999999
  r = Kroma::ColorLerp(c1, c2, 0.37)
  BenchConsume(r)
Next
BenchStop("ColorLerp", 1000000)

BenchBegin()
For i = 0 To 999999
  r = Kroma::ColorBlendOver(c1, c2)
  BenchConsume(r)
Next
BenchStop("ColorBlendOver", 1000000)

BenchBegin()
For i = 0 To 999999
  r = Kroma::ColorMultiply(c2, 0.73)
  BenchConsume(r)
Next
BenchStop("ColorMultiply", 1000000)

BenchBegin()
For i = 0 To 999999
  Define hsl.Kroma::KColorHSL
  Kroma::ColorToHSL(c1, @hsl)
  BenchConsume(Int(hsl\h * 1000))
Next
BenchStop("ColorToHSL", 1000000)

; ----------------------------------------------------------------------------
BenchStart("core / matrices")

Define m.Kroma::KMatrix
Define n.Kroma::KMatrix
Define o.Kroma::KMatrix
Kroma::MatrixIdentity(@m)
Kroma::MatrixTranslate(@m, 12, 34)
Kroma::MatrixScale(@m, 1.5, 0.75)
Kroma::MatrixRotateDeg(@n, 24.0)
Kroma::MatrixScale(@n, 2.0, 2.0)

BenchBegin()
For i = 0 To 999999
  Kroma::MatrixMultiply(@m, @n, @o)
  BenchConsume(Int(o\a * 1000))
Next
BenchStop("MatrixMultiply", 1000000)

Define pt.Kroma::KPoint
BenchBegin()
For i = 0 To 999999
  Define mxi.i = i % 640
  Define myi.i = i % 480
  Kroma::MatrixTransformPoint(@m, mxi, myi, @pt)
  BenchConsume(Int(pt\x))
Next
BenchStop("MatrixTransformPoint", 1000000)

Define inv.Kroma::KMatrix
BenchBegin()
For i = 0 To 999999
  Kroma::MatrixInvert(@m, @inv)
  BenchConsume(Int(inv\a * 1000))
Next
BenchStop("MatrixInvert", 1000000)

; ----------------------------------------------------------------------------
BenchStart("core / paths")

Define *path = Kroma::NewPath()
Kroma::PathMoveTo(*path, 0, 240)
For i = 1 To 200
  Define a9.i = i % 9
  Define a7.i = i % 7
  Kroma::PathCubicTo(*path, i * 4, 240 - a9 * 20, i * 4 + 8, 240 + a7 * 18, (i + 1) * 4, 240)
Next

Define total.d
BenchBegin()
For i = 0 To 49
  total = Kroma::PathTotalLength(*path)
  BenchConsume(Int(total))
Next
BenchStop("PathTotalLength (200 cubics)", 50)

BenchBegin()
For i = 0 To 499
  Define pi.i = i % 700
  Kroma::PathPointAt(*path, pi, @pt, 0)
  BenchConsume(Int(pt\x))
Next
BenchStop("PathPointAt (200 cubics)", 500)

Define *small = Kroma::NewPath()
BenchBegin()
For i = 0 To 9999999
  Kroma::PathReset(*small)
  Kroma::PathMoveTo(*small, 0, 0)
  Kroma::PathLineTo(*small, 100, 50)
  Kroma::PathLineTo(*small, 100, 100)
  Kroma::PathClose(*small)
  BenchConsume(Bool(Kroma::PathIsEmpty(*small)))
Next
BenchStop("Path build 3 segments + close", 50000)

Kroma::FreePath(*small)
Kroma::FreePath(*path)

; ----------------------------------------------------------------------------
BenchStart("core / masks")

Define *mask = Kroma::NewMask(512, 512, 0)
BenchBegin()
For i = 0 To 19
  Kroma::MaskFill(*mask, 0)
  Kroma::MaskFillEllipse(*mask, 256, 256, 200, 160, 255)
  BenchConsume(Kroma::MaskGet(*mask, 256, 256))
Next
BenchStop("MaskFillEllipse 512x512", 20)

BenchBegin()
For i = 0 To 9
  Kroma::MaskBlur(*mask, 8.0)
  BenchConsume(Kroma::MaskGet(*mask, 128, 128))
Next
BenchStop("MaskBlur radius 8 (512x512)", 10)
Kroma::FreeMask(*mask)

BenchDone()
Kroma::Shutdown()
