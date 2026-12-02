; ============================================================================
;  Kroma example 04 - colors, gradients and paints
;
;  Demonstrates the color helpers, all four gradient types, spread modes,
;  gradient opacity, fill/stroke gradients, texture paints and global alpha.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1200
#H = 880

Procedure Glabel(text.s, x.d, y.d, color.l = $FF96A4C6)
  Kroma::SetTextColor(color)
  Kroma::SetFillColor(color)
  Kroma::DrawString(text, x, y)
EndProcedure

Procedure.i MakeLinear(nearColor.l, farColor.l)
  Protected *g = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(*g, 0.0, nearColor)
  Kroma::GradientAddStop(*g, 1.0, farColor)
  Kroma::GradientSetLinear(*g, 0, 0, 1, 0)
  ProcedureReturn *g
EndProcedure

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(11, 15, 28))
Define *ctx = Kroma::Begin(*img)
Define *bg = MakeLinear(Kroma::Color(12, 16, 32), Kroma::Color(26, 20, 48))
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)

Define *titleFont = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Define *labelFont = Kroma::NewFont("Segoe UI", 14, Kroma::#KROMA_TEXT_NONE)
Kroma::SetFont(*titleFont, *ctx)
Glabel("Colors and paints", 56, 60, Kroma::#KROMA_WHITE)
Kroma::SetFont(*labelFont, *ctx)
Glabel("Color algebra, four gradient types, spread modes and texture brushes.", 58, 110)

; ============================================================================
;  Color algebra strip
; ============================================================================
Define base.l = Kroma::ColorHex("#5aa8ff")
Define cols.i
Dim swatches.l(9)
swatches(0) = base
swatches(1) = Kroma::ColorWithAlpha(base, 120)
swatches(2) = Kroma::ColorLerp(base, Kroma::#KROMA_RED, 0.5)
swatches(3) = Kroma::ColorMultiply(base, 0.6)
swatches(4) = Kroma::ColorLighten(base, 0.25)
swatches(5) = Kroma::ColorDarken(base, 0.25)
swatches(6) = Kroma::ColorSaturate(base, 0.4)
swatches(7) = Kroma::ColorDesaturate(base, 0.6)
swatches(8) = Kroma::ColorGrayscale(base)
swatches(9) = Kroma::ColorBlendOver(Kroma::Color(20, 30, 50), Kroma::Color(255, 120, 80, 180))

For cols = 0 To 9
  Kroma::SetFillColor(swatches(cols), *ctx)
  Kroma::FillRoundRect(56 + cols * 108, 140, 92, 46, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
Next

Define hsl.Kroma::KColorHSL
Kroma::ColorToHSL(base, @hsl)
Define fromHsl.l = Kroma::ColorFromHSL(hsl\h, hsl\s, hsl\l, 255)
Glabel("ColorHex / WithAlpha / Lerp / Multiply / Lighten / Darken / Saturate / Desaturate / Grayscale / BlendOver", 56, 214)
Glabel("HSL round-trip: h=" + StrD(hsl\h, 1) + " s=" + StrD(hsl\s, 2) + " l=" + StrD(hsl\l, 2) + "  ->  #" + RSet(Right(Hex(fromHsl & $FFFFFF), 6), 6, "0"), 56, 234)
Glabel("Luminance(ColorHex(#5aa8ff)) = " + StrD(Kroma::ColorLuminance(base), 3) + "   ColorEqual round-trip = " + Str(Kroma::ColorEqual(base, fromHsl)), 56, 254)

; ============================================================================
;  Four gradient types
; ============================================================================
Define *lin = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*lin, 0.0, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*lin, 0.45, Kroma::Color(90, 168, 255))
Kroma::GradientAddStop(*lin, 1.0, Kroma::Color(176, 107, 255))
Kroma::GradientSetLinear(*lin, 0, 0, 260, 0)
Kroma::SetFillGradient(*lin, *ctx)
Kroma::FillRoundRect(56, 300, 260, 130, 18, 18, Kroma::#KROMA_CURRENT, *ctx)

Define *rad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_RADIAL)
Kroma::GradientAddStop(*rad, 0.0, Kroma::Color(255, 236, 180))
Kroma::GradientAddStop(*rad, 0.4, Kroma::Color(255, 140, 92))
Kroma::GradientAddStop(*rad, 1.0, Kroma::Color(80, 20, 60))
Kroma::GradientSetRadial(*rad, 120, 65, 110, 90, 40)
Kroma::SetFillGradient(*rad, *ctx)
Kroma::FillRoundRect(336, 300, 260, 130, 18, 18, Kroma::#KROMA_CURRENT, *ctx)

Define *sweep = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_SWEEP)
Kroma::GradientAddStop(*sweep, 0.0, Kroma::Color(255, 92, 138))
Kroma::GradientAddStop(*sweep, 0.33, Kroma::Color(255, 236, 180))
Kroma::GradientAddStop(*sweep, 0.66, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*sweep, 1.0, Kroma::Color(255, 92, 138))
Kroma::GradientSetSweep(*sweep, 130, 65, 0.0)
Kroma::SetFillGradient(*sweep, *ctx)
Kroma::FillRoundRect(616, 300, 260, 130, 18, 18, Kroma::#KROMA_CURRENT, *ctx)

Define *diamond = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_DIAMOND)
Kroma::GradientAddStop(*diamond, 0.0, Kroma::Color(255, 255, 255))
Kroma::GradientAddStop(*diamond, 0.5, Kroma::Color(90, 168, 255))
Kroma::GradientAddStop(*diamond, 1.0, Kroma::Color(18, 22, 38))
Kroma::GradientSetDiamond(*diamond, 130, 65, 120)
Kroma::SetFillGradient(*diamond, *ctx)
Kroma::FillRoundRect(896, 300, 260, 130, 18, 18, Kroma::#KROMA_CURRENT, *ctx)

Glabel("Linear", 56, 452)
Glabel("Radial (with focus)", 336, 452)
Glabel("Sweep", 616, 452)
Glabel("Diamond", 896, 452)
Glabel("GradientStopCount(linear) = " + Str(Kroma::GradientStopCount(*lin)), 56, 474)

; ============================================================================
;  Spread modes and opacity
; ============================================================================
Define *spread = Kroma::CloneGradient(*lin)
Kroma::GradientClearStops(*spread)
Kroma::GradientAddStop(*spread, 0.0, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*spread, 0.5, Kroma::Color(90, 168, 255))
Kroma::GradientSetLinear(*spread, 0, 0, 50, 0)
Define spreadX.i, mode.i
Dim modes.i(2)
modes(0) = Kroma::#KROMA_SPREAD_PAD
modes(1) = Kroma::#KROMA_SPREAD_REPEAT
modes(2) = Kroma::#KROMA_SPREAD_REFLECT
For mode = 0 To 2
  spreadX = 56 + mode * 380
  Kroma::GradientSetSpread(*spread, modes(mode))
  Kroma::SetFillGradient(*spread, *ctx)
  Kroma::FillRoundRect(spreadX, 510, 360, 70, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
Next
Glabel("Spread: pad / repeat / reflect", 56, 600)

Kroma::GradientSetOpacity(*spread, 0.45)
Kroma::GradientSetSpread(*spread, Kroma::#KROMA_SPREAD_REFLECT)
Kroma::SetFillGradient(*spread, *ctx)
Kroma::FillRoundRect(56, 626, 780, 60, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetGlobalAlpha(0.35, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 236, 180), *ctx)
Kroma::FillRoundRect(640, 626, 500, 60, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetGlobalAlpha(1.0, *ctx)
Glabel("GradientSetOpacity(0.45)  +  GlobalAlpha(0.35) overlay", 56, 706)
Glabel("GetGlobalAlpha() = " + StrD(Kroma::GetGlobalAlpha(), 2), 56, 726)

; ============================================================================
;  Texture paints
; ============================================================================
Define *tex = KromaLoadAsset("tiles.png")
If *tex
  Kroma::SetFillTexture(*tex, 0, *ctx)
  Kroma::FillRoundRect(880, 500, 264, 120, 20, 20, Kroma::#KROMA_CURRENT, *ctx)
  Define *texPath = Kroma::NewPath()
  Kroma::PathAddCircle(*texPath, 1012, 700, 62)
  Kroma::SetFillTexture(*tex, 0, *ctx)
  Kroma::FillShape(*texPath, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeTexture(*tex, 0, *ctx)
  Kroma::SetStrokeWidth(6.0, *ctx)
  Kroma::StrokeShape(*texPath, Kroma::#KROMA_CURRENT, 6.0, *ctx)
  Kroma::FreePath(*texPath)
  Glabel("SetFillTexture / SetStrokeTexture", 880, 780)
  Kroma::DestroyImage(*tex)
Else
  Glabel("assets/content/tiles.png missing", 880, 780)
EndIf

; Gradient stroke.
Kroma::SetStrokeGradient(*sweep, *ctx)
Kroma::SetStrokeWidth(5.0, *ctx)
Kroma::StrokeRoundRect(56, 760, 360, 70, 16, 16, Kroma::#KROMA_CURRENT, *ctx)
Glabel("SetStrokeGradient", 56, 852)

; Random color usage (deterministic demonstration only).
Define rnd.l = Kroma::ColorRandom()
Kroma::SetFillColor(rnd, *ctx)
Kroma::FillCircle(470, 795, 28, Kroma::#KROMA_CURRENT, *ctx)
Glabel("ColorRandom()", 510, 802)

Kroma::FreeGradient(*spread)
Kroma::FreeGradient(*diamond)
Kroma::FreeGradient(*sweep)
Kroma::FreeGradient(*rad)
Kroma::FreeGradient(*lin)
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "04_paints.png")
Kroma::Shutdown()
