; ============================================================================
;  Kroma test helpers
;
;  Included by every test program. Keeps the suite deterministic: file based
;  tests write into the out folder next to the test executable, regardless of
;  the shell working directory.
; ============================================================================

Procedure.s KromaTestOutDir()
  ProcedureReturn GetPathPart(ProgramFilename()) + "out"
EndProcedure

Procedure KromaTestInit()
  CreateDirectory(KromaTestOutDir())
EndProcedure

Procedure.s KromaTestPath(name.s)
  ProcedureReturn KromaTestOutDir() + "/" + name
EndProcedure

; Number of pixels in the rectangle whose red channel is below a threshold.
Procedure KromaTestCountDark(*img.Kroma::KImage, x0.i, y0.i, x1.i, y1.i, maxRed.i = 128)
  Protected count.i = 0
  Protected x.i, y.i
  For y = y0 To y1 - 1
    For x = x0 To x1 - 1
      If Red(Kroma::GetPixel(*img, x, y)) < maxRed
        count = count + 1
      EndIf
    Next
  Next
  ProcedureReturn count
EndProcedure

; True when every pixel in the rectangle equals color.
Procedure KromaTestRectEquals(*img.Kroma::KImage, x0.i, y0.i, x1.i, y1.i, color.l)
  Protected x.i, y.i
  For y = y0 To y1 - 1
    For x = x0 To x1 - 1
      If Not Kroma::ColorEqual(Kroma::GetPixel(*img, x, y), color)
        ProcedureReturn 0
      EndIf
    Next
  Next
  ProcedureReturn 1
EndProcedure

; Number of pixels in the rectangle exactly equal to color (alpha aware).
Procedure KromaTestCountColor(*img.Kroma::KImage, x0.i, y0.i, x1.i, y1.i, color.l)
  Protected count.i = 0
  Protected x.i, y.i
  For y = y0 To y1 - 1
    For x = x0 To x1 - 1
      If Kroma::ColorEqual(Kroma::GetPixel(*img, x, y), color)
        count = count + 1
      EndIf
    Next
  Next
  ProcedureReturn count
EndProcedure

; Number of pixels in the rectangle not equal to background.
Procedure KromaTestCountInk(*img.Kroma::KImage, x0.i, y0.i, x1.i, y1.i, background.l)
  Protected count.i = 0
  Protected x.i, y.i
  For y = y0 To y1 - 1
    For x = x0 To x1 - 1
      If Not Kroma::ColorEqual(Kroma::GetPixel(*img, x, y), background)
        count = count + 1
      EndIf
    Next
  Next
  ProcedureReturn count
EndProcedure

; True when at least one pixel in the rectangle equals color.
Procedure KromaTestHasColor(*img.Kroma::KImage, x0.i, y0.i, x1.i, y1.i, color.l)
  ProcedureReturn Bool(KromaTestCountColor(*img, x0, y0, x1, y1, color) > 0)
EndProcedure
