; ============================================================================
;  Kroma example 12 - analytics dashboard
;
;  A complete GUI-style composition: gradients, rounded cards, soft shadows,
;  icons, sparklines, a smooth area chart, a donut, progress bars, badges,
;  avatars and a data table - all one Kroma surface.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1240
#H = 900

Procedure DLabel(text.s, x.d, y.d, color.l, *font.Kroma::KFont, *ctx.Kroma::KContext)
  Kroma::SetFont(*font, *ctx)
  Kroma::SetTextColor(color, *ctx)
  Kroma::DrawString(text, x, y, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

Procedure Card(x.d, y.d, w.d, h.d, *ctx.Kroma::KContext)
  ; A one-pixel offset dark plate gives the cards a soft depth cue.
  Kroma::SetFillColor(Kroma::Color(3, 5, 12, 120), *ctx)
  Kroma::FillRoundRect(x + 2, y + 4, w, h, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(20, 25, 43), *ctx)
  Kroma::FillRoundRect(x, y, w, h, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 22), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRoundRect(x, y, w, h, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

Procedure Pill(text.s, x.d, y.d, w.d, fill.l, fg.l, *font.Kroma::KFont, *ctx.Kroma::KContext)
  Kroma::SetFillColor(fill, *ctx)
  Kroma::FillRoundRect(x, y, w, 24, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFont(*font, *ctx)
  Kroma::SetTextColor(fg, *ctx)
  Kroma::DrawString(text, x + 10, y + 4, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

; Builds a smooth line path through the supplied points.
Procedure.i BuildSmoothPath(x.d, y.d, w.d, h.d, Array vals.d(1), count.i)
  Protected *p = Kroma::NewPath()
  Protected i.i
  Protected stepX.d = w / (count - 1)
  Protected minV.d = 1.0e9, maxV.d = -1.0e9
  For i = 0 To count - 1
    If vals(i) < minV : minV = vals(i) : EndIf
    If vals(i) > maxV : maxV = vals(i) : EndIf
  Next
  If maxV - minV < 0.0001
    maxV = minV + 1.0
  EndIf
  Define prevX.d = x
  Define prevY.d = y + h - (vals(0) - minV) / (maxV - minV) * h
  Kroma::PathMoveTo(*p, prevX, prevY)
  For i = 1 To count - 1
    Define px.d = x + i * stepX
    Define py.d = y + h - (vals(i) - minV) / (maxV - minV) * h
    Define cx1.d = prevX + stepX / 3.0
    Define cx2.d = px - stepX / 3.0
    Kroma::PathCubicTo(*p, cx1, prevY, cx2, py, px, py)
    prevX = px
    prevY = py
  Next
  ProcedureReturn *p
EndProcedure

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(9, 12, 23))
Define *ctx = Kroma::Begin(*img)

Define *titleFont = Kroma::NewFont("Georgia", 26, Kroma::#KROMA_TEXT_BOLD)
Define *h1 = Kroma::NewFont("Segoe UI", 17, Kroma::#KROMA_TEXT_BOLD)
Define *h2 = Kroma::NewFont("Segoe UI", 13, Kroma::#KROMA_TEXT_BOLD)
Define *body = Kroma::NewFont("Segoe UI", 11, Kroma::#KROMA_TEXT_NONE)
Define *small = Kroma::NewFont("Segoe UI", 10, Kroma::#KROMA_TEXT_NONE)
Define *num = Kroma::NewFont("Segoe UI", 26, Kroma::#KROMA_TEXT_BOLD)
Define *big = Kroma::NewFont("Segoe UI", 40, Kroma::#KROMA_TEXT_BOLD)

; Page background.
Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(8, 11, 22))
Kroma::GradientAddStop(*bg, 0.55, Kroma::Color(12, 15, 30))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(17, 13, 33))
Kroma::GradientSetLinear(*bg, 0, 0, #W, #H)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*bg)

; Ambient glow blobs.
Define *glow = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_RADIAL)
Kroma::GradientAddStop(*glow, 0.0, Kroma::Color(94, 242, 214, 40))
Kroma::GradientAddStop(*glow, 1.0, Kroma::Color(94, 242, 214, 0))
Kroma::GradientSetRadial(*glow, 980, 60, 420, 0, 0)
Kroma::SetFillGradient(*glow, *ctx)
Kroma::FillCircle(980, 60, 420, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*glow)

; ============================================================================
;  Sidebar
; ============================================================================
Define *side = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*side, 0.0, Kroma::Color(16, 20, 38))
Kroma::GradientAddStop(*side, 1.0, Kroma::Color(11, 14, 28))
Kroma::GradientSetLinear(*side, 0, 0, 224, #H)
Kroma::SetFillGradient(*side, *ctx)
Kroma::FillRect(0, 0, 224, #H, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*side)
Kroma::SetFillColor(Kroma::Color(255, 255, 255, 18), *ctx)
Kroma::FillRect(223, 0, 1, #H, Kroma::#KROMA_CURRENT, *ctx)

; Logo tile.
Kroma::SetFillColor(Kroma::Color(12, 16, 30), *ctx)
Kroma::FillRoundRect(26, 26, 44, 44, 14, 14, Kroma::#KROMA_CURRENT, *ctx)
Define *mark = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*mark, 0.0, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*mark, 1.0, Kroma::Color(90, 168, 255))
Kroma::GradientSetLinear(*mark, 26, 26, 70, 70)
Kroma::SetFillGradient(*mark, *ctx)
Kroma::FillRoundRect(34, 34, 12, 28, 5, 5, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::FillCircle(58, 44, 5, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*mark)
DLabel("Kroma", 84, 34, Kroma::#KROMA_WHITE, *h1, *ctx)
DLabel("analytics", 84, 54, Kroma::Color(120, 136, 172), *small, *ctx)

Dim nav.s(4)
nav(0) = "Overview"
nav(1) = "Analytics"
nav(2) = "Reports"
nav(3) = "Audience"
nav(4) = "Settings"

Define i.i
For i = 0 To 4
  Define ny.d = 120 + i * 46
  If i = 0
    Define *active = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
    Kroma::GradientAddStop(*active, 0.0, Kroma::Color(94, 242, 214, 40))
    Kroma::GradientAddStop(*active, 1.0, Kroma::Color(90, 168, 255, 12))
    Kroma::GradientSetLinear(*active, 18, ny, 206, ny)
    Kroma::SetFillGradient(*active, *ctx)
    Kroma::FillRoundRect(18, ny, 188, 36, 11, 11, Kroma::#KROMA_CURRENT, *ctx)
    Kroma::FreeGradient(*active)
    Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
    Kroma::FillRoundRect(18, ny + 9, 3, 18, 1.5, 1.5, Kroma::#KROMA_CURRENT, *ctx)
  EndIf
  Kroma::SetFillColor(Kroma::Color(120, 136, 172, 230), *ctx)
  Kroma::FillCircle(40, ny + 18, 4, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(120, 136, 172, 180), *ctx)
  Kroma::SetStrokeWidth(1.5, *ctx)
  Kroma::StrokeCircle(40, ny + 18, 8, Kroma::#KROMA_CURRENT, *ctx)
  If i = 0
    DLabel(nav(i), 62, ny + 9, Kroma::Color(220, 240, 248), *h2, *ctx)
  Else
    DLabel(nav(i), 62, ny + 9, Kroma::Color(140, 156, 190), *body, *ctx)
  EndIf
Next

; Sidebar footer profile.
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 20), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::DrawLine(26, #H - 108, 198, #H - 108, Kroma::#KROMA_CURRENT, 1.0, *ctx)
Define *avatar = KromaLoadAsset("avatar.png")
If *avatar
  Kroma::BlitImage(*avatar, 26, #H - 86, 40, 40, 1.0, *ctx)
EndIf
DLabel("Mira Chen", 78, #H - 84, Kroma::Color(220, 230, 250), *h2, *ctx)
DLabel("Product designer", 78, #H - 66, Kroma::Color(120, 136, 172), *small, *ctx)

; ============================================================================
;  Header
; ============================================================================
DLabel("Overview", 248, 26, Kroma::#KROMA_WHITE, *titleFont, *ctx)
DLabel("Tuesday, 2 December 2026", 248, 62, Kroma::Color(120, 136, 172), *small, *ctx)
Pill("Last 30 days", 900, 34, 92, Kroma::Color(255, 255, 255, 14), Kroma::Color(190, 204, 232), *small, *ctx)
Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::FillCircle(1012, 46, 4, Kroma::#KROMA_CURRENT, *ctx)
DLabel("Live", 1022, 38, Kroma::Color(94, 242, 214), *small, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 255, 255, 10), *ctx)
Kroma::FillRoundRect(1060, 28, 132, 36, 11, 11, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 30), *ctx)
Kroma::StrokeCircle(1082, 46, 6, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawLine(1080, 46, 1084, 46, Kroma::#KROMA_CURRENT, 1.5, *ctx)
Kroma::DrawLine(1082, 44, 1082, 48, Kroma::#KROMA_CURRENT, 1.5, *ctx)
DLabel("Search", 1096, 38, Kroma::Color(130, 146, 180), *small, *ctx)

; ============================================================================
;  KPI cards
; ============================================================================
Dim kpiLabel.s(3)
Dim kpiValue.s(3)
Dim kpiDelta.s(3)
Dim kpiAccent.l(3)
Dim kpiUp.i(3)
Dim spark.d(6)
Dim spark2.d(6)

kpiLabel(0) = "Revenue"      : kpiValue(0) = "$128.4k" : kpiDelta(0) = "+12.6%" : kpiAccent(0) = Kroma::Color(94, 242, 214) : kpiUp(0) = 1
kpiLabel(1) = "Active users" : kpiValue(1) = "18,492"  : kpiDelta(1) = "+8.2%"  : kpiAccent(1) = Kroma::Color(90, 168, 255)  : kpiUp(1) = 1
kpiLabel(2) = "Conversion"   : kpiValue(2) = "4.86%"   : kpiDelta(2) = "-0.4%"  : kpiAccent(2) = Kroma::Color(255, 179, 92)  : kpiUp(2) = 0
kpiLabel(3) = "Avg. session" : kpiValue(3) = "6m 12s"  : kpiDelta(3) = "+3.1%"  : kpiAccent(3) = Kroma::Color(255, 92, 138)  : kpiUp(3) = 1

spark(0) = 3 : spark(1) = 5 : spark(2) = 4 : spark(3) = 7 : spark(4) = 6 : spark(5) = 9 : spark(6) = 11
spark2(0) = 8 : spark2(1) = 6 : spark2(2) = 7 : spark2(3) = 5 : spark2(4) = 6 : spark2(5) = 4 : spark2(6) = 5

For i = 0 To 3
  Define kx.d = 248 + i * 240
  Define ky.d = 106
  Define kw.d = 224
  Define kh.d = 132
  Card(kx, ky, kw, kh, *ctx)

  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 14), *ctx)
  Kroma::FillRoundRect(kx + 18, ky + 18, 32, 32, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(kpiAccent(i), *ctx)
  Kroma::FillCircle(kx + 34, ky + 34, 7, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(9, 12, 23), *ctx)
  Kroma::FillCircle(kx + 34, ky + 34, 3, Kroma::#KROMA_CURRENT, *ctx)

  DLabel(kpiLabel(i), kx + 62, ky + 20, Kroma::Color(130, 146, 180), *small, *ctx)
  DLabel(kpiValue(i), kx + 18, ky + 50, Kroma::#KROMA_WHITE, *num, *ctx)

  Define badgeColor.l = Kroma::Color(94, 242, 214)
  If kpiUp(i) = 0
    badgeColor = Kroma::Color(255, 120, 140)
  EndIf
  Pill(kpiDelta(i), kx + kw - 78, ky + 52, 60, Kroma::Color(255, 255, 255, 12), badgeColor, *small, *ctx)

  ; Sparkline.
  Define spath.i
  If kpiUp(i)
    spath = BuildSmoothPath(kx + 18, ky + 88, kw - 36, 30, spark(), 7)
  Else
    spath = BuildSmoothPath(kx + 18, ky + 88, kw - 36, 30, spark2(), 7)
  EndIf
  Kroma::SetStrokeColor(Kroma::ColorWithAlpha(kpiAccent(i), 90), *ctx)
  Kroma::SetStrokeWidth(2.0, *ctx)
  Kroma::StrokeShape(spath, Kroma::#KROMA_CURRENT, 2.0, *ctx)
  Kroma::FreePath(spath)
Next

; ============================================================================
;  Main revenue chart
; ============================================================================
Define chX.d = 248
Define chY.d = 258
Define chW.d = 620
Define chH.d = 330
Card(chX, chY, chW, chH, *ctx)

DLabel("Revenue", chX + 24, chY + 20, Kroma::#KROMA_WHITE, *h1, *ctx)
DLabel("Monthly recurring revenue, 2026", chX + 24, chY + 46, Kroma::Color(120, 136, 172), *small, *ctx)
Pill("+18.4% YoY", chX + chW - 120, chY + 20, 96, Kroma::Color(94, 242, 214, 30), Kroma::Color(94, 242, 214), *small, *ctx)

Define plotX.d = chX + 24
Define plotY.d = chY + 86
Define plotW.d = chW - 48
Define plotH.d = 178

; Horizontal grid lines.
Define g.i
For g = 0 To 4
  Define gy.d = plotY + g * plotH / 4
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 16), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::DrawLine(plotX, gy, plotX + plotW, gy, Kroma::#KROMA_CURRENT, 1.0, *ctx)
Next

Dim monthVals.d(11)
monthVals(0) = 40 : monthVals(1) = 52 : monthVals(2) = 46 : monthVals(3) = 61
monthVals(4) = 58 : monthVals(5) = 72 : monthVals(6) = 66 : monthVals(7) = 84
monthVals(8) = 78 : monthVals(9) = 92 : monthVals(10) = 88 : monthVals(11) = 104

Define *line = BuildSmoothPath(plotX, plotY, plotW, plotH, monthVals(), 12)
Define *area = Kroma::ClonePath(*line)
Kroma::PathLineTo(*area, plotX + plotW, plotY + plotH + 6)
Kroma::PathLineTo(*area, plotX, plotY + plotH + 6)
Kroma::PathClose(*area)

Define *areaGrad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*areaGrad, 0.0, Kroma::Color(94, 242, 214, 90))
Kroma::GradientAddStop(*areaGrad, 0.6, Kroma::Color(90, 168, 255, 30))
Kroma::GradientAddStop(*areaGrad, 1.0, Kroma::Color(90, 168, 255, 0))
Kroma::GradientSetLinear(*areaGrad, 0, plotY, 0, plotY + plotH)
Kroma::SetFillGradient(*areaGrad, *ctx)
Kroma::FillShape(*area, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*areaGrad)

Define *lineGrad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*lineGrad, 0.0, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*lineGrad, 1.0, Kroma::Color(90, 168, 255))
Kroma::GradientSetLinear(*lineGrad, plotX, 0, plotX + plotW, 0)
Kroma::SetStrokeGradient(*lineGrad, *ctx)
Kroma::SetStrokeWidth(3.0, *ctx)
Kroma::SetLineCap(Kroma::#KROMA_CAP_ROUND, *ctx)
Kroma::StrokeShape(*line, Kroma::#KROMA_CURRENT, 3.0, *ctx)
Kroma::FreeGradient(*lineGrad)
Kroma::SetLineCap(Kroma::#KROMA_CAP_BUTT, *ctx)

; Highlight point at September.
Define hiX.d = plotX + plotW * (9.0 / 11.0)
Define hiY.d = plotY + plotH - (92.0 - 40.0) / (104.0 - 40.0) * plotH
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214, 70), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::DrawLine(hiX, hiY, hiX, plotY + plotH, Kroma::#KROMA_CURRENT, 1.0, *ctx)
Kroma::SetFillColor(Kroma::Color(9, 12, 23), *ctx)
Kroma::FillCircle(hiX, hiY, 8, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::FillCircle(hiX, hiY, 5, Kroma::#KROMA_CURRENT, *ctx)

Kroma::SetFillColor(Kroma::Color(9, 12, 23), *ctx)
Kroma::FillRoundRect(hiX - 44, hiY - 42, 88, 30, 8, 8, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214, 90), *ctx)
Kroma::StrokeRoundRect(hiX - 44, hiY - 42, 88, 30, 8, 8, Kroma::#KROMA_CURRENT, *ctx)
DLabel("Sep  $92.1k", hiX - 32, hiY - 35, Kroma::Color(220, 240, 248), *small, *ctx)

; Month labels.
Dim monthNames.s(11)
monthNames(0) = "Jan" : monthNames(1) = "Feb" : monthNames(2) = "Mar" : monthNames(3) = "Apr"
monthNames(4) = "May" : monthNames(5) = "Jun" : monthNames(6) = "Jul" : monthNames(7) = "Aug"
monthNames(8) = "Sep" : monthNames(9) = "Oct" : monthNames(10) = "Nov" : monthNames(11) = "Dec"
For i = 0 To 11
  DLabel(monthNames(i), plotX + i * (plotW / 11.0) - 10, plotY + plotH + 16, Kroma::Color(110, 126, 160), *small, *ctx)
Next

; Legend.
Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::FillCircle(chX + 26, chY + chH - 26, 4, Kroma::#KROMA_CURRENT, *ctx)
DLabel("Recurring", chX + 38, chY + chH - 33, Kroma::Color(150, 166, 198), *small, *ctx)
Kroma::SetFillColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::FillCircle(chX + 132, chY + chH - 26, 4, Kroma::#KROMA_CURRENT, *ctx)
DLabel("Expansion", chX + 144, chY + chH - 33, Kroma::Color(150, 166, 198), *small, *ctx)
DLabel("updated 2 minutes ago", chX + chW - 160, chY + chH - 33, Kroma::Color(100, 116, 150), *small, *ctx)

; ============================================================================
;  Donut
; ============================================================================
Define dnX.d = 884
Define dnY.d = 258
Define dnW.d = 308
Card(dnX, dnY, dnW, chH, *ctx)
DLabel("Traffic sources", dnX + 22, dnY + 20, Kroma::#KROMA_WHITE, *h1, *ctx)
DLabel("Sessions by channel", dnX + 22, dnY + 46, Kroma::Color(120, 136, 172), *small, *ctx)

Define dcx.d = dnX + dnW / 2
Define dcy.d = dnY + 168
Define dr.d = 74
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 14), *ctx)
Kroma::SetStrokeWidth(22.0, *ctx)
Kroma::DrawArc(dcx, dcy, dr, dr, 0.0, Kroma::#KROMA_TAU, Kroma::#KROMA_CURRENT, 22.0, *ctx)

Dim dvals.d(3)
Dim dcols.l(3)
Dim dnames.s(3)
dvals(0) = 0.46 : dcols(0) = Kroma::Color(94, 242, 214)  : dnames(0) = "Organic"
dvals(1) = 0.27 : dcols(1) = Kroma::Color(90, 168, 255)  : dnames(1) = "Social"
dvals(2) = 0.17 : dcols(2) = Kroma::Color(255, 92, 138)  : dnames(2) = "Referral"
dvals(3) = 0.10 : dcols(3) = Kroma::Color(255, 179, 92)  : dnames(3) = "Direct"

Define startA.d = -Kroma::#KROMA_PI / 2.0
For i = 0 To 3
  Define sweep.d = dvals(i) * Kroma::#KROMA_TAU - 0.03
  Kroma::SetStrokeColor(dcols(i), *ctx)
  Kroma::SetStrokeWidth(22.0, *ctx)
  Kroma::SetLineCap(Kroma::#KROMA_CAP_BUTT, *ctx)
  Kroma::DrawArc(dcx, dcy, dr, dr, startA + 0.015, sweep, Kroma::#KROMA_CURRENT, 22.0, *ctx)
  startA = startA + dvals(i) * Kroma::#KROMA_TAU
Next

Kroma::SetFillColor(Kroma::Color(20, 25, 43), *ctx)
Kroma::FillCircle(dcx, dcy, dr - 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFont(*num, *ctx)
Kroma::SetTextColor(Kroma::#KROMA_WHITE, *ctx)
Define midTxt.s = "18.4k"
Define mw.d = Kroma::MeasureTextWidth(midTxt, *num)
Kroma::DrawString(midTxt, dcx - mw / 2, dcy - 24, Kroma::#KROMA_CURRENT, *ctx)
DLabel("sessions", dcx - 26, dcy + 12, Kroma::Color(120, 136, 172), *small, *ctx)

; Legend rows.
For i = 0 To 3
  Define ly.d = dnY + 272 + i * 14
  If i > 3 : Break : EndIf
Next
For i = 0 To 3
  Define lx.d = dnX + 34 + i * 68
  Kroma::SetFillColor(dcols(i), *ctx)
  Kroma::FillCircle(lx, dnY + 276, 4, Kroma::#KROMA_CURRENT, *ctx)
  DLabel(Str(Int(dvals(i) * 100)) + "%", lx + 9, dnY + 269, Kroma::Color(150, 166, 198), *small, *ctx)
Next
DLabel("Organic", dnX + 34, dnY + 292, Kroma::Color(110, 126, 160), *small, *ctx)
DLabel("Social", dnX + 102, dnY + 292, Kroma::Color(110, 126, 160), *small, *ctx)
DLabel("Referral", dnX + 170, dnY + 292, Kroma::Color(110, 126, 160), *small, *ctx)
DLabel("Direct", dnX + 238, dnY + 292, Kroma::Color(110, 126, 160), *small, *ctx)

; ============================================================================
;  Top pages table
; ============================================================================
Define tbX.d = 248
Define tbY.d = 610
Define tbW.d = 620
Define tbH.d = 258
Card(tbX, tbY, tbW, tbH, *ctx)
DLabel("Top pages", tbX + 24, tbY + 20, Kroma::#KROMA_WHITE, *h1, *ctx)
Pill("Export", tbX + tbW - 86, tbY + 20, 62, Kroma::Color(255, 255, 255, 12), Kroma::Color(190, 204, 232), *small, *ctx)

DLabel("PATH", tbX + 24, tbY + 58, Kroma::Color(100, 116, 150), *small, *ctx)
DLabel("VIEWS", tbX + 372, tbY + 58, Kroma::Color(100, 116, 150), *small, *ctx)
DLabel("CONV.", tbX + 490, tbY + 58, Kroma::Color(100, 116, 150), *small, *ctx)

Dim pages.s(3)
Dim views.s(3)
Dim conv.s(3)
Dim pageFrac.d(3)
pages(0) = "/dashboard"      : views(0) = "8,921" : conv(0) = "5.4%" : pageFrac(0) = 1.0
pages(1) = "/pricing"        : views(1) = "6,104" : conv(1) = "7.1%" : pageFrac(1) = 0.68
pages(2) = "/docs/getting-started" : views(2) = "4,882" : conv(2) = "3.8%" : pageFrac(2) = 0.54
pages(3) = "/blog/compositing"     : views(3) = "3,207" : conv(3) = "2.2%" : pageFrac(3) = 0.36

For i = 0 To 3
  Define ry.d = tbY + 88 + i * 40
  If i > 0
    Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 12), *ctx)
    Kroma::SetStrokeWidth(1.0, *ctx)
    Kroma::DrawLine(tbX + 24, ry - 8, tbX + tbW - 24, ry - 8, Kroma::#KROMA_CURRENT, 1.0, *ctx)
  EndIf
  Kroma::SetFillColor(Kroma::Color(90, 168, 255, 30), *ctx)
  Kroma::FillRoundRect(tbX + 24, ry + 4, 20, 20, 6, 6, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(90, 168, 255), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRect(tbX + 30, ry + 9, 8, 8, Kroma::#KROMA_CURRENT, *ctx)
  DLabel(pages(i), tbX + 54, ry + 6, Kroma::Color(210, 222, 244), *body, *ctx)

  ; Bar under the path.
  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 14), *ctx)
  Kroma::FillRoundRect(tbX + 54, ry + 25, 280, 4, 2, 2, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
  Kroma::FillRoundRect(tbX + 54, ry + 25, 280 * pageFrac(i), 4, 2, 2, Kroma::#KROMA_CURRENT, *ctx)

  DLabel(views(i), tbX + 372, ry + 6, Kroma::Color(190, 204, 232), *body, *ctx)
  DLabel(conv(i), tbX + 490, ry + 6, Kroma::Color(94, 242, 214), *body, *ctx)
Next

; ============================================================================
;  Devices card with progress bars
; ============================================================================
Define dvX.d = 884
Define dvY.d = 610
Define dvW.d = 308
Define dvH.d = 258
Card(dvX, dvY, dvW, dvH, *ctx)
DLabel("Devices", dvX + 22, dvY + 20, Kroma::#KROMA_WHITE, *h1, *ctx)

Dim devNames.s(3)
Dim devValues.d(3)
Dim devCols.l(3)
devNames(0) = "Desktop" : devValues(0) = 0.64 : devCols(0) = Kroma::Color(94, 242, 214)
devNames(1) = "Mobile"  : devValues(1) = 0.28 : devCols(1) = Kroma::Color(90, 168, 255)
devNames(2) = "Tablet"  : devValues(2) = 0.08 : devCols(2) = Kroma::Color(255, 179, 92)

For i = 0 To 2
  Define by.d = dvY + 66 + i * 48
  DLabel(devNames(i), dvX + 22, by, Kroma::Color(180, 196, 224), *body, *ctx)
  DLabel(Str(Int(devValues(i) * 100)) + "%", dvX + dvW - 52, by, Kroma::Color(120, 136, 172), *small, *ctx)
  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 16), *ctx)
  Kroma::FillRoundRect(dvX + 22, by + 18, dvW - 44, 7, 3.5, 3.5, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(devCols(i), *ctx)
  Kroma::FillRoundRect(dvX + 22, by + 18, (dvW - 44) * devValues(i), 7, 3.5, 3.5, Kroma::#KROMA_CURRENT, *ctx)
Next

Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 12), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::DrawLine(dvX + 22, dvY + 220, dvX + dvW - 22, dvY + 220, Kroma::#KROMA_CURRENT, 1.0, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::FillCircle(dvX + 32, dvY + 238, 4, Kroma::#KROMA_CURRENT, *ctx)
DLabel("12 alerts need attention", dvX + 44, dvY + 231, Kroma::Color(150, 166, 198), *small, *ctx)

; ============================================================================
;  Cleanup
; ============================================================================
Kroma::FreePath(*area)
Kroma::FreePath(*line)
If *avatar : Kroma::DestroyImage(*avatar) : EndIf
Kroma::DestroyFont(*big)
Kroma::DestroyFont(*num)
Kroma::DestroyFont(*small)
Kroma::DestroyFont(*body)
Kroma::DestroyFont(*h2)
Kroma::DestroyFont(*h1)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "12_dashboard.png")
Kroma::Shutdown()
