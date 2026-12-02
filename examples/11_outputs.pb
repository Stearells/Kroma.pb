; ============================================================================
;  Kroma example 11 - native output targets
;
;  Live WindowOutput + CanvasOutput, and previews rendered through the
;  ImageOutput, SpriteOutput, ScreenOutput, PrinterOutput and TextureOutput
;  backends.  Run with --smoke to auto-close after saving a screenshot.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit

#TITLE = "Kroma - native outputs"
#WIN_W = 1160
#WIN_H = 780
#CAN_X = 26
#CAN_Y = 116
#CAN_W = 1108
#CAN_H = 610

#PREV_W = 300
#PREV_H = 160

Procedure DrawDemo(*ctx.Kroma::KContext, w.d, h.d, caption.s, accent.l, *titleFont.Kroma::KFont, *labelFont.Kroma::KFont)
  Define grad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(grad, 0.0, Kroma::Color(18, 24, 44))
  Kroma::GradientAddStop(grad, 1.0, Kroma::Color(38, 24, 56))
  Kroma::GradientSetLinear(grad, 0, 0, w, h)
  Kroma::SetFillGradient(grad, *ctx)
  Kroma::FillRect(0, 0, w, h, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FreeGradient(grad)

  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 22), *ctx)
  Kroma::FillCircle(w - 34, 30, 64, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(accent, *ctx)
  Kroma::FillCircle(w - 58, 54, 26, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(10, 14, 28, 190), *ctx)
  Kroma::FillRoundRect(18, h - 52, w - 36, 34, 12, 12, Kroma::#KROMA_CURRENT, *ctx)

  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 40), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Define wave = Kroma::NewPath()
  Kroma::PathMoveTo(wave, 18, h * 0.55)
  Kroma::PathCubicTo(wave, w * 0.28, h * 0.24, w * 0.48, h * 0.82, w * 0.66, h * 0.52)
  Kroma::PathCubicTo(wave, w * 0.78, h * 0.34, w * 0.9, h * 0.62, w - 18, h * 0.42)
  Kroma::StrokeShape(wave, Kroma::#KROMA_CURRENT, 2.0, *ctx)
  Kroma::FreePath(wave)

  Kroma::SetFont(*titleFont, *ctx)
  Kroma::SetTextColor(Kroma::#KROMA_WHITE, *ctx)
  Kroma::DrawString(caption, 20, 20, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFont(*labelFont, *ctx)
  Kroma::SetTextColor(Kroma::Color(170, 186, 220), *ctx)
  Kroma::DrawString("Kroma renders here", 20, 44, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

; Reads any PureBasic drawing target into a Kroma image.
Procedure.i CaptureTarget(target.i, w.i, h.i)
  Define *img = Kroma::NewImage(w, h, Kroma::#KROMA_BLACK)
  If *img = 0
    ProcedureReturn 0
  EndIf
  If StartDrawing(target)
    Define x.i, y.i
    For y = 0 To h - 1
      For x = 0 To w - 1
        Kroma::SetPixel(*img, x, y, Point(x, y) | $FF000000)
      Next
    Next
    StopDrawing()
  EndIf
  ProcedureReturn *img
EndProcedure

Define smoke.i = 0
If CountProgramParameters() > 0
  If LCase(ProgramParameter(0)) = "--smoke"
    smoke = 1
  EndIf
EndIf

OpenConsole()

EnableExplicit
Define *titleFont = Kroma::NewFont("Georgia", 18, Kroma::#KROMA_TEXT_BOLD)
Define *labelFont = Kroma::NewFont("Segoe UI", 11, Kroma::#KROMA_TEXT_NONE)
Define *cardFont = Kroma::NewFont("Georgia", 18, Kroma::#KROMA_TEXT_BOLD)
Define *tinyFont = Kroma::NewFont("Segoe UI", 10, Kroma::#KROMA_TEXT_NONE)

Kroma::Init()
UsePNGImageEncoder()
UsePNGImageDecoder()

; ============================================================================
;  ImageOutput: render through a native PB image and read it back.
; ============================================================================
Define pbImage.i = CreateImage(#PB_Any, #PREV_W, #PREV_H, 32, #Black)
Define *prevImage = 0
If pbImage
  Define ic = Kroma::BeginImageOutput(pbImage, #PREV_W, #PREV_H)
  If ic
    DrawDemo(ic, #PREV_W, #PREV_H, "ImageOutput", Kroma::Color(94, 242, 214), *titleFont, *labelFont)
    Kroma::Finish(ic)
    *prevImage = CaptureTarget(ImageOutput(pbImage), #PREV_W, #PREV_H)
  EndIf
  FreeImage(pbImage)
EndIf

; ============================================================================
;  SpriteOutput and ScreenOutput need the sprite subsystem.
; ============================================================================
Define *prevSprite = 0
Define *prevScreen = 0
Define *prevTexture = 0
Define spriteOk.i = 0
Define screenOk.i = 0
Define prepWin.i = 0

If InitSprite()
  prepWin = OpenWindow(#PB_Any, 0, 0, #PREV_W, #PREV_H, "prep", #PB_Window_Invisible)
  If prepWin
    If OpenWindowedScreen(WindowID(prepWin), 0, 0, #PREV_W, #PREV_H, 0, 0, 0)
      screenOk = 1
      Define spr.i = CreateSprite(#PB_Any, #PREV_W, #PREV_H)
      If spr
        Define sc = Kroma::BeginSprite(spr, #PREV_W, #PREV_H)
        If sc
          DrawDemo(sc, #PREV_W, #PREV_H, "SpriteOutput", Kroma::Color(255, 179, 92), *titleFont, *labelFont)
          Kroma::Present(sc)
          Kroma::Finish(sc)
          spriteOk = 1
          *prevSprite = CaptureTarget(SpriteOutput(spr), #PREV_W, #PREV_H)
        EndIf
        FreeSprite(spr)
      EndIf

      Define cc = Kroma::BeginScreen(#PREV_W, #PREV_H)
      If cc
        DrawDemo(cc, #PREV_W, #PREV_H, "ScreenOutput", Kroma::Color(90, 168, 255), *titleFont, *labelFont)
        Kroma::Present(cc)
        Kroma::Finish(cc)
        *prevScreen = CaptureTarget(ScreenOutput(), #PREV_W, #PREV_H)
      EndIf
    EndIf
  EndIf
EndIf

; ============================================================================
;  TextureOutput needs the 3D engine.
; ============================================================================
Define textureOk.i = 0
If InitEngine3D()
  If InitSprite() And prepWin <> 0
    Define tex.i = CreateTexture(#PB_Any, #PREV_W, #PREV_H)
    If tex
      Define tx = Kroma::BeginTexture(tex, #PREV_W, #PREV_H)
      If tx
        DrawDemo(tx, #PREV_W, #PREV_H, "TextureOutput", Kroma::Color(176, 107, 255), *titleFont, *labelFont)
        Kroma::Present(tx)
        Kroma::Finish(tx)
        *prevTexture = CaptureTarget(TextureOutput(tex), #PREV_W, #PREV_H)
        textureOk = 1
      EndIf
      FreeTexture(tex)
    EndIf
  EndIf
EndIf

If prepWin
  CloseScreen()
  CloseWindow(prepWin)
EndIf

; ============================================================================
;  PrinterOutput: always valid as a surface; Present() reports whether a
;  printer is attached.  With a printer selected, Present() sends the page.
; ============================================================================
Define *prevPrinter = 0
Define printerAttached.i = 0
Define pc = Kroma::BeginPrinter(#PREV_W, #PREV_H)
If pc
  DrawDemo(pc, #PREV_W, #PREV_H, "PrinterOutput", Kroma::Color(255, 92, 138), *titleFont, *labelFont)
  Define pubPrn.Kroma::KImage
  Define *prnSrc = Kroma::ContextImage(pc)
  If *prnSrc
    *prevPrinter = Kroma::CloneImage(*prnSrc)
  EndIf
  printerAttached = Kroma::Present(pc)
  Kroma::Finish(pc)
EndIf

; ============================================================================
;  Window + canvas UI
; ============================================================================
Define win.i = OpenWindow(#PB_Any, 0, 0, #WIN_W, #WIN_H, #TITLE, #PB_Window_ScreenCentered | #PB_Window_SystemMenu)
If win = 0
  PrintN("Could not open the demo window.")
  End
EndIf
Define canvas.i = CanvasGadget(#PB_Any, #CAN_X, #CAN_Y, #CAN_W, #CAN_H)

; The window margin and header are drawn through WindowOutput.
Define wc = Kroma::BeginWindow(win, #WIN_W, #WIN_H)
If wc
  Define wg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(wg, 0.0, Kroma::Color(8, 11, 22))
  Kroma::GradientAddStop(wg, 1.0, Kroma::Color(24, 17, 38))
  Kroma::GradientSetLinear(wg, 0, 0, #WIN_W, #WIN_H)
  Kroma::SetFillGradient(wg, wc)
  Kroma::FillRect(0, 0, #WIN_W, #WIN_H, Kroma::#KROMA_CURRENT, wc)
  Kroma::FreeGradient(wg)
  Kroma::SetFont(Kroma::NewFont("Georgia", 28, Kroma::#KROMA_TEXT_BOLD), wc)
  Kroma::SetTextColor(Kroma::#KROMA_WHITE, wc)
  Kroma::DrawString("Native output targets", 30, 24, Kroma::#KROMA_CURRENT, wc)
  Kroma::SetFont(*labelFont, wc)
  Kroma::SetTextColor(Kroma::Color(150, 164, 198), wc)
  Kroma::DrawString("One API, seven destinations.  The frame around this canvas is a WindowOutput; the cards are CanvasOutput.", 32, 72, Kroma::#KROMA_CURRENT, wc)
  Kroma::SetTextColor(Kroma::Color(110, 124, 156), wc)
  Kroma::DrawString("ESC closes the window.  Every backend writes the same 32-bit ARGB surface and hands it to PureBasic.", 32, #WIN_H - 36, Kroma::#KROMA_CURRENT, wc)
  Kroma::Finish(wc)
EndIf

; The cards live on the canvas.
Define cc2 = Kroma::BeginCanvas(canvas, #CAN_W, #CAN_H)
If cc2
  Define cg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(cg, 0.0, Kroma::Color(12, 16, 30))
  Kroma::GradientAddStop(cg, 1.0, Kroma::Color(20, 14, 34))
  Kroma::GradientSetLinear(cg, 0, 0, #CAN_W, #CAN_H)
  Kroma::SetFillGradient(cg, cc2)
  Kroma::FillRect(0, 0, #CAN_W, #CAN_H, Kroma::#KROMA_CURRENT, cc2)
  Kroma::FreeGradient(cg)

  Dim cards.i(5)
  Dim titles.s(5)
  Dim notes.s(5)
  cards(0) = *prevImage     : titles(0) = "BeginImageOutput"  : notes(0) = "rendered into a native PB image"
  cards(1) = *prevSprite    : titles(1) = "BeginSprite"       : notes(1) = "rendered into a PB sprite"
  cards(2) = *prevScreen    : titles(2) = "BeginScreen"       : notes(2) = "rendered onto a windowed screen"
  cards(3) = *prevTexture   : titles(3) = "BeginTexture"      : notes(3) = "3D texture backing"
  cards(4) = *prevPrinter   : titles(4) = "BeginPrinter"      : notes(4) = "page surface, no printer attached"
  cards(5) = 0              : titles(5) = "Window + Canvas"   : notes(5) = "this very view"

  ; The last card is a live miniature.
  Define *prevLive = Kroma::NewImage(#PREV_W, #PREV_H, Kroma::Color(0, 0, 0, 0))
  Define lc = Kroma::Begin(*prevLive)
  DrawDemo(lc, #PREV_W, #PREV_H, "Window + Canvas", Kroma::Color(94, 242, 214), *titleFont, *labelFont)
  Kroma::Finish(lc)
  cards(5) = *prevLive

  Define cw.d = 340
  Define ch.d = 232
  Define gapX.d = 24
  Define gapY.d = 20
  Define bx.d = 32
  Define by.d = 40
  Define idx.i, cx.d, cy.d
  For idx = 0 To 5
    Define colIdx.i = idx % 3
    Define rowIdx.i = idx / 3
    cx = bx + colIdx * (cw + gapX)
    cy = by + rowIdx * (ch + gapY)

    Kroma::SetFillColor(Kroma::Color(22, 28, 48), cc2)
    Kroma::FillRoundRect(cx, cy, cw, ch, 16, 16, Kroma::#KROMA_CURRENT, cc2)
    Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 26), cc2)
    Kroma::SetStrokeWidth(1.0, cc2)
    Kroma::StrokeRoundRect(cx, cy, cw, ch, 16, 16, Kroma::#KROMA_CURRENT, cc2)

    Kroma::SetFont(*cardFont, cc2)
    Kroma::SetTextColor(Kroma::#KROMA_WHITE, cc2)
    Kroma::DrawString(titles(idx), cx + 20, cy + 12, Kroma::#KROMA_CURRENT, cc2)

    If cards(idx)
      Kroma::BlitImage(cards(idx), cx + 20, cy + 44, #PREV_W, #PREV_H, 1.0, cc2)
    Else
      Kroma::SetFillColor(Kroma::Color(255, 255, 255, 10), cc2)
      Kroma::FillRoundRect(cx + 20, cy + 44, #PREV_W, #PREV_H, 10, 10, Kroma::#KROMA_CURRENT, cc2)
      Kroma::SetFont(*cardFont, cc2)
      Kroma::SetTextColor(Kroma::Color(150, 164, 198), cc2)
      Kroma::DrawString("Unavailable", cx + 104, cy + 108, Kroma::#KROMA_CURRENT, cc2)
    EndIf

    Kroma::SetFont(*tinyFont, cc2)
    If idx = 3 And textureOk = 0
      Kroma::SetTextColor(Kroma::Color(255, 150, 90), cc2)
      Kroma::DrawString("3D engine unavailable in this environment", cx + 20, cy + 210, Kroma::#KROMA_CURRENT, cc2)
    ElseIf idx = 4
      If printerAttached
        Kroma::SetTextColor(Kroma::Color(120, 220, 150), cc2)
        Kroma::DrawString("printed page sent to the printer", cx + 20, cy + 210, Kroma::#KROMA_CURRENT, cc2)
      Else
        Kroma::SetTextColor(Kroma::Color(120, 136, 172), cc2)
        Kroma::DrawString(notes(idx), cx + 20, cy + 210, Kroma::#KROMA_CURRENT, cc2)
      EndIf
    Else
      Kroma::SetTextColor(Kroma::Color(120, 136, 172), cc2)
      Kroma::DrawString(notes(idx), cx + 20, cy + 210, Kroma::#KROMA_CURRENT, cc2)
    EndIf
  Next

  Kroma::Finish(cc2)
EndIf

; ============================================================================
;  Save the live canvas, then wait for the user
; ============================================================================
Define saved.i = 0
Define cap.i = CaptureTarget(CanvasOutput(canvas), #CAN_W, #CAN_H)
If cap
  If Kroma::SaveImageFile(cap, KromaOut("11_outputs.png"))
    saved = 1
  EndIf
  Kroma::DestroyImage(cap)
EndIf
PrintN("image=" + Str(Bool(*prevImage <> 0)) + " sprite=" + Str(spriteOk) + " screen=" + Str(screenOk) + " texture=" + Str(textureOk) + " printer=" + Str(printerAttached))
If saved
  PrintN("  saved " + KromaOut("11_outputs.png"))
EndIf

If Not smoke
  Repeat
    Define ev = WaitWindowEvent()
    If ev = #PB_Event_CloseWindow Or (ev = #PB_Event_Gadget And EventGadget() = canvas)
      Break
    EndIf
    If ev = #PB_Event_Menu
      Break
    EndIf
  Until ev = 0
Else
  Define start = ElapsedMilliseconds()
  Repeat
    Define we = WindowEvent()
    If we = #PB_Event_CloseWindow
      Break
    EndIf
    Delay(10)
  Until ElapsedMilliseconds() - start > 1500
EndIf

CloseWindow(win)

If *prevLive : Kroma::DestroyImage(*prevLive) : EndIf
If *prevTexture : Kroma::DestroyImage(*prevTexture) : EndIf
If *prevPrinter : Kroma::DestroyImage(*prevPrinter) : EndIf
If *prevScreen : Kroma::DestroyImage(*prevScreen) : EndIf
If *prevSprite : Kroma::DestroyImage(*prevSprite) : EndIf
If *prevImage : Kroma::DestroyImage(*prevImage) : EndIf
Kroma::DestroyFont(*tinyFont)
Kroma::DestroyFont(*cardFont)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Shutdown()
