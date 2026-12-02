; ============================================================================
;  Kroma example 10 - compositing and blend modes
;
;  Every KROMA_BLEND_* mode shown over the same base and top layers, plus
;  ColorBlendOver, BlendPixelAt, BlitImageRect, BlitImageTransformed,
;  BlitImageTiled and per-context global alpha.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1200
#H = 1208

#TILE_W = 210
#TILE_H = 140
#COLS = 5

Procedure CLabel(text.s, x.d, y.d, color.l = $FF96A4C6, *font.Kroma::KFont = 0, *ctx.Kroma::KContext = 0)
  If *font
    Kroma::SetFont(*font, *ctx)
  EndIf
  Kroma::SetTextColor(color, *ctx)
  Kroma::SetFillColor(color, *ctx)
  Kroma::DrawString(text, x, y, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(10, 14, 26))
Define *ctx = Kroma::Begin(*img)

Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(11, 15, 28))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(26, 20, 46))
Kroma::GradientSetLinear(*bg, 0, 0, #W, #H)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)

Define *titleFont = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Define *labelFont = Kroma::NewFont("Segoe UI", 12, Kroma::#KROMA_TEXT_NONE)
Define *smallFont = Kroma::NewFont("Segoe UI", 10, Kroma::#KROMA_TEXT_NONE)
Kroma::SetFont(*titleFont, *ctx)
CLabel("Compositing", 46, 46, Kroma::#KROMA_WHITE, 0, *ctx)
Kroma::SetFont(*labelFont, *ctx)
CLabel("15 blend modes, source rectangles, transformed blits, tiling and global alpha.", 48, 96, $FF96A4C6, 0, *ctx)

; ============================================================================
;  Two reusable layers
; ============================================================================
Define *base = Kroma::NewImage(#TILE_W, #TILE_H, Kroma::#KROMA_BLACK)
Define *bc = Kroma::Begin(*base)
Define *baseGrad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*baseGrad, 0.0, Kroma::Color(64, 96, 220))
Kroma::GradientAddStop(*baseGrad, 0.45, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*baseGrad, 1.0, Kroma::Color(255, 92, 138))
Kroma::GradientSetLinear(*baseGrad, 0, 0, #TILE_W, #TILE_H)
Kroma::SetFillGradient(*baseGrad, *bc)
Kroma::FillRect(0, 0, #TILE_W, #TILE_H, Kroma::#KROMA_CURRENT, *bc)
; Dark bands give darken/overlay modes something to bite on.
Kroma::SetFillColor(Kroma::Color(10, 12, 24, 150), *bc)
Kroma::FillRect(0, 48, #TILE_W, 34, Kroma::#KROMA_CURRENT, *bc)
Kroma::FillRect(120, 0, 26, #TILE_H, Kroma::#KROMA_CURRENT, *bc)
Kroma::Finish(*bc)

Define *top = Kroma::NewImage(#TILE_W, #TILE_H, Kroma::Color(0, 0, 0, 0))
Define *tc = Kroma::Begin(*top)
Define *topGrad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_RADIAL)
Kroma::GradientAddStop(*topGrad, 0.0, Kroma::Color(255, 240, 190))
Kroma::GradientAddStop(*topGrad, 0.55, Kroma::Color(255, 150, 90))
Kroma::GradientAddStop(*topGrad, 1.0, Kroma::Color(120, 60, 160, 0))
Kroma::GradientSetRadial(*topGrad, 135, 60, 110, 0, 0)
Kroma::SetFillGradient(*topGrad, *tc)
Kroma::FillCircle(135, 60, 66, Kroma::#KROMA_CURRENT, *tc)
Kroma::SetFillColor(Kroma::Color(255, 255, 255, 110), *tc)
Kroma::FillCircle(78, 44, 24, Kroma::#KROMA_CURRENT, *tc)
Kroma::SetFillColor(Kroma::Color(30, 60, 120, 200), *tc)
Kroma::FillRoundRect(18, 92, 120, 32, 14, 14, Kroma::#KROMA_CURRENT, *tc)
Kroma::Finish(*tc)

; ============================================================================
;  Blend mode grid
; ============================================================================
Dim modes.i(14)
modes(0) = Kroma::#KROMA_BLEND_NORMAL
modes(1) = Kroma::#KROMA_BLEND_ADD
modes(2) = Kroma::#KROMA_BLEND_SUBTRACT
modes(3) = Kroma::#KROMA_BLEND_MULTIPLY
modes(4) = Kroma::#KROMA_BLEND_SCREEN
modes(5) = Kroma::#KROMA_BLEND_OVERLAY
modes(6) = Kroma::#KROMA_BLEND_DARKEN
modes(7) = Kroma::#KROMA_BLEND_LIGHTEN
modes(8) = Kroma::#KROMA_BLEND_COLOR_DODGE
modes(9) = Kroma::#KROMA_BLEND_COLOR_BURN
modes(10) = Kroma::#KROMA_BLEND_HARD_LIGHT
modes(11) = Kroma::#KROMA_BLEND_SOFT_LIGHT
modes(12) = Kroma::#KROMA_BLEND_DIFFERENCE
modes(13) = Kroma::#KROMA_BLEND_EXCLUSION
modes(14) = Kroma::#KROMA_BLEND_REPLACE

Dim names.s(14)
names(0) = "NORMAL"
names(1) = "ADD"
names(2) = "SUBTRACT"
names(3) = "MULTIPLY"
names(4) = "SCREEN"
names(5) = "OVERLAY"
names(6) = "DARKEN"
names(7) = "LIGHTEN"
names(8) = "COLOR_DODGE"
names(9) = "COLOR_BURN"
names(10) = "HARD_LIGHT"
names(11) = "SOFT_LIGHT"
names(12) = "DIFFERENCE"
names(13) = "EXCLUSION"
names(14) = "REPLACE"

Define i.i, col.i, row.i, tx.d, ty.d
Define gapX.d = 14
Define gapY.d = 46
Define ox.d = 46
Define oy.d = 138

For i = 0 To 14
  col = i % #COLS
  row = i / #COLS
  tx = ox + col * (#TILE_W + gapX)
  ty = oy + row * (#TILE_H + gapY)

  Kroma::BlitImage(*base, tx, ty, #TILE_W, #TILE_H, 1.0, *ctx)
  Kroma::SetBlendMode(modes(i), *ctx)
  Kroma::BlitImage(*top, tx, ty, #TILE_W, #TILE_H, 1.0, *ctx)
  Kroma::SetBlendMode(Kroma::#KROMA_BLEND_NORMAL, *ctx)

  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 30), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRect(tx, ty, #TILE_W, #TILE_H, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFont(*smallFont, *ctx)
  CLabel("KROMA_BLEND_" + names(i), tx + 1, ty + #TILE_H + 8, Kroma::Color(150, 164, 198), 0, *ctx)
Next

; ============================================================================
;  Global alpha, cropped blits and tiled fills
; ============================================================================
Define py.d = 694
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(46, py, 350, 292, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(46, py, 350, 292, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFont(*smallFont, *ctx)
CLabel("SetGlobalAlpha + BlitImage", 66, py + 20, Kroma::Color(120, 136, 172), 0, *ctx)

Define *small = Kroma::CloneImage(*top)
Kroma::ScaleImageCover(*small, 140, 92, Kroma::#KROMA_FILTER_BILINEAR)
Define g.i
Dim alphas.d(3)
alphas(0) = 0.25 : alphas(1) = 0.5 : alphas(2) = 0.75 : alphas(3) = 1.0
For g = 0 To 3
  Define gi.i = g % 2
  Define gj.i = g / 2
  Kroma::SetGlobalAlpha(alphas(g), *ctx)
  Kroma::BlitImage(*small, 66 + gi * 158, py + 48 + gj * 108, 140, 92, 1.0, *ctx)
  CLabel(Str(Int(alphas(g) * 100)) + "%", 66 + gi * 158, py + 48 + gj * 108 + 96, Kroma::Color(120, 136, 172), 0, *ctx)
Next
Kroma::SetGlobalAlpha(1.0, *ctx)
Kroma::DestroyImage(*small)

; BlitImageRect: crop a region.
Define *photo = KromaLoadAsset("photo.png")
If *photo
  Define srcR.Kroma::KRect
  Define dstR.Kroma::KRect
  Kroma::MakeRect(120, 80, 260, 200, @srcR)
  Kroma::MakeRect(440, py + 48, 310, 220, @dstR)
  Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
  Kroma::FillRoundRect(420, py, 350, 292, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
  Kroma::StrokeRoundRect(420, py, 350, 292, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFont(*smallFont, *ctx)
  CLabel("BlitImageRect + opacity 0.7", 440, py + 20, Kroma::Color(120, 136, 172), 0, *ctx)
  Kroma::BlitImageRect(*photo, @srcR, @dstR, 0.7, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 40), *ctx)
  Kroma::StrokeRect(440, py + 48, 310, 220, Kroma::#KROMA_CURRENT, *ctx)
EndIf

; Tiled texture brush with SCREEN blend and global alpha.
Define *tiles = KromaLoadAsset("tiles.png")
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(796, py, 350, 292, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(796, py, 350, 292, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFont(*smallFont, *ctx)
CLabel("BlitImageTiled", 816, py + 20, Kroma::Color(120, 136, 172), 0, *ctx)
If *tiles
  Define tileImg = Kroma::CloneImage(*tiles)
  Kroma::ScaleImageCover(tileImg, 48, 48, Kroma::#KROMA_FILTER_BILINEAR)
  Kroma::SetGlobalAlpha(0.6, *ctx)
  Kroma::SetBlendMode(Kroma::#KROMA_BLEND_SCREEN, *ctx)
  Kroma::BlitImageTiled(tileImg, 816, py + 48, 310, 170, 1.0, *ctx)
  Kroma::SetBlendMode(Kroma::#KROMA_BLEND_NORMAL, *ctx)
  Kroma::SetGlobalAlpha(1.0, *ctx)
  Kroma::DestroyImage(tileImg)
EndIf
Kroma::SetFont(*smallFont, *ctx)
CLabel("SCREEN blend, global alpha 0.6", 816, py + 228, Kroma::Color(120, 136, 172), 0, *ctx)
CLabel("48 x 48 source tiled across 310 x 170", 816, py + 248, Kroma::Color(120, 136, 172), 0, *ctx)

; ============================================================================
;  Transformed blit, BlendPixelAt and ColorBlendOver
; ============================================================================
Define sy.d = 1002
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(46, sy, 1106, 160, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(46, sy, 1106, 160, 18, 18, Kroma::#KROMA_CURRENT, *ctx)

; Rotate and scale a small crop with a matrix.
Define mat.Kroma::KMatrix
Kroma::MakeMatrix(0.72, 0.28, -0.28, 0.72, 92, sy + 58, @mat)
If *photo
  Define *crop = Kroma::CloneImage(*photo)
  Kroma::ScaleImageCover(*crop, 92, 92, Kroma::#KROMA_FILTER_BICUBIC)
  Kroma::BlitImageTransformed(*crop, @mat, 1.0, Kroma::#KROMA_FILTER_BICUBIC, *ctx)
EndIf
Kroma::SetFont(*smallFont, *ctx)
CLabel("BlitImageTransformed", 66, sy + 132, Kroma::Color(120, 136, 172), 0, *ctx)

; A gradient strip blended pixel by pixel.
Define *pix = Kroma::NewImage(300, 30, Kroma::#KROMA_BLACK)
Define *pc = Kroma::Begin(*pix)
Kroma::SetFillColor(Kroma::Color(40, 60, 120), *pc)
Kroma::FillRect(0, 0, 300, 30, Kroma::#KROMA_CURRENT, *pc)
Kroma::Finish(*pc)
Define px.i
For px = 0 To 299
  Kroma::BlendPixelAt(*pix, px, 15, Kroma::Color(255, 80 + px % 120, 60), 190, Kroma::#KROMA_BLEND_SCREEN)
Next
Kroma::BlitImage(*pix, 300, sy + 58, 300, 30, 1.0, *ctx)
CLabel("BlendPixelAt (300 per-pixel SCREEN blends)", 300, sy + 96, Kroma::Color(120, 136, 172), 0, *ctx)

; ColorBlendOver swatch pairs: bottom, top and the result.
Define a.l, b.l, r.l, s.i
Dim palA.l(4)
Dim palB.l(4)
palA(0) = Kroma::Color(64, 96, 220)  : palB(0) = Kroma::Color(255, 150, 90)
palA(1) = Kroma::Color(94, 242, 214) : palB(1) = Kroma::Color(255, 92, 138)
palA(2) = Kroma::Color(255, 236, 180): palB(2) = Kroma::Color(30, 60, 120)
palA(3) = Kroma::Color(120, 60, 160) : palB(3) = Kroma::Color(255, 255, 255)
palA(4) = Kroma::Color(20, 24, 40)   : palB(4) = Kroma::Color(200, 220, 255)
For s = 0 To 4
  a = palA(s) : b = palB(s)
  r = Kroma::ColorBlendOver(a, b)
  Kroma::SetFillColor(a, *ctx)
  Kroma::FillRect(660 + s * 88, sy + 46, 34, 34, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(b, *ctx)
  Kroma::FillRect(660 + s * 88 + 14, sy + 60, 34, 34, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(r, *ctx)
  Kroma::FillRect(660 + s * 88 + 7, sy + 98, 34, 34, Kroma::#KROMA_CURRENT, *ctx)
Next
CLabel("ColorBlendOver(bottom, top)", 660, sy + 136, Kroma::Color(120, 136, 172), 0, *ctx)

Kroma::DestroyImage(*pix)
If *tiles : Kroma::DestroyImage(*tiles) : EndIf
If *crop : Kroma::DestroyImage(*crop) : EndIf
If *photo : Kroma::DestroyImage(*photo) : EndIf
Kroma::FreeGradient(*topGrad)
Kroma::FreeGradient(*baseGrad)
Kroma::DestroyImage(*top)
Kroma::DestroyImage(*base)
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*smallFont)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "10_blend.png")
Kroma::Shutdown()
