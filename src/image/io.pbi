; ============================================================================
;  Kroma - image file and memory codecs
; ============================================================================

Procedure.i __KPluginFromFormat(format.i, path.s)
  Protected f.i = format
  If f = #KROMA_FORMAT_AUTO
    Protected ext.s = LCase(GetExtensionPart(path))
    Select ext
      Case "bmp"  : f = #KROMA_FORMAT_BMP
      Case "png"  : f = #KROMA_FORMAT_PNG
      Case "jpg", "jpeg" : f = #KROMA_FORMAT_JPEG
      Case "jp2", "j2k"  : f = #KROMA_FORMAT_JPEG2000
      Case "gif"  : f = #KROMA_FORMAT_GIF
      Case "tga"  : f = #KROMA_FORMAT_TGA
      Case "tif", "tiff" : f = #KROMA_FORMAT_TIFF
      Case "ico"  : f = #KROMA_FORMAT_ICO
      Default     : f = #KROMA_FORMAT_PNG
    EndSelect
  EndIf
  Select f
    Case #KROMA_FORMAT_BMP      : ProcedureReturn #PB_ImagePlugin_BMP
    Case #KROMA_FORMAT_PNG      : ProcedureReturn #PB_ImagePlugin_PNG
    Case #KROMA_FORMAT_JPEG     : ProcedureReturn #PB_ImagePlugin_JPEG
    Case #KROMA_FORMAT_JPEG2000 : ProcedureReturn #PB_ImagePlugin_JPEG2000
    Case #KROMA_FORMAT_GIF      : ProcedureReturn #PB_ImagePlugin_PNG
    Case #KROMA_FORMAT_TGA      : ProcedureReturn #PB_ImagePlugin_PNG
    Case #KROMA_FORMAT_TIFF     : ProcedureReturn #PB_ImagePlugin_PNG
    Case #KROMA_FORMAT_ICO      : ProcedureReturn #PB_ImagePlugin_PNG
  EndSelect
  ProcedureReturn #PB_ImagePlugin_PNG
EndProcedure

Procedure.i LoadImageFile(path.s)
  __KEnsureInit()
  If path = ""
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If FileSize(path) < 0
    ProcedureReturn __KError(#KROMA_ERROR_NOT_FOUND)
  EndIf
  __KLockPB()
  Protected pb.i = LoadImage(#PB_Any, path)
  __KUnlockPB()
  If pb = 0
    ProcedureReturn __KError(#KROMA_ERROR_DECODE)
  EndIf
  Protected result.i = NewImageFromPB(pb)
  __KLockPB()
  FreeImage(pb)
  __KUnlockPB()
  If result = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn result
EndProcedure

Procedure.i LoadImageMemory(*buffer, size.i)
  __KEnsureInit()
  If *buffer = 0 Or size <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  __KLockPB()
  Protected pb.i = CatchImage(#PB_Any, *buffer, size)
  __KUnlockPB()
  If pb = 0
    ProcedureReturn __KError(#KROMA_ERROR_DECODE)
  EndIf
  Protected result.i = NewImageFromPB(pb)
  __KLockPB()
  FreeImage(pb)
  __KUnlockPB()
  ProcedureReturn result
EndProcedure

Procedure.i SaveImageFile(*img.KImage, path.s, format.i = #KROMA_FORMAT_AUTO, quality.i = 7)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If path = ""
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockPB()
  Protected pb.i = CreateImage(#PB_Any, *internal\width, *internal\height, 32, #PB_Image_Transparent)
  __KUnlockPB()
  If pb = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  CopyToPBImage(*img, pb)
  Protected plugin.i = __KPluginFromFormat(format, path)
  __KLockPB()
  Protected ok.i = SaveImage(pb, path, plugin, quality)
  FreeImage(pb)
  __KUnlockPB()
  If Not ok
    ProcedureReturn __KError(#KROMA_ERROR_ENCODE)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i EncodeImageToMemory(*img.KImage, format.i = #KROMA_FORMAT_PNG, quality.i = 7, *size.KIntRef = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockPB()
  Protected pb.i = CreateImage(#PB_Any, *internal\width, *internal\height, 32, #PB_Image_Transparent)
  __KUnlockPB()
  If pb = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  CopyToPBImage(*img, pb)
  Protected plugin.i = __KPluginFromFormat(format, "")
  __KLockPB()
  Protected *buffer = EncodeImage(pb, plugin, quality)
  FreeImage(pb)
  __KUnlockPB()
  If *buffer = 0
    ProcedureReturn __KError(#KROMA_ERROR_ENCODE)
  EndIf
  If *size
    *size\value = MemorySize(*buffer)
  EndIf
  ProcedureReturn *buffer
EndProcedure

Procedure FreeEncodedMemory(*buffer)
  If *buffer
    FreeMemory(*buffer)
  EndIf
EndProcedure
