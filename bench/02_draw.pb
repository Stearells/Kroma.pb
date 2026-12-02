; ============================================================================
;  Kroma benchmark - rasterizer and shapes
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "bench_common.pbi"

OpenConsole()
Kroma::Init()

#W = 1024
#H = 1024

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(10, 14, 26))
Define *ctx = Kroma::Begin(*img)

BenchStart("draw / fills")

Define i.i
BenchBegin()
For i = 0 To 19
  Kroma::SetFillColor(Kroma::Color(30, 60, 120), *ctx)
  Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("FillRect 1024x1024", 20)

BenchBegin()
For i = 0 To 19
  Kroma::SetFillColor(Kroma::Color(120, 60, 180, 160), *ctx)
  Kroma::FillRoundRect(32, 32, 960, 720, 40, 40, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("FillRoundRect transparent", 20)

BenchBegin()
For i = 0 To 9
  Kroma::SetFillColor(Kroma::Color(94, 242, 214, 200), *ctx)
  Kroma::FillCircle(512, 512, 420, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("FillCircle r=420", 10)

BenchBegin()
For i = 0 To 9
  Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
  Kroma::SetStrokeWidth(12.0, *ctx)
  Kroma::StrokeCircle(512, 512, 400, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("StrokeCircle r=400 width 12", 10)

BenchBegin()
For i = 0 To 19
  Kroma::SetStrokeColor(Kroma::Color(255, 92, 138), *ctx)
  Kroma::SetStrokeWidth(6.0, *ctx)
  Kroma::StrokeRoundRect(0, 0, #W, #H, 80, 80, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("StrokeRoundRect 1024x1024", 20)

BenchBegin()
For i = 0 To 9
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 90), *ctx)
  Kroma::SetStrokeWidth(3.0, *ctx)
  Kroma::DrawLine(0, 0, #W, #H, Kroma::#KROMA_CURRENT, 3.0, *ctx)
  Kroma::DrawLine(#W, 0, 0, #H, Kroma::#KROMA_CURRENT, 3.0, *ctx)
Next
BenchStop("DrawLine diagonal x2", 10)

; ----------------------------------------------------------------------------
BenchStart("draw / gradients")

Define *grad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*grad, 0.0, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*grad, 0.5, Kroma::Color(90, 168, 255))
Kroma::GradientAddStop(*grad, 1.0, Kroma::Color(255, 92, 138))
Kroma::GradientSetLinear(*grad, 0, 0, #W, #H)
Kroma::SetFillGradient(*grad, *ctx)

BenchBegin()
For i = 0 To 19
  Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("FillRect linear gradient", 20)

Define *radial = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_RADIAL)
Kroma::GradientAddStop(*radial, 0.0, Kroma::Color(255, 240, 190))
Kroma::GradientAddStop(*radial, 1.0, Kroma::Color(120, 60, 160, 0))
Kroma::GradientSetRadial(*radial, 512, 512, 512, 0, 0)
Kroma::SetFillGradient(*radial, *ctx)
BenchBegin()
For i = 0 To 9
  Kroma::FillCircle(512, 512, 480, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("FillCircle radial gradient", 10)
Kroma::SetFillColor(Kroma::Color(20, 25, 42), *ctx)

BenchBegin()
For i = 0 To 19
  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 18), *ctx)
  Kroma::FillGrid(0, 0, #W, #H, 32, 32, 1.0, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("FillGrid 32px cells", 20)

; ----------------------------------------------------------------------------
BenchStart("draw / paths and text")

Define *path = Kroma::NewPath()
Kroma::PathAddCircle(*path, 512, 512, 380)
Kroma::PathAddCircle(*path, 512, 512, 220)
BenchBegin()
For i = 0 To 9
  Kroma::SetFillColor(Kroma::Color(94, 242, 214, 140), *ctx)
  Kroma::FillShape(*path, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("FillShape ring (2 circles)", 10)

BenchBegin()
For i = 0 To 9
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 110), *ctx)
  Kroma::SetStrokeWidth(4.0, *ctx)
  Kroma::StrokeShape(*path, Kroma::#KROMA_CURRENT, 4.0, *ctx)
Next
BenchStop("StrokeShape ring width 4", 10)

Define *clip = Kroma::NewPath()
Kroma::PathAddRoundRect(*clip, 100, 100, 824, 600, 48, 48)
BenchBegin()
For i = 0 To 9
  Kroma::SetClipPath(*clip, *ctx)
  Kroma::SetFillColor(Kroma::Color(255, 92, 138, 120), *ctx)
  Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::ClearClip(*ctx)
Next
BenchStop("SetClipPath + FillRect", 3)

Define *font = Kroma::NewFont("Segoe UI", 24, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*font, *ctx)
Kroma::SetTextColor(Kroma::#KROMA_WHITE, *ctx)
Kroma::DrawString("Warm up the glyph cache", 10, 10, Kroma::#KROMA_CURRENT, *ctx)
BenchBegin()
For i = 0 To 999
  Define dy.i = i % 400
  Kroma::DrawString("Kroma rasterizer benchmark", 20, 40 + dy, Kroma::#KROMA_CURRENT, *ctx)
Next
BenchStop("DrawString cached 24px", 1000)

Kroma::DestroyFont(*font)
Kroma::FreePath(*clip)
Kroma::FreePath(*path)
Kroma::FreeGradient(*radial)
Kroma::FreeGradient(*grad)
Kroma::Finish(*ctx)
Kroma::DestroyImage(*img)
BenchDone()
Kroma::Shutdown()
