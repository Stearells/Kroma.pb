; ============================================================================
;  Kroma - native output backends
;
;  Every context renders into its own software surface.  Flushing converts the
;  surface to a 32-bit PureBasic mirror image and blits that mirror into the
;  selected native output.
; ============================================================================

Procedure.i __KSyncOutput(*ctx.__KContext)
  If *ctx = 0 Or *ctx\img = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  If *ctx\outputKind = #KROMA_OUTPUT_IMAGE And *ctx\outputID = -1
    ; The context renders directly into the caller's KImage.
    ProcedureReturn 1
  EndIf
  If Not __KSyncImageToPB(*ctx\img, *ctx)
    ProcedureReturn 0
  EndIf
  Protected pb.i = *ctx\img\pbImage
  If pb = 0
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected ox.i = Int(*ctx\outputOffsetX)
  Protected oy.i = Int(*ctx\outputOffsetY)
  Protected ok.i = 0

  __KLockPB()
  Select *ctx\outputKind
    Case #KROMA_OUTPUT_IMAGE
      If *ctx\outputID >= 0 And IsImage(*ctx\outputID)
        If StartDrawing(ImageOutput(*ctx\outputID))
          DrawingMode(#PB_2DDrawing_Default)
          DrawImage(ImageID(pb), ox, oy)
          StopDrawing()
          ok = 1
        EndIf
      EndIf
    Case #KROMA_OUTPUT_WINDOW
      If IsWindow(*ctx\outputID)
        If StartDrawing(WindowOutput(*ctx\outputID))
          DrawingMode(#PB_2DDrawing_AlphaBlend)
          DrawImage(ImageID(pb), ox, oy)
          StopDrawing()
          ok = 1
        EndIf
      EndIf
    Case #KROMA_OUTPUT_CANVAS
      If IsGadget(*ctx\outputID)
        If GadgetType(*ctx\outputID) = #PB_GadgetType_Canvas
          If StartDrawing(CanvasOutput(*ctx\outputID))
            DrawingMode(#PB_2DDrawing_AlphaBlend)
            DrawImage(ImageID(pb), ox, oy)
            StopDrawing()
            ok = 1
          EndIf
        EndIf
      EndIf
    Case #KROMA_OUTPUT_SPRITE
      If IsSprite(*ctx\outputID)
        If StartDrawing(SpriteOutput(*ctx\outputID))
          DrawingMode(#PB_2DDrawing_AlphaBlend)
          DrawImage(ImageID(pb), ox, oy)
          StopDrawing()
          ok = 1
        EndIf
      EndIf
    Case #KROMA_OUTPUT_SCREEN
      If ScreenWidth() > 0
        If StartDrawing(ScreenOutput())
          DrawingMode(#PB_2DDrawing_AlphaBlend)
          DrawImage(ImageID(pb), ox, oy)
          StopDrawing()
          ok = 1
        EndIf
      EndIf
    Case #KROMA_OUTPUT_PRINTER
      If PrinterOutput() <> 0
        If StartDrawing(PrinterOutput())
          DrawingMode(#PB_2DDrawing_Default)
          DrawImage(ImageID(pb), ox, oy)
          StopDrawing()
          ok = 1
        EndIf
      EndIf
    Case #KROMA_OUTPUT_TEXTURE
      If StartDrawing(TextureOutput(*ctx\outputID))
        DrawingMode(#PB_2DDrawing_AlphaBlend)
        DrawImage(ImageID(pb), ox, oy)
        StopDrawing()
        ok = 1
      EndIf
    Default
      ok = 1
  EndSelect
  __KUnlockPB()
  ProcedureReturn ok
EndProcedure

Procedure.i __KPBBeginImage(imageNo.i)
  If Not IsImage(imageNo)
    ProcedureReturn 0
  EndIf
  __KLockPB()
  ProcedureReturn Bool(StartDrawing(ImageOutput(imageNo)))
EndProcedure

Procedure __KPBEndImage()
  StopDrawing()
  __KUnlockPB()
EndProcedure
