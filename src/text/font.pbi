; ============================================================================
;  Kroma - font objects and text bitmap cache
; ============================================================================

Global g_kromaDefaultFont.__KFont
Global g_kromaDefaultFontWrap.KFont
Global g_kromaDefaultFontReady.i = 0
Global g_kromaMeasureImage.i = 0
Global g_kromaTextLock.i = CreateMutex()

Procedure.i __KFontCreate(name.s, size.d, flags.i)
  If size <= 0.0
    size = 12.0
  EndIf
  Protected *f.__KFont = AllocateStructure(__KFont)
  If *f = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected pbFlags.i = 0
  If flags & #KROMA_TEXT_BOLD      : pbFlags = pbFlags | #PB_Font_Bold : EndIf
  If flags & #KROMA_TEXT_ITALIC    : pbFlags = pbFlags | #PB_Font_Italic : EndIf
  If flags & #KROMA_TEXT_UNDERLINE : pbFlags = pbFlags | #PB_Font_Underline : EndIf
  If flags & #KROMA_TEXT_STRIKE    : pbFlags = pbFlags | #PB_Font_StrikeOut : EndIf
  If flags & #KROMA_TEXT_HQ        : pbFlags = pbFlags | #PB_Font_HighQuality : EndIf
  __KLockPB()
  Protected pbNo.i = LoadFont(#PB_Any, name, Int(size + 0.5), pbFlags)
  __KUnlockPB()
  If pbNo = 0
    FreeStructure(*f)
    ProcedureReturn __KError(#KROMA_ERROR_NOT_FOUND)
  EndIf
  *f\pbNo = pbNo
  *f\name = name
  *f\size = size
  *f\flags = flags
  *f\refCount = 1
  ProcedureReturn *f
EndProcedure

Procedure.i __KDefaultFont()
  If g_kromaDefaultFontReady
    ProcedureReturn @g_kromaDefaultFont
  EndIf
  If g_kromaTextLock : LockMutex(g_kromaTextLock) : EndIf
  If g_kromaDefaultFontReady = 0
    Protected *f.__KFont = AllocateStructure(__KFont)
    If *f
      __KLockPB()
      *f\pbNo = LoadFont(#PB_Any, "Arial", 16, 0)
      __KUnlockPB()
      *f\name = "Arial"
      *f\size = 16.0
      *f\flags = 0
      *f\refCount = 1
      CopyStructure(*f, @g_kromaDefaultFont, __KFont)
      FreeStructure(*f)
      g_kromaDefaultFontWrap\handle = @g_kromaDefaultFont
      g_kromaDefaultFontReady = 1
    EndIf
  EndIf
  If g_kromaTextLock : UnlockMutex(g_kromaTextLock) : EndIf
  ProcedureReturn @g_kromaDefaultFont
EndProcedure

Procedure.i __KFontInternal(*font.KFont)
  If *font = 0 Or *font\handle = 0
    ProcedureReturn __KDefaultFont()
  EndIf
  ProcedureReturn *font\handle
EndProcedure

Procedure.i NewFont(name.s, size.d, flags.i = 0)
  __KEnsureInit()
  If name = ""
    name = "Arial"
  EndIf
  Protected *f.__KFont = __KFontCreate(name, size, flags)
  If *f = 0
    ProcedureReturn 0
  EndIf
  Protected *w.KFont = AllocateStructure(KFont)
  If *w = 0
    __KLockPB()
    FreeFont(*f\pbNo)
    __KUnlockPB()
    FreeStructure(*f)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *w\handle = *f
  ProcedureReturn *w
EndProcedure

Procedure.i CloneFont(*font.KFont)
  If *font = 0 Or *font\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *src.__KFont = *font\handle
  ProcedureReturn NewFont(*src\name, *src\size, *src\flags)
EndProcedure

Procedure.i DestroyFont(*font.KFont)
  If *font = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If *font\handle
    Protected *f.__KFont = *font\handle
    If *f <> @g_kromaDefaultFont
      __KLockPB()
      If *f\pbNo > 0 And IsFont(*f\pbNo)
        FreeFont(*f\pbNo)
      EndIf
      __KUnlockPB()
      FreeStructure(*f)
    EndIf
  EndIf
  FreeStructure(*font)
  ProcedureReturn 1
EndProcedure

Procedure.i FontInfo(*font.KFont, *info.KFontInfo)
  Protected *f.__KFont = __KFontInternal(*font)
  If *info = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *info\name = *f\name
  *info\size = *f\size
  *info\flags = *f\flags
  Protected h.d = MeasureTextHeight("Ag", *font)
  *info\ascent = h * 0.8
  *info\descent = h * 0.2
  *info\lineHeight = h
  ProcedureReturn 1
EndProcedure

Procedure.d __KTextLineWidth(text.s, *f.__KFont)
  If text = ""
    ProcedureReturn 0.0
  EndIf
  If g_kromaTextLock : LockMutex(g_kromaTextLock) : EndIf
  If g_kromaMeasureImage = 0 Or Not IsImage(g_kromaMeasureImage)
    g_kromaMeasureImage = CreateImage(#PB_Any, 4, 4, 32, #PB_Image_Transparent)
  EndIf
  Protected result.d = 0.0
  If g_kromaMeasureImage
    If StartDrawing(ImageOutput(g_kromaMeasureImage))
      DrawingFont(FontID(*f\pbNo))
      result = TextWidth(text)
      StopDrawing()
    EndIf
  EndIf
  If g_kromaTextLock : UnlockMutex(g_kromaTextLock) : EndIf
  ProcedureReturn result
EndProcedure

Procedure.d __KTextLineHeight(*f.__KFont)
  If g_kromaTextLock : LockMutex(g_kromaTextLock) : EndIf
  If g_kromaMeasureImage = 0 Or Not IsImage(g_kromaMeasureImage)
    g_kromaMeasureImage = CreateImage(#PB_Any, 4, 4, 32, #PB_Image_Transparent)
  EndIf
  Protected result.d = *f\size * 1.4
  If g_kromaMeasureImage
    If StartDrawing(ImageOutput(g_kromaMeasureImage))
      DrawingFont(FontID(*f\pbNo))
      Protected th.i = TextHeight("Ag")
      If th > 0
        result = th
      EndIf
      StopDrawing()
    EndIf
  EndIf
  If g_kromaTextLock : UnlockMutex(g_kromaTextLock) : EndIf
  ProcedureReturn result
EndProcedure

Procedure.d MeasureTextWidth(text.s, *font.KFont = 0)
  Protected *f.__KFont = __KFontInternal(*font)
  If text = ""
    ProcedureReturn 0.0
  EndIf
  Protected width.d = 0.0
  Protected count.i = CountString(text, Chr(10))
  Protected i.i
  For i = 0 To count
    Protected line.s = StringField(text, i + 1, Chr(10))
    If i = count And Right(text, 1) = Chr(10)
      line = ""
    EndIf
    Protected w.d = __KTextLineWidth(line, *f)
    If w > width
      width = w
    EndIf
  Next
  ProcedureReturn width
EndProcedure

Procedure.d MeasureTextHeight(text.s, *font.KFont = 0)
  Protected *f.__KFont = __KFontInternal(*font)
  Protected lineH.d = __KTextLineHeight(*f)
  If text = ""
    ProcedureReturn lineH
  EndIf
  Protected lines.i = CountString(text, Chr(10)) + 1
  ProcedureReturn lineH * lines
EndProcedure

Procedure.d TextAscent(*font.KFont = 0)
  Protected *f.__KFont = __KFontInternal(*font)
  ProcedureReturn __KTextLineHeight(*f) * 0.8
EndProcedure

Procedure.d TextDescent(*font.KFont = 0)
  Protected *f.__KFont = __KFontInternal(*font)
  ProcedureReturn __KTextLineHeight(*f) * 0.2
EndProcedure

Procedure.i MeasureText(text.s, *out.KSize, *font.KFont = 0)
  If *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  *out\width = MeasureTextWidth(text, *font)
  *out\height = MeasureTextHeight(text, *font)
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  Text bitmap cache.  Each entry stores an 8-bit alpha coverage bitmap that
;  was produced by rendering the string with the native font engine.
; ----------------------------------------------------------------------------
Procedure.s __KTextKey(text.s, *f.__KFont)
  ProcedureReturn Str(*f\pbNo) + Chr(31) + StrD(*f\size, 2) + Chr(31) + Str(*f\flags) + Chr(31) + text
EndProcedure

Procedure __KTextCacheClear(*cache.__KTextCache)
  If *cache = 0
    ProcedureReturn
  EndIf
  Protected *node.__KTextBitmap = *cache\head
  Protected *next.__KTextBitmap
  While *node
    *next = *node\next
    If *node\alpha
      FreeMemory(*node\alpha)
    EndIf
    FreeStructure(*node)
    *node = *next
  Wend
  *cache\head = 0
  *cache\count = 0
  *cache\bytes = 0
EndProcedure

Procedure.i __KTextGetBitmap(*ctx.__KContext, text.s, *font.__KFont, *outW.__KIntRef, *outH.__KIntRef)
  If text = "" Or *font = 0
    If *outW : *outW\value = 0 : EndIf
    If *outH : *outH\value = 0 : EndIf
    ProcedureReturn 0
  EndIf
  If *ctx = 0
    ProcedureReturn 0
  EndIf
  If *ctx\textCache = 0
    *ctx\textCache = AllocateStructure(__KTextCache)
    If *ctx\textCache = 0
      ProcedureReturn 0
    EndIf
  EndIf

  Protected key.s = __KTextKey(text, *font)
  Protected *node.__KTextBitmap = *ctx\textCache\head
  While *node
    If *node\key = key
      If *outW : *outW\value = *node\width : EndIf
      If *outH : *outH\value = *node\height : EndIf
      ProcedureReturn *node\alpha
    EndIf
    *node = *node\next
  Wend

  ; Measure the string with the native engine.
  If g_kromaTextLock : LockMutex(g_kromaTextLock) : EndIf
  If g_kromaMeasureImage = 0 Or Not IsImage(g_kromaMeasureImage)
    g_kromaMeasureImage = CreateImage(#PB_Any, 4, 4, 32, #PB_Image_Transparent)
  EndIf
  Protected tw.i = 0, th.i = 0
  If g_kromaMeasureImage
    If StartDrawing(ImageOutput(g_kromaMeasureImage))
      DrawingFont(FontID(*font\pbNo))
      tw = TextWidth(text)
      th = TextHeight(text)
      StopDrawing()
    EndIf
  EndIf

  If tw < 1 : tw = 1 : EndIf
  If th < 1 : th = 1 : EndIf

  Protected pbImg.i = CreateImage(#PB_Any, tw, th, 32, #PB_Image_Transparent)
  Protected *alpha = 0
  If pbImg
    If StartDrawing(ImageOutput(pbImg))
      DrawingMode(#PB_2DDrawing_AlphaBlend)
      DrawingFont(FontID(*font\pbNo))
      FrontColor(RGBA(255, 255, 255, 255))
      DrawText(0, 0, text)
      Protected pitch.i = DrawingBufferPitch()
      Protected *buf = DrawingBuffer()
      Protected fmt.i = DrawingBufferPixelFormat()
      Protected reversed.i = Bool((fmt & #PB_PixelFormat_ReversedY) <> 0)
      *alpha = AllocateMemory(IntQ(tw) * IntQ(th))
      If *alpha
        Protected *dst.__KByteBuf = *alpha
        Protected x.i, y.i, sy.i, v.q, a.i, rr.i, gg.i, bb.i
        For y = 0 To th - 1
          If reversed
            sy = th - 1 - y
          Else
            sy = y
          EndIf
          Protected *row = *buf + IntQ(sy) * IntQ(pitch)
          For x = 0 To tw - 1
            ; The native text engine writes an opaque rectangle whose RGB
            ; holds the antialiased coverage.  Derive the mask from luminance
            ; instead of the alpha channel, which stays fully opaque.
            v = PeekL(*row + x * 4) & $FFFFFFFF
            rr = v & $FF
            gg = (v >> 8) & $FF
            bb = (v >> 16) & $FF
            a = (rr * 299 + gg * 587 + bb * 114) / 1000
            *dst\v[y * tw + x] = a
          Next
        Next
      EndIf
      StopDrawing()
    EndIf
    FreeImage(pbImg)
  EndIf
  If g_kromaTextLock : UnlockMutex(g_kromaTextLock) : EndIf

  If *alpha = 0
    If *outW : *outW\value = 0 : EndIf
    If *outH : *outH\value = 0 : EndIf
    ProcedureReturn 0
  EndIf

  ; Evict the cache when it grows too large.
  If *ctx\textCache\count >= #__K_TEXT_CACHE_MAX_ENTRIES Or *ctx\textCache\bytes + IntQ(tw) * IntQ(th) > #__K_TEXT_CACHE_MAX_BYTES
    __KTextCacheClear(*ctx\textCache)
  EndIf

  *node = AllocateStructure(__KTextBitmap)
  If *node = 0
    FreeMemory(*alpha)
    ProcedureReturn 0
  EndIf
  *node\key = key
  *node\width = tw
  *node\height = th
  *node\alpha = *alpha
  *node\next = *ctx\textCache\head
  *ctx\textCache\head = *node
  *ctx\textCache\count = *ctx\textCache\count + 1
  *ctx\textCache\bytes = *ctx\textCache\bytes + IntQ(tw) * IntQ(th)

  If *outW : *outW\value = tw : EndIf
  If *outH : *outH\value = th : EndIf
  ProcedureReturn *alpha
EndProcedure
