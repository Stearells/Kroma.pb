; ============================================================================
;  Kroma benchmark - compositing and blitting
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "bench_common.pbi"

OpenConsole()
Kroma::Init()

#S = 512

Procedure MakeLayer(color1.l, color2.l)
  Define *img = Kroma::NewImage(#S, #S, color1)
  Define *c = Kroma::Begin(*img)
  Define *g = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(*g, 0.0, color1)
  Kroma::GradientAddStop(*g, 1.0, color2)
  Kroma::GradientSetLinear(*g, 0, 0, #S, #S)
  Kroma::SetFillGradient(*g, *c)
  Kroma::FillRect(0, 0, #S, #S, Kroma::#KROMA_CURRENT, *c)
  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 90), *c)
  Kroma::FillCircle(256, 256, 180, Kroma::#KROMA_CURRENT, *c)
  Kroma::Finish(*c)
  Kroma::FreeGradient(*g)
  ProcedureReturn *img
EndProcedure

Define *base = MakeLayer(Kroma::Color(20, 40, 90), Kroma::Color(90, 30, 110))
Define *top = MakeLayer(Kroma::Color(255, 140, 60), Kroma::Color(60, 220, 180))
Define *canvasImg = Kroma::NewImage(#S, #S, Kroma::#KROMA_BLACK)

BenchStart("blend / full-surface blits")

Define i.i
Dim modes.i(4)
modes(0) = Kroma::#KROMA_BLEND_NORMAL
modes(1) = Kroma::#KROMA_BLEND_SCREEN
modes(2) = Kroma::#KROMA_BLEND_MULTIPLY
modes(3) = Kroma::#KROMA_BLEND_OVERLAY
modes(4) = Kroma::#KROMA_BLEND_DIFFERENCE

Dim modeNames.s(4)
modeNames(0) = "BlitImage NORMAL 512x512"
modeNames(1) = "BlitImage SCREEN 512x512"
modeNames(2) = "BlitImage MULTIPLY 512x512"
modeNames(3) = "BlitImage OVERLAY 512x512"
modeNames(4) = "BlitImage DIFFERENCE 512x512"

Define m.i
For m = 0 To 4
  Define *ctx = Kroma::Begin(*canvasImg)
  Kroma::SetBlendMode(modes(m), *ctx)
  BenchBegin()
  For i = 0 To 19
    Kroma::BlitImage(*top, 0, 0, #S, #S, 1.0, *ctx)
  Next
  BenchStop(modeNames(m), 20)
  Kroma::Finish(*ctx)
Next

Define *ctx2 = Kroma::Begin(*canvasImg)
BenchBegin()
For i = 0 To 19
  Kroma::BlitImage(*top, 0, 0, #S, #S, 0.5, *ctx2)
Next
BenchStop("BlitImage NORMAL opacity 0.5", 20)

BenchBegin()
For i = 0 To 19
  Kroma::SetGlobalAlpha(0.35, *ctx2)
  Kroma::BlitImage(*top, 0, 0, #S, #S, 1.0, *ctx2)
Next
Kroma::SetGlobalAlpha(1.0, *ctx2)
BenchStop("BlitImage global alpha 0.35", 20)

Define mat.Kroma::KMatrix
Kroma::MatrixIdentity(@mat)
BenchBegin()
For i = 0 To 9
  Kroma::BlitImageTransformed(*top, @mat, 1.0, Kroma::#KROMA_FILTER_BILINEAR, *ctx2)
Next
BenchStop("BlitImageTransformed identity", 10)

Define *tile = Kroma::CloneImage(*top)
Kroma::ScaleImage(*tile, 64, 64, Kroma::#KROMA_FILTER_BILINEAR)
BenchBegin()
For i = 0 To 19
  Kroma::BlitImageTiled(*tile, 0, 0, #S, #S, 1.0, *ctx2)
Next
BenchStop("BlitImageTiled 64px source", 20)

Define srcR.Kroma::KRect
Define dstR.Kroma::KRect
Kroma::MakeRect(64, 64, 256, 256, @srcR)
Kroma::MakeRect(128, 128, 256, 256, @dstR)
BenchBegin()
For i = 0 To 19
  Kroma::BlitImageRect(*top, @srcR, @dstR, 1.0, *ctx2)
Next
BenchStop("BlitImageRect 256x256", 20)
Kroma::Finish(*ctx2)

; ----------------------------------------------------------------------------
BenchStart("blend / pixel operations")

BenchBegin()
For i = 0 To 499999
  Define px.i = i % #S
  Define py.i = (i / #S) % #S
  Kroma::BlendPixelAt(*canvasImg, px, py, Kroma::Color(255, 120, 40, 220), 200, Kroma::#KROMA_BLEND_SCREEN)
Next
BenchStop("BlendPixelAt SCREEN", 500000)

Define diff.i
BenchBegin()
For i = 0 To 49
  diff = Kroma::ImageDiff(*base, *top)
  BenchConsume(diff)
Next
BenchStop("ImageDiff 512x512", 50)

Kroma::DestroyImage(*tile)
Kroma::DestroyImage(*canvasImg)
Kroma::DestroyImage(*top)
Kroma::DestroyImage(*base)
BenchDone()
Kroma::Shutdown()
