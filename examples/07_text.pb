; ============================================================================
;  Kroma example 07 - typography
;
;  Font construction and flags, metrics, alignment boxes, rotated labels,
;  text on a path and FillString with a gradient paint.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1220
#H = 980

Procedure TCol(color.l)
  Kroma::SetTextColor(color)
  Kroma::SetFillColor(color)
EndProcedure

Procedure Txt(text.s, x.d, y.d, color.l = $FF96A4C6)
  TCol(color)
  Kroma::DrawString(text, x, y)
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
Define *tinyFont = Kroma::NewFont("Segoe UI", 10, Kroma::#KROMA_TEXT_NONE)

Kroma::SetFont(*titleFont, *ctx)
Txt("Typography", 46, 46, Kroma::#KROMA_WHITE)
Kroma::SetFont(*labelFont, *ctx)
Txt("Fonts, flags, metrics, alignment, rotation and text along any Kroma path.", 48, 96)

; ============================================================================
;  Font flags
; ============================================================================
Define panelY.d = 138
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(46, panelY, 600, 300, 16, 16, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(46, panelY, 600, 300, 16, 16, Kroma::#KROMA_CURRENT, *ctx)

Define *fRegular = Kroma::NewFont("Segoe UI", 26, Kroma::#KROMA_TEXT_NONE)
Define *fBold = Kroma::NewFont("Segoe UI", 26, Kroma::#KROMA_TEXT_BOLD)
Define *fItalic = Kroma::NewFont("Segoe UI", 26, Kroma::#KROMA_TEXT_ITALIC)
Define *fUnder = Kroma::NewFont("Segoe UI", 26, Kroma::#KROMA_TEXT_UNDERLINE)
Define *fStrike = Kroma::NewFont("Segoe UI", 26, Kroma::#KROMA_TEXT_STRIKE)
Define *fHQ = Kroma::NewFont("Georgia", 26, Kroma::#KROMA_TEXT_BOLD | Kroma::#KROMA_TEXT_ITALIC | Kroma::#KROMA_TEXT_HQ)

Kroma::SetFont(*tinyFont, *ctx)
Txt("KROMA_TEXT_NONE / BOLD / ITALIC / UNDERLINE / STRIKE / HQ", 70, panelY + 28, Kroma::Color(120, 136, 172))
Kroma::SetFont(*fRegular, *ctx) : Txt("Regular text", 70, panelY + 56, Kroma::Color(220, 230, 250))
Kroma::SetFont(*fBold, *ctx)    : Txt("Bold text", 70, panelY + 96, Kroma::Color(220, 230, 250))
Kroma::SetFont(*fItalic, *ctx)  : Txt("Italic text", 70, panelY + 136, Kroma::Color(220, 230, 250))
Kroma::SetFont(*fUnder, *ctx)   : Txt("Underline text", 70, panelY + 176, Kroma::Color(220, 230, 250))
Kroma::SetFont(*fStrike, *ctx)  : Txt("Strike text", 70, panelY + 216, Kroma::Color(220, 230, 250))
Kroma::SetFont(*fHQ, *ctx)      : Txt("High quality serif", 70, panelY + 258, Kroma::Color(94, 242, 214))

; ============================================================================
;  Metrics
; ============================================================================
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(666, panelY, 508, 300, 16, 16, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(666, panelY, 508, 300, 16, 16, Kroma::#KROMA_CURRENT, *ctx)

Define info.Kroma::KFontInfo
Kroma::FontInfo(*fRegular, @info)
Define sample.s = "Measure this sentence"
Define measureSize.Kroma::KSize
Kroma::MeasureText(sample, @measureSize, *fRegular)
Define sw.d = Kroma::MeasureTextWidth(sample, *fRegular)
Define sh.d = Kroma::MeasureTextHeight(sample, *fRegular)
Define asc.d = Kroma::TextAscent(*fRegular)
Define desc.d = Kroma::TextDescent(*fRegular)

Kroma::SetFont(*tinyFont, *ctx)
Txt("FontInfo: " + info\name + " " + StrD(info\size, 0) + " px, flags " + Str(info\flags), 690, panelY + 26, Kroma::Color(120, 136, 172))
Txt("ascent " + StrD(info\ascent, 2) + "   descent " + StrD(info\descent, 2) + "   lineHeight " + StrD(info\lineHeight, 2), 690, panelY + 48, Kroma::Color(160, 176, 208))
Txt("MeasureTextWidth = " + StrD(sw, 2) + " px", 690, panelY + 82, Kroma::Color(196, 208, 236))
Txt("MeasureTextHeight = " + StrD(sh, 2) + " px", 690, panelY + 104, Kroma::Color(196, 208, 236))
Txt("MeasureText = " + StrD(measureSize\width, 2) + " x " + StrD(measureSize\height, 2), 690, panelY + 126, Kroma::Color(196, 208, 236))
Txt("TextAscent = " + StrD(asc, 2) + "   TextDescent = " + StrD(desc, 2), 690, panelY + 148, Kroma::Color(196, 208, 236))

Kroma::SetFont(*fRegular, *ctx)
Txt(sample, 690, panelY + 190, Kroma::Color(255, 236, 180))
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::StrokeRect(690, panelY + 190, sw, sh, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFont(*tinyFont, *ctx)
Txt("Exact bounds from MeasureTextWidth / MeasureTextHeight.", 690, panelY + 246, Kroma::Color(120, 136, 172))

; ============================================================================
;  Rotated text
; ============================================================================
Define rotY.d = 480
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(46, rotY, 600, 240, 16, 16, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(46, rotY, 600, 240, 16, 16, Kroma::#KROMA_CURRENT, *ctx)

Kroma::SetFont(*tinyFont, *ctx)
Txt("DrawStringRotated", 70, rotY + 24, Kroma::Color(120, 136, 172))
Define *rotFont = Kroma::NewFont("Segoe UI", 20, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*rotFont, *ctx)
Kroma::SetTextColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::DrawStringRotated("Rotate", 120, rotY + 130, 0.0, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawStringRotated("Rotate", 320, rotY + 130, 20.0, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawStringRotated("Rotate", 520, rotY + 130, 40.0, Kroma::#KROMA_CURRENT, *ctx)

; A single rotated word plus a tick mark shows the pivot.
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::DrawLine(110, rotY + 192, 590, rotY + 192, Kroma::#KROMA_CURRENT, 1.0, *ctx)
Kroma::SetFont(*tinyFont, *ctx)
Txt("0 / 20 / 40 degrees ->", 430, rotY + 200, Kroma::Color(120, 136, 172))

; ============================================================================
;  Alignment boxes
; ============================================================================
Define boxY.d = 480
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(666, boxY, 508, 240, 16, 16, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(666, boxY, 508, 240, 16, 16, Kroma::#KROMA_CURRENT, *ctx)

Kroma::SetFont(*tinyFont, *ctx)
Txt("DrawStringBox: left / center / right + top / middle / bottom", 690, boxY + 24, Kroma::Color(120, 136, 172))

Procedure AlignBox(x.d, y.d, w.d, h.d, align.i, valign.i, caption.s, *font.Kroma::KFont, *ctx.Kroma::KContext)
  Define r.Kroma::KRect
  r\x = x : r\y = y : r\width = w : r\height = h
  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 14), *ctx)
  Kroma::FillRect(x, y, w, h, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(90, 168, 255, 90), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRect(x, y, w, h, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFont(*font, *ctx)
  Kroma::SetTextColor(Kroma::Color(220, 230, 250), *ctx)
  Kroma::DrawStringBox(caption, @r, align, valign, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

AlignBox(692, boxY + 54, 210, 58, Kroma::#KROMA_ALIGN_LEFT, Kroma::#KROMA_VALIGN_TOP, "top left", *labelFont, *ctx)
AlignBox(918, boxY + 54, 232, 58, Kroma::#KROMA_ALIGN_CENTER, Kroma::#KROMA_VALIGN_MIDDLE, "middle center", *labelFont, *ctx)
AlignBox(692, boxY + 128, 210, 58, Kroma::#KROMA_ALIGN_RIGHT, Kroma::#KROMA_VALIGN_BOTTOM, "bottom right", *labelFont, *ctx)
AlignBox(918, boxY + 128, 232, 58, Kroma::#KROMA_ALIGN_CENTER, Kroma::#KROMA_VALIGN_TOP, "top center", *labelFont, *ctx)

; ============================================================================
;  Text on a path
; ============================================================================
Define *wave = Kroma::NewPath()
Kroma::PathMoveTo(*wave, 80, 878)
Kroma::PathCubicTo(*wave, 300, 888, 410, 822, 600, 846)
Kroma::PathCubicTo(*wave, 790, 870, 930, 806, 1130, 838)

Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 34), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::StrokeShape(*wave, Kroma::#KROMA_CURRENT, 1.0, *ctx)

Kroma::SetFont(*fBold, *ctx)
Kroma::SetTextColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::DrawStringOnPath("TEXT ON A KROMA PATH", *wave, 10.0, Kroma::#KROMA_CURRENT, *ctx)

Kroma::SetFont(*tinyFont, *ctx)
Txt("DrawStringOnPath", 70, 912, Kroma::Color(120, 136, 172))
Txt("PathTotalLength = " + StrD(Kroma::PathTotalLength(*wave), 1) + " px", 70, 930, Kroma::Color(120, 136, 172))

; ============================================================================
;  FillString with a gradient
; ============================================================================
Define *fillGrad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*fillGrad, 0.0, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*fillGrad, 0.5, Kroma::Color(90, 168, 255))
Kroma::GradientAddStop(*fillGrad, 1.0, Kroma::Color(255, 92, 138))
Kroma::GradientSetLinear(*fillGrad, 760, 0, 1110, 0)
Kroma::SetFillGradient(*fillGrad, *ctx)
Define *fillFont = Kroma::NewFont("Georgia", 58, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*fillFont, *ctx)
Kroma::FillString("FILL", 800, 846, *ctx)
Kroma::SetFont(*tinyFont, *ctx)
Txt("FillString uses the current fill paint", 800, 918, Kroma::Color(120, 136, 172))

Kroma::DestroyFont(*fillFont)
Kroma::DestroyFont(*rotFont)
Kroma::FreeGradient(*fillGrad)
Kroma::FreePath(*wave)
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*fHQ)
Kroma::DestroyFont(*fStrike)
Kroma::DestroyFont(*fUnder)
Kroma::DestroyFont(*fItalic)
Kroma::DestroyFont(*fBold)
Kroma::DestroyFont(*fRegular)
Kroma::DestroyFont(*tinyFont)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "07_text.png")
Kroma::Shutdown()
