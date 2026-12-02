; ============================================================================
;  Kroma tests - native outputs: image, canvas, window, sprite, screen, printer
; ============================================================================

#TESTING_ASCII = 1

XIncludeFile "../Libs/Testing.pb-main/Testing.pbi"
XIncludeFile "../Kroma.pbi"
XIncludeFile "test_helpers.pbi"

Suite("Kroma / output")

Test(OutputImageBackend)
  Define pb.i = CreateImage(#PB_Any, 32, 32, 32, #Black)
  Assert(pb <> 0)
  Define *ctx = Kroma::BeginImageOutput(pb, 32, 32)
  AssertNotNull(*ctx)
  AssertEqual(Kroma::ContextWidth(*ctx), 32)
  AssertEqual(Kroma::ContextHeight(*ctx), 32)
  Assert(Kroma::FillRect(0, 0, 16, 16, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::Present(*ctx))
  Assert(Kroma::Flush(*ctx))
  Assert(Kroma::Finish(*ctx))
  Assert(StartDrawing(ImageOutput(pb)))
  AssertEqual(Red(Point(8, 8)), 255)
  AssertEqual(Green(Point(8, 8)), 0)
  StopDrawing()
  FreeImage(pb)
EndTest(OutputImageBackend)

Test(OutputImageKindAndOffset)
  Define pb.i = CreateImage(#PB_Any, 32, 32, 32, #Black)
  Define *ctx = Kroma::BeginOutput(pb, 32, 32, Kroma::#KROMA_OUTPUT_IMAGE)
  AssertNotNull(*ctx)
  Assert(Kroma::SetOutputOffset(4, 4, *ctx))
  Assert(Kroma::SetOutputAlpha(1, *ctx))
  Assert(Kroma::SetOutputSmoothing(1, *ctx))
  Assert(Kroma::FillRect(0, 0, 8, 8, Kroma::#KROMA_GREEN, *ctx))
  Assert(Kroma::Present(*ctx))
  Assert(Kroma::Finish(*ctx))
  Assert(StartDrawing(ImageOutput(pb)))
  AssertEqual(Green(Point(6, 6)), 255)
  AssertEqual(Green(Point(0, 0)), 0)
  StopDrawing()
  FreeImage(pb)

  Define *ctx2 = Kroma::BeginOutput(0, 16, 16, 99)
  AssertNotNull(*ctx2)
  Assert(Kroma::FillRect(0, 0, 4, 4, Kroma::#KROMA_RED, *ctx2))
  Assert(Kroma::Present(*ctx2))
  Assert(Kroma::Finish(*ctx2))
EndTest(OutputImageKindAndOffset)

Test(InvalidTargets)
  AssertEqual(Kroma::BeginWindow(9999, 32, 32), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::BeginCanvas(9999, 32, 32), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::BeginTexture(0, 0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::BeginImageOutput(0, 32, 32), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::BeginScreen(32, 32), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::BeginPrinter(0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::BeginOutput(0, 0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::Present(0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::Flush(0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::Finish(0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
EndTest(InvalidTargets)

Test(PrinterWithoutPrinter)
  Define *ctx = Kroma::BeginPrinter(64, 64)
  AssertNotNull(*ctx)
  AssertEqual(Kroma::ContextWidth(*ctx), 64)
  Assert(Kroma::FillRect(0, 0, 16, 16, Kroma::#KROMA_RED, *ctx))
  AssertEqual(Kroma::Present(*ctx), 0)
  Assert(Kroma::Finish(*ctx))
EndTest(PrinterWithoutPrinter)

Test(WindowAndCanvasBackend)
  Define win.i = OpenWindow(#PB_Any, 0, 0, 64, 64, "Kroma output", #PB_Window_Invisible)
  Assert(win <> 0)
  CanvasGadget(0, 0, 0, 64, 64)
  Define *ctx = Kroma::BeginCanvas(0, 64, 64)
  AssertNotNull(*ctx)
  Assert(Kroma::FillRect(0, 0, 32, 32, Kroma::#KROMA_GREEN, *ctx))
  Assert(Kroma::Present(*ctx))
  Assert(Kroma::Finish(*ctx))
  Assert(StartDrawing(CanvasOutput(0)))
  AssertEqual(Green(Point(8, 8)), 255)
  StopDrawing()

  *ctx = Kroma::BeginWindow(win, 64, 64)
  AssertNotNull(*ctx)
  Assert(Kroma::FillRect(0, 0, 16, 16, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::Present(*ctx))
  Assert(Kroma::Finish(*ctx))
  CloseWindow(win)
EndTest(WindowAndCanvasBackend)

Test(ScreenAndSpriteBackend)
  If Not InitSprite()
    SkipTest("sprite subsystem unavailable")
  EndIf
  Define win.i = OpenWindow(#PB_Any, 0, 0, 128, 128, "Kroma screen", #PB_Window_Invisible)
  If win = 0
    SkipTest("window creation failed")
  EndIf
  If Not OpenWindowedScreen(WindowID(win), 0, 0, 128, 128, 0, 0, 0)
    CloseWindow(win)
    SkipTest("windowed screen unavailable")
  EndIf

  Define spr.i = CreateSprite(#PB_Any, 32, 32)
  Assert(spr <> 0)
  AssertEqual(Kroma::BeginSprite(9999, 32, 32), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  Define *ctx = Kroma::BeginSprite(spr, 32, 32)
  AssertNotNull(*ctx)
  Assert(Kroma::FillRect(0, 0, 16, 16, Kroma::#KROMA_YELLOW, *ctx))
  Assert(Kroma::Present(*ctx))
  Assert(Kroma::Finish(*ctx))
  Assert(StartDrawing(SpriteOutput(spr)))
  AssertEqual(Red(Point(8, 8)), 255)
  AssertEqual(Green(Point(8, 8)), 255)
  StopDrawing()

  *ctx = Kroma::BeginScreen(64, 64)
  AssertNotNull(*ctx)
  Assert(Kroma::FillRect(0, 0, 16, 16, Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::Present(*ctx))
  Assert(Kroma::Finish(*ctx))

  CloseScreen()
  CloseWindow(win)
EndTest(ScreenAndSpriteBackend)

Test(TextureBackend)
  If Not InitEngine3D()
    SkipTest("3D engine unavailable")
  EndIf
  If Not InitSprite()
    SkipTest("sprite subsystem unavailable")
  EndIf
  Define win.i = OpenWindow(#PB_Any, 0, 0, 128, 128, "Kroma texture", #PB_Window_Invisible)
  If win = 0
    SkipTest("window creation failed")
  EndIf
  If Not OpenWindowedScreen(WindowID(win), 0, 0, 128, 128, 0, 0, 0)
    CloseWindow(win)
    SkipTest("windowed screen unavailable")
  EndIf

  Define tex.i = CreateTexture(#PB_Any, 32, 32)
  If tex = 0
    CloseScreen()
    CloseWindow(win)
    SkipTest("texture creation failed")
  EndIf
  Define *ctx = Kroma::BeginTexture(tex, 32, 32)
  AssertNotNull(*ctx)
  Assert(Kroma::FillRect(0, 0, 16, 16, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::Present(*ctx))
  Assert(Kroma::Finish(*ctx))
  AssertEqual(Kroma::BeginTexture(9999, 32, 32), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  CloseScreen()
  CloseWindow(win)
EndTest(TextureBackend)

RunAll()
