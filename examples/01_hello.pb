; ============================================================================
;  Kroma example 01 - Hello, Kroma
;
;  The smallest complete program: create an image, open a context, paint a
;  gradient background, a frosted card and text, then write a PNG.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit

OpenConsole()

Define *img = Kroma::NewImage(960, 540, Kroma::#KROMA_BLACK)
If *img = 0
  PrintN("Could not create the image: " + Kroma::LastErrorText())
  End
EndIf

Define *ctx = Kroma::Begin(*img)
If *ctx = 0
  PrintN("Could not create the context: " + Kroma::LastErrorText())
  End
EndIf

; --- Background -------------------------------------------------------------
Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(12, 16, 32))
Kroma::GradientAddStop(*bg, 0.55, Kroma::Color(22, 30, 58))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(38, 24, 66))
Kroma::GradientSetLinear(*bg, 0, 0, 960, 540)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, 960, 540, Kroma::#KROMA_CURRENT, *ctx)

; Coloured glow behind the card.
Define *glow = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_RADIAL)
Kroma::GradientAddStop(*glow, 0.0, Kroma::Color(90, 168, 255, 120))
Kroma::GradientAddStop(*glow, 1.0, Kroma::Color(90, 168, 255, 0))
Kroma::GradientSetRadial(*glow, 690, 250, 300)
Kroma::SetFillGradient(*glow, *ctx)
Kroma::FillCircle(690, 250, 300, Kroma::#KROMA_CURRENT, *ctx)

; --- Card -------------------------------------------------------------------
Kroma::FillShadowRect(166, 126, 628, 288, 28, 26, 0, 16, Kroma::Color(0, 0, 0, 130), *ctx)
Kroma::SetFillColor(Kroma::Color(255, 255, 255, 22), *ctx)
Kroma::FillRoundRect(160, 120, 628, 288, 28, 28, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 46), *ctx)
Kroma::SetStrokeWidth(1.5, *ctx)
Kroma::StrokeRoundRect(160, 120, 628, 288, 28, 28, Kroma::#KROMA_CURRENT, *ctx)

; Logo mark.
Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::FillRoundRect(204, 164, 34, 132, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::FillTriangle(238, 230, 314, 166, 314, 206, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(176, 107, 255), *ctx)
Kroma::FillTriangle(238, 230, 314, 254, 314, 294, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::FillCircle(318, 174, 15, Kroma::#KROMA_CURRENT, *ctx)

; --- Text -------------------------------------------------------------------
Define *titleFont = Kroma::NewFont("Georgia", 46, Kroma::#KROMA_TEXT_BOLD)
Define *bodyFont = Kroma::NewFont("Segoe UI", 17, Kroma::#KROMA_TEXT_NONE)
Define *captionFont = Kroma::NewFont("Consolas", 13, Kroma::#KROMA_TEXT_NONE)

Kroma::SetFont(*titleFont, *ctx)
Kroma::SetFillColor(Kroma::#KROMA_WHITE, *ctx)
Kroma::SetTextColor(Kroma::#KROMA_WHITE, *ctx)
Kroma::DrawString("Hello, Kroma", 356, 182, Kroma::#KROMA_CURRENT, *ctx)

Kroma::SetFont(*bodyFont, *ctx)
Kroma::SetFillColor(Kroma::Color(196, 208, 236), *ctx)
Kroma::SetTextColor(Kroma::Color(196, 208, 236), *ctx)
Kroma::DrawString("A modern 2D graphics framework for PureBasic.", 358, 250, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawString("Images, paths, gradients, masks, text, effects and SVG -", 358, 280, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawString("with pixel-perfect control over every result.", 358, 304, Kroma::#KROMA_CURRENT, *ctx)

Kroma::SetFont(*captionFont, *ctx)
Kroma::SetTextColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::DrawString("KROMA  /  v" + Kroma::Version(), 358, 350, Kroma::#KROMA_CURRENT, *ctx)

Kroma::SetFont(*bodyFont, *ctx)
Kroma::SetTextColor(Kroma::Color(140, 154, 186), *ctx)
Kroma::DrawString("Pure software rasterizer  -  no external dependencies  -  MIT license", 204, 442, Kroma::#KROMA_CURRENT, *ctx)

; --- Done -------------------------------------------------------------------
Kroma::FreeGradient(*glow)
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*captionFont)
Kroma::DestroyFont(*bodyFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "01_hello.png")
Kroma::Shutdown()
