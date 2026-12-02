; ============================================================================
;  Kroma example 06 - effects
;
;  Renders the complete effect catalogue: all 28 KROMA_EFFECT_* entries, plus
;  masked effects and effect rectangles.  Every tile is processed in-place on
;  an independent image, exactly like a photo editor would.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1260
#H = 960

Define *photo = KromaLoadAsset("photo.png")
Define *logo = KromaLoadAsset("logo.png")
If *photo = 0 Or *logo = 0
  PrintN("effects example needs photo.png and logo.png")
  End
EndIf

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(9, 12, 22))
Define *ctx = Kroma::Begin(*img)

Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(10, 13, 25))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(28, 18, 42))
Kroma::GradientSetLinear(*bg, 0, 0, #W, #H)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)

Define *titleFont = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Define *labelFont = Kroma::NewFont("Segoe UI", 12, Kroma::#KROMA_TEXT_NONE)
Define *smallFont = Kroma::NewFont("Segoe UI", 11, Kroma::#KROMA_TEXT_NONE)

Kroma::SetFont(*titleFont, *ctx)
Kroma::SetTextColor(Kroma::#KROMA_WHITE, *ctx)
Kroma::DrawString("Effects", 40, 52, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFont(*labelFont, *ctx)
Kroma::SetTextColor(Kroma::Color(150, 164, 198), *ctx)
Kroma::DrawString("The full catalogue: 28 effects, selective masks and rectangular processing regions.", 42, 96, Kroma::#KROMA_CURRENT, *ctx)

; ============================================================================
;  Effect catalogue
; ============================================================================
Dim names.s(27)
Dim effects.i(27)
Dim amounts.d(27)
Dim radii.d(27)
Dim colors.l(27)
Dim onLogo.i(27)

names(0) = "Blur"            : effects(0) = Kroma::#KROMA_EFFECT_BLUR          : amounts(0) = 0.9 : radii(0) = 4.0
names(1) = "GaussianBlur"    : effects(1) = Kroma::#KROMA_EFFECT_GAUSSIAN     : amounts(1) = 1.0 : radii(1) = 3.0
names(2) = "Grayscale"       : effects(2) = Kroma::#KROMA_EFFECT_GRAYSCALE    : amounts(2) = 1.0
names(3) = "Sepia"           : effects(3) = Kroma::#KROMA_EFFECT_SEPIA        : amounts(3) = 1.0
names(4) = "Invert"          : effects(4) = Kroma::#KROMA_EFFECT_INVERT       : amounts(4) = 1.0
names(5) = "Brightness"      : effects(5) = Kroma::#KROMA_EFFECT_BRIGHTNESS   : amounts(5) = 0.28
names(6) = "Contrast"        : effects(6) = Kroma::#KROMA_EFFECT_CONTRAST     : amounts(6) = 1.8
names(7) = "Saturation"      : effects(7) = Kroma::#KROMA_EFFECT_SATURATION   : amounts(7) = 2.0
names(8) = "HueRotate"       : effects(8) = Kroma::#KROMA_EFFECT_HUE          : amounts(8) = 100.0
names(9) = "Temperature"     : effects(9) = Kroma::#KROMA_EFFECT_TEMPERATURE  : amounts(9) = 0.55
names(10) = "Threshold"      : effects(10) = Kroma::#KROMA_EFFECT_THRESHOLD   : amounts(10) = 120.0
names(11) = "Posterize"      : effects(11) = Kroma::#KROMA_EFFECT_POSTERIZE   : amounts(11) = 4.0
names(12) = "Gamma"          : effects(12) = Kroma::#KROMA_EFFECT_GAMMA       : amounts(12) = 2.2
names(13) = "Sharpen"        : effects(13) = Kroma::#KROMA_EFFECT_SHARPEN     : amounts(13) = 1.5
names(14) = "Emboss"         : effects(14) = Kroma::#KROMA_EFFECT_EMBOSS      : amounts(14) = 1.0
names(15) = "EdgeDetect"     : effects(15) = Kroma::#KROMA_EFFECT_EDGE        : amounts(15) = 1.0
names(16) = "Pixelate"       : effects(16) = Kroma::#KROMA_EFFECT_PIXELATE    : radii(16) = 9.0
names(17) = "Noise"          : effects(17) = Kroma::#KROMA_EFFECT_NOISE       : amounts(17) = 0.18 : radii(17) = 7.0
names(18) = "Vignette"       : effects(18) = Kroma::#KROMA_EFFECT_VIGNETTE    : amounts(18) = 0.85 : radii(18) = 0.55
names(19) = "Tint"           : effects(19) = Kroma::#KROMA_EFFECT_TINT        : amounts(19) = 0.65 : colors(19) = Kroma::Color(90, 168, 255)
names(20) = "Colorize"       : effects(20) = Kroma::#KROMA_EFFECT_COLORIZE    : colors(20) = Kroma::Color(255, 120, 80)
names(21) = "Duotone"        : effects(21) = Kroma::#KROMA_EFFECT_DUOTONE     : colors(21) = Kroma::Color(60, 20, 120)
names(22) = "Glow"           : effects(22) = Kroma::#KROMA_EFFECT_GLOW        : amounts(22) = 1.0 : radii(22) = 9.0 : colors(22) = Kroma::Color(94, 242, 214) : onLogo(22) = 1
names(23) = "DropShadow"     : effects(23) = Kroma::#KROMA_EFFECT_DROPSHADOW  : amounts(23) = 0.95 : radii(23) = 4.0 : colors(23) = Kroma::Color(0, 0, 0, 190) : onLogo(23) = 1
names(24) = "Outline"        : effects(24) = Kroma::#KROMA_EFFECT_OUTLINE     : radii(24) = 3.0 : colors(24) = Kroma::Color(255, 179, 92) : onLogo(24) = 1
names(25) = "Chromatic"      : effects(25) = Kroma::#KROMA_EFFECT_CHROMATIC   : radii(25) = 4.0
names(26) = "Scanlines"      : effects(26) = Kroma::#KROMA_EFFECT_SCANLINES   : amounts(26) = 0.45 : radii(26) = 4.0
names(27) = "Halftone"       : effects(27) = Kroma::#KROMA_EFFECT_HALFTONE    : radii(27) = 6.0

Define tileW.i = 162
Define tileH.i = 104
Define cellW.i = 170
Define cellH.i = 148
Define ox.i = 40
Define oy.i = 128
Define col.i, row.i, idx.i

For idx = 0 To 27
  col = idx % 7
  row = idx / 7
  Define x.i = ox + col * cellW
  Define y.i = oy + row * cellH

  Define *tile = Kroma::NewImage(tileW, tileH, Kroma::Color(0, 0, 0, 0))
  If onLogo(idx)
    Define *tc = Kroma::Begin(*tile)
    Kroma::BlitImage(*logo, 33, 4, 96, 96, 1.0, *tc)
    Kroma::Finish(*tc)
  Else
    Define *tmp = Kroma::CloneImage(*photo)
    Kroma::ScaleImageCover(*tmp, tileW, tileH, Kroma::#KROMA_FILTER_BILINEAR)
    Define *tc2 = Kroma::Begin(*tile)
    Kroma::BlitImage(*tmp, 0, 0, tileW, tileH, 1.0, *tc2)
    Kroma::Finish(*tc2)
    Kroma::DestroyImage(*tmp)
  EndIf

  Kroma::ApplyEffect(*tile, effects(idx), amounts(idx), radii(idx), colors(idx), 0, 0)

  Kroma::SetFillColor(Kroma::Color(16, 21, 38), *ctx)
  Kroma::FillRect(x, y, tileW, tileH, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::BlitImage(*tile, x, y, tileW, tileH, 1.0, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 30), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRect(x, y, tileW, tileH, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::DestroyImage(*tile)

  Kroma::SetFont(*smallFont, *ctx)
  Kroma::SetTextColor(Kroma::Color(160, 174, 206), *ctx)
  Kroma::DrawString(names(idx), x + 2, y + tileH + 16, Kroma::#KROMA_CURRENT, *ctx)
Next

; ============================================================================
;  Selective processing: mask + rectangle
; ============================================================================
Define py.i = oy + 4 * cellH + 14
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(40, py, 1180, 188, 16, 16, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 26), *ctx)
Kroma::StrokeRoundRect(40, py, 1180, 188, 16, 16, Kroma::#KROMA_CURRENT, *ctx)

; Masked blur - only the ellipse is blurred.
Define *mimg = Kroma::CloneImage(*photo)
Kroma::ScaleImageCover(*mimg, 520, 160, Kroma::#KROMA_FILTER_BILINEAR)
Define *mask = Kroma::NewMask(520, 160, 0)
Kroma::MaskFillEllipse(*mask, 200, 80, 150, 62, 255)
Kroma::MaskBlur(*mask, 9.0)
Kroma::ApplyEffect(*mimg, Kroma::#KROMA_EFFECT_GAUSSIAN, 1.0, 7.0, 0, *mask, 0)
Kroma::BlitImage(*mimg, 60, py + 18, 520, 160, 1.0, *ctx)
Kroma::DestroyImage(*mimg)
Kroma::FreeMask(*mask)

; Rect-limited posterize.
Define *rimg = Kroma::CloneImage(*photo)
Kroma::ScaleImageCover(*rimg, 520, 160, Kroma::#KROMA_FILTER_BILINEAR)
Define limit.Kroma::KRect
limit\x = 180 : limit\y = 0 : limit\width = 340 : limit\height = 160
Kroma::ApplyEffect(*rimg, Kroma::#KROMA_EFFECT_POSTERIZE, 4.0, 0.0, 0, 0, @limit)
Kroma::BlitImage(*rimg, 620, py + 18, 520, 160, 1.0, *ctx)
Kroma::DestroyImage(*rimg)

Kroma::SetFont(*labelFont, *ctx)
Kroma::SetTextColor(Kroma::Color(196, 208, 236), *ctx)
Kroma::DrawString("Masked Gaussian blur (ellipse mask + MaskBlur)", 60, py + 192, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawString("Posterize inside KRect (right 340 px only)", 620, py + 192, Kroma::#KROMA_CURRENT, *ctx)

Kroma::DestroyImage(*logo)
Kroma::DestroyImage(*photo)
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*smallFont)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "06_effects.png")
Kroma::Shutdown()
