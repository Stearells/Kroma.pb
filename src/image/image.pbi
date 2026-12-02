; ============================================================================
;  Kroma - image object and pixel operations
; ============================================================================

Procedure.i __KImageValid(*img.__KImage)
  If *img = 0
    ProcedureReturn 0
  EndIf
  If *img\pixels = 0 Or *img\width <= 0 Or *img\height <= 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KCreateImageRaw(width.i, height.i, depth.i, color.l)
  If width <= 0 Or height <= 0 Or width > 65536 Or height > 65536
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected bytes.q = IntQ(width) * IntQ(height) * 4
  If bytes <= 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *img.__KImage = AllocateStructure(__KImage)
  If *img = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *img\pixels = AllocateMemory(bytes)
  If *img\pixels = 0
    FreeStructure(*img)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *img\width = width
  *img\height = height
  *img\stride = width
  *img\depth = depth
  If depth = 32
    *img\flags = #__K_IMAGE_HAS_ALPHA
  Else
    *img\flags = 0
  EndIf
  *img\refCount = 1
  *img\lock = CreateMutex()
  *img\pbImage = -1
  *img\format = #KROMA_FORMAT_AUTO
  *img\frames = 1

  color = __KNormalizeColor(color)
  Protected i.i
  If color = 0
    FillMemory(*img\pixels, bytes, 0)
  Else
    Protected *buf.__KLongBuf = *img\pixels
    Protected count.q = IntQ(width) * IntQ(height)
    For i = 0 To count - 1
      *buf\v[i] = color
    Next
  EndIf
  ProcedureReturn *img
EndProcedure

Procedure.i __KNewWrapper(*internal.__KImage)
  If *internal = 0
    ProcedureReturn 0
  EndIf
  Protected *wrapper.KImage = AllocateStructure(KImage)
  If *wrapper = 0
    __KError(#KROMA_ERROR_OUT_OF_MEMORY)
    ProcedureReturn 0
  EndIf
  *wrapper\handle = *internal
  ProcedureReturn *wrapper
EndProcedure

Procedure.i NewImage(width.i, height.i, color.l = #KROMA_TRANSPARENT)
  __KEnsureInit()
  Protected *internal.__KImage = __KCreateImageRaw(width, height, 32, color)
  If *internal = 0
    ProcedureReturn 0
  EndIf
  Protected *wrapper.KImage = __KNewWrapper(*internal)
  If *wrapper = 0
    __KReleaseImage(*internal)
    ProcedureReturn 0
  EndIf
  ProcedureReturn *wrapper
EndProcedure

Procedure.i RetainImage(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  If Not __KImageValid(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  __KRetainImage(*internal)
  ProcedureReturn __KNewWrapper(*internal)
EndProcedure

Procedure.i __KRetainImage(*img.__KImage)
  If *img = 0
    ProcedureReturn 0
  EndIf
  If *img\lock
    LockMutex(*img\lock)
  EndIf
  *img\refCount = *img\refCount + 1
  If *img\lock
    UnlockMutex(*img\lock)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KReleaseImage(*img.__KImage)
  If *img = 0
    ProcedureReturn 0
  EndIf
  Protected freeIt.i = 0
  If *img\lock
    LockMutex(*img\lock)
  EndIf
  *img\refCount = *img\refCount - 1
  If *img\refCount <= 0
    freeIt = 1
  EndIf
  If *img\lock
    UnlockMutex(*img\lock)
  EndIf
  If freeIt
    If *img\pixels
      FreeMemory(*img\pixels)
    EndIf
    If *img\lock
      FreeMutex(*img\lock)
    EndIf
    FreeStructure(*img)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i DestroyImage(*img.KImage)
  If *img = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If *img\handle
    __KReleaseImage(*img\handle)
  EndIf
  FreeStructure(*img)
  ProcedureReturn 1
EndProcedure

Procedure.i CloneImage(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *src.__KImage = *img\handle
  If Not __KImageValid(*src)
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  __KLockImage(*src)
  Protected *dst.__KImage = __KCreateImageRaw(*src\width, *src\height, *src\depth, 0)
  If *dst
    CopyMemory(*src\pixels, *dst\pixels, IntQ(*src\width) * IntQ(*src\height) * 4)
    *dst\flags = *src\flags
    *dst\format = *src\format
    *dst\frames = *src\frames
  EndIf
  __KUnlockImage(*src)
  If *dst = 0
    ProcedureReturn 0
  EndIf
  Protected *wrapper.KImage = __KNewWrapper(*dst)
  If *wrapper = 0
    __KReleaseImage(*dst)
    ProcedureReturn 0
  EndIf
  ProcedureReturn *wrapper
EndProcedure

Procedure.i GetImageWidth(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *i.__KImage = *img\handle
  ProcedureReturn *i\width
EndProcedure

Procedure.i GetImageHeight(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *i.__KImage = *img\handle
  ProcedureReturn *i\height
EndProcedure

Procedure.i GetImageDepth(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *i.__KImage = *img\handle
  ProcedureReturn *i\depth
EndProcedure

Procedure.i ImagePixels(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *i.__KImage = *img\handle
  ProcedureReturn *i\pixels
EndProcedure

Procedure.i ImageStride(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *i.__KImage = *img\handle
  ProcedureReturn *i\stride
EndProcedure

Procedure.l GetPixel(*img.KImage, x.i, y.i)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  If x < 0 Or y < 0 Or x >= *internal\width Or y >= *internal\height
    ProcedureReturn 0
  EndIf
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected c.l = *buf\v[y * *internal\stride + x]
  __KUnlockImage(*internal)
  ProcedureReturn c
EndProcedure

Procedure.i SetPixel(*img.KImage, x.i, y.i, color.l)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  If x < 0 Or y < 0 Or x >= *internal\width Or y >= *internal\height
    ProcedureReturn 0
  EndIf
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  *buf\v[y * *internal\stride + x] = __KNormalizeColor(color)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i BlendPixelAt(*img.KImage, x.i, y.i, color.l, alpha.i = 255, mode.i = #KROMA_BLEND_NORMAL)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  If x < 0 Or y < 0 Or x >= *internal\width Or y >= *internal\height
    ProcedureReturn 0
  EndIf
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  __KBlendPixelPtr(@*buf\v[y * *internal\stride + x], __KNormalizeColor(color), alpha, mode)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure ClearImage(*img.KImage, color.l = #KROMA_TRANSPARENT)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  color = __KNormalizeColor(color)
  __KLockImage(*internal)
  Protected bytes.q = IntQ(*internal\width) * IntQ(*internal\height) * 4
  If color = 0
    FillMemory(*internal\pixels, bytes, 0)
  Else
    Protected *buf.__KLongBuf = *internal\pixels
    Protected count.q = IntQ(*internal\width) * IntQ(*internal\height)
    Protected i.i
    For i = 0 To count - 1
      *buf\v[i] = color
    Next
  EndIf
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i CopyImageTo(*dst.KImage, *src.KImage, x.i = 0, y.i = 0)
  If *dst = 0 Or *src = 0 Or *dst\handle = 0 Or *src\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *d.__KImage = *dst\handle
  Protected *s.__KImage = *src\handle
  __KLockImage(*d)
  __KLockImage(*s)
  Protected copyW.i = *s\width
  Protected copyH.i = *s\height
  If x < 0 : copyW = copyW + x : x = 0 : EndIf
  If y < 0 : copyH = copyH + y : y = 0 : EndIf
  If x + copyW > *d\width : copyW = *d\width - x : EndIf
  If y + copyH > *d\height : copyH = *d\height - y : EndIf
  If copyW > 0 And copyH > 0
    Protected row.i
    Protected *dbuf.__KByteBuf = *d\pixels
    Protected *sbuf.__KByteBuf = *s\pixels
    If x = 0 And copyW = *s\width And copyW = *d\width
      CopyMemory(*s\pixels, *d\pixels + IntQ(y) * IntQ(*d\stride) * 4, IntQ(copyW) * IntQ(copyH) * 4)
    Else
      For row = 0 To copyH - 1
        CopyMemory(*s\pixels + (IntQ(row) * IntQ(*s\stride) + x - x) * 4, *d\pixels + (IntQ(row + y) * IntQ(*d\stride) + x) * 4, IntQ(copyW) * 4)
      Next
    EndIf
  EndIf
  __KUnlockImage(*s)
  __KUnlockImage(*d)
  ProcedureReturn Bool(copyW > 0 And copyH > 0)
EndProcedure

Procedure.i CopyImageRect(*dst.KImage, *src.KImage, srcX.i, srcY.i, srcW.i, srcH.i, dstX.i, dstY.i)
  If *dst = 0 Or *src = 0 Or *dst\handle = 0 Or *src\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *d.__KImage = *dst\handle
  Protected *s.__KImage = *src\handle
  If srcW <= 0 Or srcH <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected sx.i = srcX : Protected sy.i = srcY
  Protected dx.i = dstX : Protected dy.i = dstY
  Protected w.i = srcW : Protected h.i = srcH
  If sx < 0 : w = w + sx : dx = dx - sx : sx = 0 : EndIf
  If sy < 0 : h = h + sy : dy = dy - sy : sy = 0 : EndIf
  If sx + w > *s\width : w = *s\width - sx : EndIf
  If sy + h > *s\height : h = *s\height - sy : EndIf
  If dx < 0 : w = w + dx : sx = sx - dx : dx = 0 : EndIf
  If dy < 0 : h = h + dy : sy = sy - dy : dy = 0 : EndIf
  If dx + w > *d\width : w = *d\width - dx : EndIf
  If dy + h > *d\height : h = *d\height - dy : EndIf
  If w <= 0 Or h <= 0
    ProcedureReturn 0
  EndIf
  __KLockImage(*d)
  __KLockImage(*s)
  Protected row.i
  For row = 0 To h - 1
    CopyMemory(*s\pixels + (IntQ(sy + row) * IntQ(*s\stride) + sx) * 4, *d\pixels + (IntQ(dy + row) * IntQ(*d\stride) + dx) * 4, IntQ(w) * 4)
  Next
  __KUnlockImage(*s)
  __KUnlockImage(*d)
  ProcedureReturn 1
EndProcedure

Procedure.i GrabImageRect(*img.KImage, x.i, y.i, width.i, height.i)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *result.KImage = NewImage(width, height, #KROMA_TRANSPARENT)
  If *result = 0
    ProcedureReturn 0
  EndIf
  CopyImageRect(*result, *img, x, y, width, height, 0, 0)
  ProcedureReturn *result
EndProcedure

Procedure.i ImageHasAlpha(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *i.__KImage = *img\handle
  ProcedureReturn Bool((*i\flags & #__K_IMAGE_HAS_ALPHA) <> 0)
EndProcedure

Procedure.i __KScanAlpha(*img.__KImage, *countOpaque.Integer, *countTransparent.Integer, *countPartial.Integer)
  If *countOpaque : PokeI(*countOpaque, 0) : EndIf
  If *countTransparent : PokeI(*countTransparent, 0) : EndIf
  If *countPartial : PokeI(*countPartial, 0) : EndIf
  If Not __KImageValid(*img)
    ProcedureReturn 0
  EndIf
  Protected *buf.__KLongBuf = *img\pixels
  Protected count.q = IntQ(*img\width) * IntQ(*img\height)
  Protected i.i
  Protected c.l
  Protected a.i
  Protected opaque.i
  Protected transparent.i
  Protected partial.i
  For i = 0 To count - 1
    c = *buf\v[i]
    a = (c >> 24) & $FF
    If a = 255
      opaque = opaque + 1
    ElseIf a = 0
      transparent = transparent + 1
    Else
      partial = partial + 1
    EndIf
  Next
  If *countOpaque : PokeI(*countOpaque, opaque) : EndIf
  If *countTransparent : PokeI(*countTransparent, transparent) : EndIf
  If *countPartial : PokeI(*countPartial, partial) : EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i ImageHasTransparency(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected count.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i
  Protected result.i = 0
  For i = 0 To count - 1
    If ((*buf\v[i] >> 24) & $FF) < 255
      result = 1
      Break
    EndIf
  Next
  __KUnlockImage(*internal)
  ProcedureReturn result
EndProcedure

Procedure.i ImageCountOpaque(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected count.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i
  Protected result.i = 0
  For i = 0 To count - 1
    If ((*buf\v[i] >> 24) & $FF) = 255
      result = result + 1
    EndIf
  Next
  __KUnlockImage(*internal)
  ProcedureReturn result
EndProcedure

Procedure.i ImageBounds(*img.KImage, *out.KRect)
  If *img = 0 Or *img\handle = 0 Or *out = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected x.i, y.i
  Protected minX.i = *internal\width
  Protected minY.i = *internal\height
  Protected maxX.i = -1
  Protected maxY.i = -1
  For y = 0 To *internal\height - 1
    Protected rowOffset.i = y * *internal\stride
    For x = 0 To *internal\width - 1
      If ((*buf\v[rowOffset + x] >> 24) & $FF) <> 0
        If x < minX : minX = x : EndIf
        If x > maxX : maxX = x : EndIf
        If y < minY : minY = y : EndIf
        If y > maxY : maxY = y : EndIf
      EndIf
    Next
  Next
  __KUnlockImage(*internal)
  If maxX < minX Or maxY < minY
    *out\x = 0.0 : *out\y = 0.0 : *out\width = 0.0 : *out\height = 0.0
    ProcedureReturn 0
  EndIf
  *out\x = minX
  *out\y = minY
  *out\width = maxX - minX + 1
  *out\height = maxY - minY + 1
  ProcedureReturn 1
EndProcedure

Procedure.l ImageAverageColor(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected count.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i
  Protected rs.q, gs.q, bs.q, aSum.q, n.q
  Protected c.l
  Protected a.i
  For i = 0 To count - 1
    c = *buf\v[i]
    a = (c >> 24) & $FF
    If a > 0
      rs = rs + (c & $FF)
      gs = gs + ((c >> 8) & $FF)
      bs = bs + ((c >> 16) & $FF)
      aSum = aSum + a
      n = n + 1
    EndIf
  Next
  __KUnlockImage(*internal)
  If n = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn Color(Int(rs / n + 0.5), Int(gs / n + 0.5), Int(bs / n + 0.5), Int(aSum / n + 0.5))
EndProcedure

Procedure.l ImageDominantColor(*img.KImage, *outCount.KIntRef = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected NewMap buckets.i(4096)
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected count.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i
  Protected c.l
  Protected a.i
  Protected key.i
  For i = 0 To count - 1
    c = *buf\v[i]
    a = (c >> 24) & $FF
    If a >= 128
      key = ((c & $FF) >> 4) | (((c >> 8) & $FF) >> 4) << 4 | (((c >> 16) & $FF) >> 4) << 8
      buckets(Str(key)) = buckets(Str(key)) + 1
    EndIf
  Next
  __KUnlockImage(*internal)

  Protected bestKey.s = ""
  Protected bestCount.i = 0
  Protected total.i = 0
  ForEach buckets()
    total = total + buckets()
    If buckets() > bestCount
      bestCount = buckets()
      bestKey = MapKey(buckets())
    EndIf
  Next
  If bestKey = ""
    If *outCount : *outCount\value = 0 : EndIf
    ProcedureReturn 0
  EndIf

  ; Compute the average color inside the winning quantized bucket for a more
  ; faithful representative color.
  Protected target.i = Val(bestKey)
  Protected br.q, bg.q, bb.q, ba.q, bn.q
  __KLockImage(*internal)
  *buf = *internal\pixels
  For i = 0 To count - 1
    c = *buf\v[i]
    a = (c >> 24) & $FF
    If a >= 128
      key = ((c & $FF) >> 4) | (((c >> 8) & $FF) >> 4) << 4 | (((c >> 16) & $FF) >> 4) << 8
      If key = target
        br = br + (c & $FF)
        bg = bg + ((c >> 8) & $FF)
        bb = bb + ((c >> 16) & $FF)
        ba = ba + a
        bn = bn + 1
      EndIf
    EndIf
  Next
  __KUnlockImage(*internal)
  If *outCount : *outCount\value = bestCount : EndIf
  If bn = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn Color(Int(br / bn + 0.5), Int(bg / bn + 0.5), Int(bb / bn + 0.5), Int(ba / bn + 0.5))
EndProcedure

Procedure.i ImageInfo(*img.KImage, *info.KImageInfo)
  If *img = 0 Or *img\handle = 0 Or *info = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  *info\width = *internal\width
  *info\height = *internal\height
  *info\depth = *internal\depth
  *info\hasAlpha = Bool((*internal\flags & #__K_IMAGE_HAS_ALPHA) <> 0)
  *info\format = *internal\format
  *info\frames = *internal\frames
  *info\byteSize = IntQ(*internal\width) * IntQ(*internal\height) * 4
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i ImageDiff(*a.KImage, *b.KImage)
  If *a = 0 Or *b = 0 Or *a\handle = 0 Or *b\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *ia.__KImage = *a\handle
  Protected *ib.__KImage = *b\handle
  If *ia\width <> *ib\width Or *ia\height <> *ib\height
    ProcedureReturn -1
  EndIf
  Protected rect.KRect
  MakeRect(0, 0, *ia\width, *ia\height, @rect)
  ProcedureReturn ImageDiffRect(*a, *b, @rect)
EndProcedure

Procedure.i ImageDiffRect(*a.KImage, *b.KImage, *rect.KRect)
  If *a = 0 Or *b = 0 Or *a\handle = 0 Or *b\handle = 0 Or *rect = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *ia.__KImage = *a\handle
  Protected *ib.__KImage = *b\handle
  Protected x0.i = __KClampI(Int(*rect\x), 0, *ia\width - 1)
  Protected y0.i = __KClampI(Int(*rect\y), 0, *ia\height - 1)
  Protected x1.i = __KClampI(Int(*rect\x + *rect\width), 0, *ia\width)
  Protected y1.i = __KClampI(Int(*rect\y + *rect\height), 0, *ia\height)
  If *ib\width < x1 : x1 = *ib\width : EndIf
  If *ib\height < y1 : y1 = *ib\height : EndIf
  If x1 <= x0 Or y1 <= y0
    ProcedureReturn 0
  EndIf
  __KLockImage(*ia)
  __KLockImage(*ib)
  Protected *ba.__KLongBuf = *ia\pixels
  Protected *bb.__KLongBuf = *ib\pixels
  Protected x.i, y.i
  Protected diff.i = 0
  For y = y0 To y1 - 1
    Protected rowa.i = y * *ia\stride
    Protected rowb.i = y * *ib\stride
    For x = x0 To x1 - 1
      If *ba\v[rowa + x] <> *bb\v[rowb + x]
        diff = diff + 1
      EndIf
    Next
  Next
  __KUnlockImage(*ib)
  __KUnlockImage(*ia)
  ProcedureReturn diff
EndProcedure

Procedure.i PremultiplyImage(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected count.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i
  Protected c.l
  Protected a.i
  For i = 0 To count - 1
    c = *buf\v[i]
    a = (c >> 24) & $FF
    If a = 0
      *buf\v[i] = 0
    ElseIf a < 255
      *buf\v[i] = Color(__KDiv255((c & $FF) * a), __KDiv255(((c >> 8) & $FF) * a), __KDiv255(((c >> 16) & $FF) * a), a)
    EndIf
  Next
  *internal\flags = *internal\flags | #__K_IMAGE_PREMULTIPLIED
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i UnpremultiplyImage(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected count.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected i.i
  Protected c.l
  Protected a.i
  For i = 0 To count - 1
    c = *buf\v[i]
    a = (c >> 24) & $FF
    If a > 0 And a < 255
      Protected rr.i = (c & $FF) * 255 / a
      Protected gg.i = ((c >> 8) & $FF) * 255 / a
      Protected bb.i = ((c >> 16) & $FF) * 255 / a
      *buf\v[i] = Color(rr, gg, bb, a)
    EndIf
  Next
  *internal\flags = *internal\flags & ~#__K_IMAGE_PREMULTIPLIED
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure


Procedure.i __KResizeImageRaw(*img.__KImage, width.i, height.i, color.l)
  If *img = 0 Or width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If width = *img\width And height = *img\height
    ProcedureReturn 1
  EndIf
  Protected bytes.q = IntQ(width) * IntQ(height) * 4
  Protected *newPix = AllocateMemory(bytes)
  If *newPix = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected col.l = __KNormalizeColor(color)
  If col <> 0
    Protected idx.q
    Protected *nb.__KLongBuf = *newPix
    For idx = 0 To (bytes / 4) - 1
      *nb\v[idx] = col
    Next
  EndIf
  Protected *oldPix.__KLongBuf = *img\pixels
  Protected *newBuf.__KLongBuf = *newPix
  Protected oldW.i = *img\width
  Protected oldH.i = *img\height
  Protected x.i, y.i, sx.i, sy.i
  For y = 0 To height - 1
    sy = Int(y * oldH / height)
    If sy >= oldH : sy = oldH - 1 : EndIf
    For x = 0 To width - 1
      sx = Int(x * oldW / width)
      If sx >= oldW : sx = oldW - 1 : EndIf
      *newBuf\v[y * width + x] = *oldPix\v[sy * *img\stride + sx]
    Next
  Next
  FreeMemory(*img\pixels)
  *img\pixels = *newPix
  *img\width = width
  *img\height = height
  *img\stride = width
  If *img\pbImage >= 0
    *img\pbImage = -1
  EndIf
  ProcedureReturn 1
EndProcedure