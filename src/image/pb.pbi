; ============================================================================
;  Kroma - native PureBasic image interoperability
; ============================================================================

Procedure.i __KSyncImageToPB(*img.__KImage, *ctx.__KContext)
  If Not __KImageValid(*img)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  __KLockPB()
  If *img\pbImage <= 0 Or *img\pbWidth <> *img\width Or *img\pbHeight <> *img\height
    If *img\pbImage > 0 And IsImage(*img\pbImage)
      FreeImage(*img\pbImage)
    EndIf
    *img\pbImage = CreateImage(#PB_Any, *img\width, *img\height, 32, #PB_Image_Transparent)
    If *img\pbImage = 0
      __KUnlockPB()
      ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
    EndIf
    *img\pbWidth = *img\width
    *img\pbHeight = *img\height
  EndIf

  If Not StartDrawing(ImageOutput(*img\pbImage))
    __KUnlockPB()
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected pitch.i = DrawingBufferPitch()
  Protected *dst = DrawingBuffer()
  Protected fmt.i = DrawingBufferPixelFormat()
  Protected swap.i = Bool((fmt & #PB_PixelFormat_32Bits_BGR) <> 0)
  Protected reversed.i = Bool((fmt & #PB_PixelFormat_ReversedY) <> 0)
  Protected opaque.i = 0
  If *ctx
    opaque = 1 - *ctx\outputAlpha
  EndIf

  Protected *src.__KLongBuf = *img\pixels
  Protected x.i, y.i, dy.i, sy.i
  Protected c.l, r.i, g.i, b.i, a.i, d.l
  For y = 0 To *img\height - 1
    If reversed
      dy = *img\height - 1 - y
    Else
      dy = y
    EndIf
    sy = y * *img\stride
    Protected *row = *dst + IntQ(dy) * IntQ(pitch)
    For x = 0 To *img\width - 1
      c = *src\v[sy + x]
      r = c & $FF
      g = (c >> 8) & $FF
      b = (c >> 16) & $FF
      a = (c >> 24) & $FF
      If Not opaque
        a = 255
      EndIf
      If swap
        d = (a << 24) | (r << 16) | (g << 8) | b
      Else
        d = (a << 24) | (b << 16) | (g << 8) | r
      EndIf
      PokeL(*row + x * 4, d)
    Next
  Next
  StopDrawing()
  __KUnlockPB()
  ProcedureReturn 1
EndProcedure

Procedure.i __KSyncPBToImage(*img.__KImage, imageNo.i)
  If Not __KImageValid(*img)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If Not IsImage(imageNo)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  __KLockPB()
  If Not StartDrawing(ImageOutput(imageNo))
    __KUnlockPB()
    ProcedureReturn __KError(#KROMA_ERROR_STATE)
  EndIf
  Protected pitch.i = DrawingBufferPitch()
  Protected *src = DrawingBuffer()
  Protected fmt.i = DrawingBufferPixelFormat()
  Protected swap.i = Bool((fmt & #PB_PixelFormat_32Bits_BGR) <> 0)
  Protected reversed.i = Bool((fmt & #PB_PixelFormat_ReversedY) <> 0)
  Protected *dst.__KLongBuf = *img\pixels
  Protected x.i, y.i, sy.i, dy.i
  Protected d.l, r.i, g.i, b.i, a.i, c.l
  For y = 0 To *img\height - 1
    If reversed
      sy = *img\height - 1 - y
    Else
      sy = y
    EndIf
    Protected *row = *src + IntQ(sy) * IntQ(pitch)
    dy = y * *img\stride
    For x = 0 To *img\width - 1
      d = PeekL(*row + x * 4)
      a = (d >> 24) & $FF
      If swap
        r = (d >> 16) & $FF
        g = (d >> 8) & $FF
        b = d & $FF
      Else
        r = d & $FF
        g = (d >> 8) & $FF
        b = (d >> 16) & $FF
      EndIf
      c = (a << 24) | (b << 16) | (g << 8) | r
      *dst\v[dy + x] = c
    Next
  Next
  StopDrawing()
  __KUnlockPB()
  ProcedureReturn 1
EndProcedure

Procedure.i NewImageFromPB(pbImage.i)
  __KEnsureInit()
  If Not IsImage(pbImage)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected w.i = ImageWidth(pbImage)
  Protected h.i = ImageHeight(pbImage)
  If w <= 0 Or h <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = __KCreateImageRaw(w, h, 32, 0)
  If *internal = 0
    ProcedureReturn 0
  EndIf
  If Not __KSyncPBToImage(*internal, pbImage)
    __KReleaseImage(*internal)
    ProcedureReturn 0
  EndIf
  Protected *wrapper.KImage = __KNewWrapper(*internal)
  If *wrapper = 0
    __KReleaseImage(*internal)
    ProcedureReturn 0
  EndIf
  ProcedureReturn *wrapper
EndProcedure

Procedure.i CopyFromPBImage(pbImage.i)
  ProcedureReturn NewImageFromPB(pbImage)
EndProcedure

Procedure.i CopyToPBImage(*img.KImage, pbImage.i = -1)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  If pbImage = -1
    __KLockPB()
    pbImage = CreateImage(#PB_Any, *internal\width, *internal\height, 32, #PB_Image_Transparent)
    __KUnlockPB()
    If pbImage = 0
      ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
    EndIf
  ElseIf Not IsImage(pbImage)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If Not __KSyncImageToPB(*internal, 0)
    ProcedureReturn 0
  EndIf
  ; Copy from the internal mirror to the caller supplied image.
  If *internal\pbImage <> pbImage
    __KLockPB()
    If StartDrawing(ImageOutput(pbImage))
      Protected pitch.i = DrawingBufferPitch()
      Protected *dst = DrawingBuffer()
      Protected fmt.i = DrawingBufferPixelFormat()
      Protected swap.i = Bool((fmt & #PB_PixelFormat_32Bits_BGR) <> 0)
      Protected reversed.i = Bool((fmt & #PB_PixelFormat_ReversedY) <> 0)
      Protected *mirror.__KLongBuf = *internal\pixels
      Protected w.i = *internal\width
      Protected h.i = *internal\height
      If w > ImageWidth(pbImage) : w = ImageWidth(pbImage) : EndIf
      If h > ImageHeight(pbImage) : h = ImageHeight(pbImage) : EndIf
      Protected x.i, y.i, dy.i, c.l, r.i, g.i, b.i, a.i
      For y = 0 To h - 1
        If reversed
          dy = h - 1 - y
        Else
          dy = y
        EndIf
        Protected *row = *dst + IntQ(dy) * IntQ(pitch)
        For x = 0 To w - 1
          c = *mirror\v[y * *internal\stride + x]
          r = c & $FF
          g = (c >> 8) & $FF
          b = (c >> 16) & $FF
          a = (c >> 24) & $FF
          Protected d.l
          If swap
            d = (a << 24) | (r << 16) | (g << 8) | b
          Else
            d = (a << 24) | (b << 16) | (g << 8) | r
          EndIf
          PokeL(*row + x * 4, d)
        Next
      Next
      StopDrawing()
    EndIf
    __KUnlockPB()
  EndIf
  ProcedureReturn pbImage
EndProcedure
