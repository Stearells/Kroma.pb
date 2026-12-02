; ============================================================================
;  Kroma tests - fonts, measurement and text rendering
; ============================================================================

#TESTING_ASCII = 1

XIncludeFile "../Libs/Testing.pb-main/Testing.pbi"
XIncludeFile "../Kroma.pbi"
XIncludeFile "test_helpers.pbi"

Suite("Kroma / text")

Procedure KromaTextCountChannel(*img.Kroma::KImage, x0.i, y0.i, x1.i, y1.i, channel.i, threshold.i)
  Protected count.i = 0
  Protected x.i, y.i
  Protected px.l
  For y = y0 To y1 - 1
    For x = x0 To x1 - 1
      px = Kroma::GetPixel(*img, x, y)
      Select channel
        Case 0
          If Red(px) > threshold : count = count + 1 : EndIf
        Case 1
          If Green(px) > threshold : count = count + 1 : EndIf
        Case 2
          If Blue(px) > threshold : count = count + 1 : EndIf
      EndSelect
    Next
  Next
  ProcedureReturn count
EndProcedure

Test(FontLifecycle)
  Define *font = Kroma::NewFont("Arial", 14, Kroma::#KROMA_TEXT_BOLD)
  AssertNotNull(*font)
  Define info.Kroma::KFontInfo
  Assert(Kroma::FontInfo(*font, @info))
  AssertStrEqual(info\name, "Arial")
  AssertApproxEqual(info\size, 14.0, 0.001)
  AssertEqual(info\flags, Kroma::#KROMA_TEXT_BOLD)
  Assert(info\lineHeight > 0.0)
  Assert(info\ascent > 0.0)
  Assert(info\descent > 0.0)

  Define *clone = Kroma::CloneFont(*font)
  AssertNotNull(*clone)
  Assert(Kroma::FontInfo(*clone, @info))
  AssertStrEqual(info\name, "Arial")
  AssertApproxEqual(info\size, 14.0, 0.001)

  Define *anon = Kroma::NewFont("", 0)
  AssertNotNull(*anon)
  Assert(Kroma::FontInfo(*anon, @info))
  AssertStrEqual(info\name, "Arial")
  AssertApproxEqual(info\size, 12.0, 0.001)

  AssertEqual(Kroma::CloneFont(0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  AssertEqual(Kroma::FontInfo(0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)

  Assert(Kroma::DestroyFont(*clone))
  Assert(Kroma::DestroyFont(*anon))
  Assert(Kroma::DestroyFont(*font))
  AssertEqual(Kroma::DestroyFont(0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
EndTest(FontLifecycle)

Test(Measurement)
  Define *font = Kroma::NewFont("Arial", 14, 0)
  AssertNotNull(*font)

  Define sz.Kroma::KSize
  Assert(Kroma::MeasureText("Hello", @sz, *font))
  Assert(sz\width > 10.0)
  Assert(sz\height > 5.0)
  AssertEqual(Kroma::MeasureText("x", 0, *font), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)

  Define w.d = Kroma::MeasureTextWidth("Hello", *font)
  Define h.d = Kroma::MeasureTextHeight("Hello", *font)
  AssertApproxEqual(w, sz\width, 0.001)
  AssertApproxEqual(h, sz\height, 0.001)
  AssertApproxEqual(Kroma::MeasureTextWidth("", *font), 0.0, 0.001)
  Assert(Kroma::MeasureTextWidth("WWWW", *font) > Kroma::MeasureTextWidth("iiii", *font))

  Assert(Kroma::TextAscent(*font) > 0.0)
  Assert(Kroma::TextDescent(*font) >= 0.0)
  AssertApproxEqual(Kroma::TextAscent(*font) + Kroma::TextDescent(*font), h, 0.5)

  Define defW.d = Kroma::MeasureTextWidth("Hello", 0)
  Assert(defW > 0.0)
  Kroma::DestroyFont(*font)
EndTest(Measurement)

Test(DrawStringAndColor)
  Define *font = Kroma::NewFont("Arial", 14, 0)
  Define *img = Kroma::NewImage(160, 48, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  AssertEqual(Kroma::GetFont(*ctx), Kroma::GetFont())
  Assert(Kroma::SetFont(*font, *ctx))
  AssertEqual(Kroma::GetFont(*ctx), *font)

  Assert(Kroma::DrawString("Hello", 2, 2, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTestCountInk(*img, 0, 0, 80, 40, Kroma::#KROMA_BLACK) > 10)
  AssertEqual(KromaTestCountInk(*img, 120, 0, 160, 40, Kroma::#KROMA_BLACK), 0)

  Assert(Kroma::Clear(Kroma::#KROMA_BLACK, *ctx))
  Assert(Kroma::SetTextColor(Kroma::#KROMA_BLUE, *ctx))
  Assert(Kroma::DrawString("Blue", 2, 2, Kroma::#KROMA_CURRENT, *ctx))
  Assert(KromaTextCountChannel(*img, 0, 0, 110, 40, 2, 100) > 10)

  Assert(Kroma::Clear(Kroma::#KROMA_BLACK, *ctx))
  Assert(Kroma::SetTextAntialias(0, *ctx))
  Assert(Kroma::DrawString("Sharp", 2, 2, Kroma::#KROMA_GREEN, *ctx))
  Assert(KromaTextCountChannel(*img, 0, 0, 110, 40, 1, 100) > 10)
  Assert(Kroma::SetTextAntialias(1, *ctx))

  Assert(Kroma::DrawString("", 10, 10, Kroma::#KROMA_WHITE, *ctx))
  AssertEqual(Kroma::SetFont(0, *ctx), 1)
  AssertEqual(Kroma::GetFont(*ctx), Kroma::GetFont())
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
  Kroma::DestroyFont(*font)
EndTest(DrawStringAndColor)

Test(DrawStringRotated)
  Define *font = Kroma::NewFont("Arial", 14, 0)
  Define *img = Kroma::NewImage(120, 120, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Kroma::SetFont(*font, *ctx)
  Assert(Kroma::DrawStringRotated("Rotate", 40, 40, 0.0, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTestCountInk(*img, 0, 0, 120, 120, Kroma::#KROMA_BLACK) > 10)

  Assert(Kroma::Clear(Kroma::#KROMA_BLACK, *ctx))
  Assert(Kroma::DrawStringRotated("Rotate", 40, 40, 90.0, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTestCountInk(*img, 0, 0, 120, 120, Kroma::#KROMA_BLACK) > 10)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
  Kroma::DestroyFont(*font)
EndTest(DrawStringRotated)

Test(DrawStringBox)
  Define *font = Kroma::NewFont("Arial", 14, 0)
  Define *img = Kroma::NewImage(240, 120, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Kroma::SetFont(*font, *ctx)
  Define rc.Kroma::KRect
  Kroma::MakeRect(0, 0, 200, 40, @rc)
  Assert(Kroma::DrawStringBox("Hi", @rc, Kroma::#KROMA_ALIGN_LEFT, Kroma::#KROMA_VALIGN_TOP, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTextCountChannel(*img, 0, 0, 40, 40, 0, 100) > 0)

  Kroma::Clear(Kroma::#KROMA_BLACK, *ctx)
  Assert(Kroma::DrawStringBox("Hi", @rc, Kroma::#KROMA_ALIGN_RIGHT, Kroma::#KROMA_VALIGN_TOP, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTextCountChannel(*img, 140, 0, 200, 40, 0, 100) > 0)
  AssertEqual(KromaTextCountChannel(*img, 0, 0, 60, 40, 0, 100), 0)

  Kroma::Clear(Kroma::#KROMA_BLACK, *ctx)
  Assert(Kroma::DrawStringBox("Hi", @rc, Kroma::#KROMA_ALIGN_CENTER, Kroma::#KROMA_VALIGN_MIDDLE, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTextCountChannel(*img, 60, 0, 140, 40, 0, 100) > 0)

  Kroma::Clear(Kroma::#KROMA_BLACK, *ctx)
  Assert(Kroma::DrawStringBox("Hi", @rc, Kroma::#KROMA_ALIGN_LEFT, Kroma::#KROMA_VALIGN_BOTTOM, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTextCountChannel(*img, 0, 15, 60, 40, 0, 100) > 0)

  Kroma::Clear(Kroma::#KROMA_BLACK, *ctx)
  Assert(Kroma::DrawStringBox("Hi", @rc, Kroma::#KROMA_ALIGN_LEFT, Kroma::#KROMA_VALIGN_BASELINE, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTextCountChannel(*img, 0, 0, 60, 40, 0, 100) > 0)

  AssertEqual(Kroma::DrawStringBox("Hi", 0, 0, 0, Kroma::#KROMA_WHITE, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
  Kroma::DestroyFont(*font)
EndTest(DrawStringBox)

Test(DrawStringOnPath)
  Define *font = Kroma::NewFont("Arial", 12, 0)
  Define *img = Kroma::NewImage(220, 80, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Kroma::SetFont(*font, *ctx)
  Define *path = Kroma::NewPath()
  Kroma::PathMoveTo(*path, 10, 40)
  Kroma::PathLineTo(*path, 200, 40)
  Assert(Kroma::DrawStringOnPath("On a path", *path, 0.0, Kroma::#KROMA_WHITE, *ctx))
  Assert(KromaTestCountInk(*img, 0, 20, 220, 70, Kroma::#KROMA_BLACK) > 10)
  AssertEqual(Kroma::DrawStringOnPath("X", 0, 0.0, Kroma::#KROMA_WHITE, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  Kroma::FreePath(*path)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
  Kroma::DestroyFont(*font)
EndTest(DrawStringOnPath)

Test(FillStringUsesFillPaint)
  Define *font = Kroma::NewFont("Arial", 16, 0)
  Define *img = Kroma::NewImage(120, 48, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Kroma::SetFont(*font, *ctx)
  Assert(Kroma::SetFillColor(Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::FillString("Fill", 2, 2, *ctx))
  Assert(KromaTextCountChannel(*img, 0, 0, 100, 40, 0, 100) > 10)
  AssertEqual(KromaTextCountChannel(*img, 0, 0, 100, 40, 2, 100), 0)
  Assert(Kroma::FillString("", 2, 2, *ctx))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
  Kroma::DestroyFont(*font)
EndTest(FillStringUsesFillPaint)

Test(TextInvalidContext)
  AssertEqual(Kroma::SetTextColor(Kroma::#KROMA_RED, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::SetTextAlign(Kroma::#KROMA_ALIGN_LEFT, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::SetTextAntialias(1, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::SetFont(0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::GetFont(0), 0)
  AssertEqual(Kroma::DrawString("X", 0, 0, Kroma::#KROMA_WHITE, 0), 0)
  AssertEqual(Kroma::DrawStringOnPath("X", 0, 0.0, Kroma::#KROMA_WHITE, 0), 0)
  AssertEqual(Kroma::FillString("X", 0, 0, 0), 0)
EndTest(TextInvalidContext)

RunAll()
