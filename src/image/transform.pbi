; ============================================================================
;  Kroma - image geometry transforms and resampling
; ============================================================================

Procedure.l __KPixelAt(*img.__KImage, x.i, y.i)
  If x < 0 : x = 0 : EndIf
  If y < 0 : y = 0 : EndIf
  If x >= *img\width : x = *img\width - 1 : EndIf
  If y >= *img\height : y = *img\height - 1 : EndIf
  Protected *buf.__KLongBuf = *img\pixels
  ProcedureReturn *buf\v[y * *img\stride + x]
EndProcedure

Procedure.i __KReplaceImageBuffer(*img.__KImage, *pixels, width.i, height.i)
  If *img = 0 Or *pixels = 0
    ProcedureReturn 0
  EndIf
  If *img\pixels
    FreeMemory(*img\pixels)
  EndIf
  *img\pixels = *pixels
  *img\width = width
  *img\height = height
  *img\stride = width
  *img\pbDirty = 1
  ProcedureReturn 1
EndProcedure

Procedure.i __KCubicWeight(t.d)
  t = Abs(t)
  If t <= 1.0
    ProcedureReturn 1.5 * t * t * t - 2.5 * t * t + 1.0
  EndIf
  If t < 2.0
    ProcedureReturn -0.5 * t * t * t + 2.5 * t * t - 4.0 * t + 2.0
  EndIf
  ProcedureReturn 0.0
EndProcedure

Procedure.d __KLanczosWeight(t.d)
  t = Abs(t)
  If t < 0.000001
    ProcedureReturn 1.0
  EndIf
  If t >= 3.0
    ProcedureReturn 0.0
  EndIf
  ProcedureReturn (Sin(#KROMA_PI * t) / (#KROMA_PI * t)) * (Sin(#KROMA_PI * t / 3.0) / (#KROMA_PI * t / 3.0))
EndProcedure

Procedure.l __KSampleKernel(*img.__KImage, sx.d, sy.d, filter.i)
  If filter = #KROMA_FILTER_NEAREST
    ProcedureReturn __KPixelAt(*img, Int(sx + 0.5), Int(sy + 0.5))
  EndIf
  If filter = #KROMA_FILTER_BILINEAR
    Protected x0.i = Int(sx) : Protected y0.i = Int(sy)
    Protected fx.d = sx - x0
    Protected fy.d = sy - y0
    Protected c00.l = __KPixelAt(*img, x0, y0)
    Protected c10.l = __KPixelAt(*img, x0 + 1, y0)
    Protected c01.l = __KPixelAt(*img, x0, y0 + 1)
    Protected c11.l = __KPixelAt(*img, x0 + 1, y0 + 1)
    Protected r00.i = c00 & $FF, g00.i = (c00 >> 8) & $FF, b00.i = (c00 >> 16) & $FF, a00.i = (c00 >> 24) & $FF
    Protected r10.i = c10 & $FF, g10.i = (c10 >> 8) & $FF, b10.i = (c10 >> 16) & $FF, a10.i = (c10 >> 24) & $FF
    Protected r01.i = c01 & $FF, g01.i = (c01 >> 8) & $FF, b01.i = (c01 >> 16) & $FF, a01.i = (c01 >> 24) & $FF
    Protected r11.i = c11 & $FF, g11.i = (c11 >> 8) & $FF, b11.i = (c11 >> 16) & $FF, a11.i = (c11 >> 24) & $FF
    Protected r0.d = r00 + (r10 - r00) * fx
    Protected g0.d = g00 + (g10 - g00) * fx
    Protected b0.d = b00 + (b10 - b00) * fx
    Protected a0.d = a00 + (a10 - a00) * fx
    Protected r1.d = r01 + (r11 - r01) * fx
    Protected g1.d = g01 + (g11 - g01) * fx
    Protected b1.d = b01 + (b11 - b01) * fx
    Protected a1.d = a01 + (a11 - a01) * fx
    ProcedureReturn Color(Int(r0 + (r1 - r0) * fy + 0.5), Int(g0 + (g1 - g0) * fy + 0.5), Int(b0 + (b1 - b0) * fy + 0.5), Int(a0 + (a1 - a0) * fy + 0.5))
  EndIf

  ; Bicubic / Lanczos: 4x4 separable weights.
  Protected ix.i = Int(sx)
  Protected iy.i = Int(sy)
  Protected bx.d = sx - ix
  Protected by.d = sy - iy
  Protected wx.d, wy.d
  Protected rs.d, gs.d, bs.d, asum.d, wsum.d
  Protected yy.i, xx.i
  Protected c.l
  For yy = -1 To 2
    If filter = #KROMA_FILTER_LANCZOS
      wy = __KLanczosWeight(yy - by)
    Else
      wy = __KCubicWeight(yy - by)
    EndIf
    If wy = 0.0
      Continue
    EndIf
    For xx = -1 To 2
      If filter = #KROMA_FILTER_LANCZOS
        wx = __KLanczosWeight(xx - bx)
      Else
        wx = __KCubicWeight(xx - bx)
      EndIf
      Protected w.d = wx * wy
      If w = 0.0
        Continue
      EndIf
      c = __KPixelAt(*img, ix + xx, iy + yy)
      Protected cr.i = c & $FF
      Protected cg.i = (c >> 8) & $FF
      Protected cb.i = (c >> 16) & $FF
      Protected ca.i = (c >> 24) & $FF
      rs = rs + cr * w
      gs = gs + cg * w
      bs = bs + cb * w
      asum = asum + ca * w
      wsum = wsum + w
    Next
  Next
  If Abs(wsum) < 0.000001
    ProcedureReturn Color(0, 0, 0, 0)
  EndIf
  ProcedureReturn Color(__KClampI(Int(rs / wsum + 0.5), 0, 255), __KClampI(Int(gs / wsum + 0.5), 0, 255), __KClampI(Int(bs / wsum + 0.5), 0, 255), __KClampI(Int(asum / wsum + 0.5), 0, 255))
EndProcedure

Procedure.l __KScaleSample(*img.__KImage, sx.d, sy.d, filter.i, scaleX.d, scaleY.d)
  If scaleX < 0.999 Or scaleY < 0.999
    ; Box average for downscaling: more stable than point sampling.
    Protected halfX.d = 0.5 / scaleX
    Protected halfY.d = 0.5 / scaleY
    If halfX < 0.5 : halfX = 0.5 : EndIf
    If halfY < 0.5 : halfY = 0.5 : EndIf
    Protected x0.i = Int(sx - halfX + 0.5)
    Protected x1.i = Int(sx + halfX + 0.5)
    Protected y0.i = Int(sy - halfY + 0.5)
    Protected y1.i = Int(sy + halfY + 0.5)
    If x1 <= x0 : x1 = x0 + 1 : EndIf
    If y1 <= y0 : y1 = y0 + 1 : EndIf
    If x1 - x0 > 16 : x1 = x0 + 16 : EndIf
    If y1 - y0 > 16 : y1 = y0 + 16 : EndIf
    Protected rs.q, gs.q, bs.q, asum.q, n.q
    Protected xx.i, yy.i, c.l
    For yy = y0 To y1 - 1
      For xx = x0 To x1 - 1
        c = __KPixelAt(*img, xx, yy)
        rs = rs + (c & $FF)
        gs = gs + ((c >> 8) & $FF)
        bs = bs + ((c >> 16) & $FF)
        asum = asum + ((c >> 24) & $FF)
        n = n + 1
      Next
    Next
    If n = 0
      ProcedureReturn 0
    EndIf
    ProcedureReturn Color(Int(rs / n + 0.5), Int(gs / n + 0.5), Int(bs / n + 0.5), Int(asum / n + 0.5))
  EndIf
  ProcedureReturn __KSampleKernel(*img, sx, sy, filter)
EndProcedure

Procedure.i ScaleImage(*img.KImage, width.i, height.i, filter.i = #KROMA_FILTER_BICUBIC)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  If width = *internal\width And height = *internal\height
    __KUnlockImage(*internal)
    ProcedureReturn 1
  EndIf
  Protected newPixels = AllocateMemory(IntQ(width) * IntQ(height) * 4)
  If newPixels = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *dst.__KLongBuf = newPixels
  Protected scaleX.d = width / *internal\width
  Protected scaleY.d = height / *internal\height
  Protected x.i, y.i
  Protected sx.d, sy.d
  For y = 0 To height - 1
    sy = (y + 0.5) / scaleY - 0.5
    For x = 0 To width - 1
      sx = (x + 0.5) / scaleX - 0.5
      *dst\v[y * width + x] = __KScaleSample(*internal, sx, sy, filter, scaleX, scaleY)
    Next
  Next
  __KReplaceImageBuffer(*internal, newPixels, width, height)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i ScaleImageFit(*img.KImage, maxWidth.i, maxHeight.i, filter.i = #KROMA_FILTER_BICUBIC)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn 0
  EndIf
  Protected *internal.__KImage = *img\handle
  If maxWidth <= 0 Or maxHeight <= 0
    ProcedureReturn 1
  EndIf
  Protected scaleX.d = maxWidth / *internal\width
  Protected scaleY.d = maxHeight / *internal\height
  Protected sc.d = scaleX
  If scaleY < sc : sc = scaleY : EndIf
  If sc > 1.0 : sc = 1.0 : EndIf
  Protected nw.i = Int(*internal\width * sc + 0.5)
  Protected nh.i = Int(*internal\height * sc + 0.5)
  If nw < 1 : nw = 1 : EndIf
  If nh < 1 : nh = 1 : EndIf
  ProcedureReturn ScaleImage(*img, nw, nh, filter)
EndProcedure

Procedure.i ScaleImageCover(*img.KImage, width.i, height.i, filter.i = #KROMA_FILTER_BICUBIC)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn 0
  EndIf
  Protected *internal.__KImage = *img\handle
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected scaleX.d = width / *internal\width
  Protected scaleY.d = height / *internal\height
  Protected sc.d = scaleX
  If scaleY > sc : sc = scaleY : EndIf
  Protected nw.i = Int(*internal\width * sc + 0.5)
  Protected nh.i = Int(*internal\height * sc + 0.5)
  ScaleImage(*img, nw, nh, filter)
  Protected ox.i = (nw - width) / 2
  Protected oy.i = (nh - height) / 2
  ProcedureReturn CropImage(*img, ox, oy, width, height)
EndProcedure

Procedure.i ResizeCanvas(*img.KImage, width.i, height.i, offsetX.i = 0, offsetY.i = 0, color.l = #KROMA_TRANSPARENT)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected newPixels = AllocateMemory(IntQ(width) * IntQ(height) * 4)
  If newPixels = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected c.l = __KNormalizeColor(color)
  Protected *buf.__KLongBuf = newPixels
  Protected i.i
  Protected total.q = IntQ(width) * IntQ(height)
  If c = 0
    FillMemory(newPixels, total * 4, 0)
  Else
    For i = 0 To total - 1
      *buf\v[i] = c
    Next
  EndIf
  Protected copyW.i = *internal\width
  Protected copyH.i = *internal\height
  Protected sx.i = 0, sy.i = 0
  Protected dx.i = offsetX, dy.i = offsetY
  If dx < 0 : sx = -dx : copyW = copyW + dx : dx = 0 : EndIf
  If dy < 0 : sy = -dy : copyH = copyH + dy : dy = 0 : EndIf
  If dx + copyW > width : copyW = width - dx : EndIf
  If dy + copyH > height : copyH = height - dy : EndIf
  If copyW > 0 And copyH > 0
    Protected *src.__KLongBuf = *internal\pixels
    Protected row.i
    For row = 0 To copyH - 1
      CopyMemory(@*src\v[(sy + row) * *internal\stride + sx], @*buf\v[(dy + row) * width + dx], IntQ(copyW) * 4)
    Next
  EndIf
  *internal\flags = *internal\flags | #__K_IMAGE_HAS_ALPHA
  __KReplaceImageBuffer(*internal, newPixels, width, height)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i CropImage(*img.KImage, x.i, y.i, width.i, height.i)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  If x = 0 And y = 0 And width = *internal\width And height = *internal\height
    __KUnlockImage(*internal)
    ProcedureReturn 1
  EndIf
  Protected newPixels = AllocateMemory(IntQ(width) * IntQ(height) * 4)
  If newPixels = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  FillMemory(newPixels, IntQ(width) * IntQ(height) * 4, 0)
  Protected *src.__KLongBuf = *internal\pixels
  Protected *dst.__KLongBuf = newPixels
  Protected sx0.i = x, sy0.i = y
  Protected dx0.i = 0, dy0.i = 0
  Protected cw.i = width, ch.i = height
  If sx0 < 0 : dx0 = -sx0 : cw = cw + sx0 : sx0 = 0 : EndIf
  If sy0 < 0 : dy0 = -sy0 : ch = ch + sy0 : sy0 = 0 : EndIf
  If sx0 + cw > *internal\width : cw = *internal\width - sx0 : EndIf
  If sy0 + ch > *internal\height : ch = *internal\height - sy0 : EndIf
  If cw > 0 And ch > 0
    Protected row.i
    For row = 0 To ch - 1
      CopyMemory(@*src\v[(sy0 + row) * *internal\stride + sx0], @*dst\v[(dy0 + row) * width + dx0], IntQ(cw) * 4)
    Next
  EndIf
  __KReplaceImageBuffer(*internal, newPixels, width, height)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i TrimImage(*img.KImage, tolerance.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected bg.l = *buf\v[0]
  Protected br.i = bg & $FF
  Protected bgg.i = (bg >> 8) & $FF
  Protected bb.i = (bg >> 16) & $FF
  Protected ba.i = (bg >> 24) & $FF
  Protected minX.i = *internal\width, minY.i = *internal\height
  Protected maxX.i = -1, maxY.i = -1
  Protected x.i, y.i, c.l
  For y = 0 To *internal\height - 1
    For x = 0 To *internal\width - 1
      c = *buf\v[y * *internal\stride + x]
      Protected dr.i = (c & $FF) - br
      Protected dg.i = ((c >> 8) & $FF) - bgg
      Protected db.i = ((c >> 16) & $FF) - bb
      Protected da.i = ((c >> 24) & $FF) - ba
      If Abs(dr) > tolerance Or Abs(dg) > tolerance Or Abs(db) > tolerance Or Abs(da) > tolerance
        If x < minX : minX = x : EndIf
        If x > maxX : maxX = x : EndIf
        If y < minY : minY = y : EndIf
        If y > maxY : maxY = y : EndIf
      EndIf
    Next
  Next
  __KUnlockImage(*internal)
  If maxX < minX Or maxY < minY
    ProcedureReturn 0
  EndIf
  ProcedureReturn CropImage(*img, minX, minY, maxX - minX + 1, maxY - minY + 1)
EndProcedure

Procedure.i FlipImageHorizontal(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected x.i, y.i, t.l
  For y = 0 To *internal\height - 1
    Protected row.i = y * *internal\stride
    For x = 0 To (*internal\width / 2) - 1
      Protected x2.i = *internal\width - 1 - x
      t = *buf\v[row + x]
      *buf\v[row + x] = *buf\v[row + x2]
      *buf\v[row + x2] = t
    Next
  Next
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i FlipImageVertical(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected y.i, x.i, t.l
  For y = 0 To (*internal\height / 2) - 1
    Protected y2.i = *internal\height - 1 - y
    Protected row1.i = y * *internal\stride
    Protected row2.i = y2 * *internal\stride
    For x = 0 To *internal\width - 1
      t = *buf\v[row1 + x]
      *buf\v[row1 + x] = *buf\v[row2 + x]
      *buf\v[row2 + x] = t
    Next
  Next
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i RotateImage90(*img.KImage, clockwise.i = #True)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected nw.i = *internal\height
  Protected nh.i = *internal\width
  Protected newPixels = AllocateMemory(IntQ(nw) * IntQ(nh) * 4)
  If newPixels = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *src.__KLongBuf = *internal\pixels
  Protected *dst.__KLongBuf = newPixels
  Protected x.i, y.i
  For y = 0 To *internal\height - 1
    For x = 0 To *internal\width - 1
      If clockwise
        *dst\v[x * nw + (*internal\height - 1 - y)] = *src\v[y * *internal\stride + x]
      Else
        *dst\v[(*internal\width - 1 - x) * nw + y] = *src\v[y * *internal\stride + x]
      EndIf
    Next
  Next
  __KReplaceImageBuffer(*internal, newPixels, nw, nh)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i RotateImage180(*img.KImage)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected total.q = IntQ(*internal\width) * IntQ(*internal\height)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected i.i, t.l
  For i = 0 To (total / 2) - 1
    t = *buf\v[i]
    *buf\v[i] = *buf\v[total - 1 - i]
    *buf\v[total - 1 - i] = t
  Next
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i RotateImage(*img.KImage, degrees.d, background.l = #KROMA_TRANSPARENT, filter.i = #KROMA_FILTER_BILINEAR)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  If Abs(degrees) < 0.0001
    __KUnlockImage(*internal)
    ProcedureReturn 1
  EndIf
  Protected rad.d = degrees * #KROMA_DEG2RAD
  Protected cs.d = Cos(rad)
  Protected sn.d = Sin(rad)
  Protected ow.d = *internal\width
  Protected oh.d = *internal\height
  Protected nw.i = Int(Abs(ow * cs) + Abs(oh * sn) + 0.9999)
  Protected nh.i = Int(Abs(ow * sn) + Abs(oh * cs) + 0.9999)
  If nw < 1 : nw = 1 : EndIf
  If nh < 1 : nh = 1 : EndIf
  Protected newPixels = AllocateMemory(IntQ(nw) * IntQ(nh) * 4)
  If newPixels = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected bg.l = __KNormalizeColor(background)
  Protected *dst.__KLongBuf = newPixels
  Protected total.q = IntQ(nw) * IntQ(nh)
  Protected i.i
  For i = 0 To total - 1
    *dst\v[i] = bg
  Next
  Protected cx.d = ow * 0.5
  Protected cy.d = oh * 0.5
  Protected ncx.d = nw * 0.5
  Protected ncy.d = nh * 0.5
  Protected x.i, y.i
  Protected ux.d, uy.d, sx.d, sy.d
  For y = 0 To nh - 1
    For x = 0 To nw - 1
      ux = x + 0.5 - ncx
      uy = y + 0.5 - ncy
      sx = ux * cs + uy * sn + cx
      sy = -ux * sn + uy * cs + cy
      If sx >= -1.0 And sy >= -1.0 And sx < ow + 1.0 And sy < oh + 1.0
        *dst\v[y * nw + x] = __KSampleKernel(*internal, sx - 0.5, sy - 0.5, filter)
      EndIf
    Next
  Next
  __KReplaceImageBuffer(*internal, newPixels, nw, nh)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i TileImage(*img.KImage, x.i, y.i, width.i, height.i)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If width <= 0 Or height <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected srcW.i = *internal\width
  Protected srcH.i = *internal\height
  If srcW <= 0 Or srcH <= 0
    __KUnlockImage(*internal)
    ProcedureReturn 0
  EndIf
  Protected newPixels = AllocateMemory(IntQ(width) * IntQ(height) * 4)
  If newPixels = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *src.__KLongBuf = *internal\pixels
  Protected *dst.__KLongBuf = newPixels
  Protected px.i, py.i, sx.i, sy.i
  For py = 0 To height - 1
    sy = (py - y) % srcH
    If sy < 0 : sy = sy + srcH : EndIf
    For px = 0 To width - 1
      sx = (px - x) % srcW
      If sx < 0 : sx = sx + srcW : EndIf
      *dst\v[py * width + px] = *src\v[sy * *internal\stride + sx]
    Next
  Next
  __KReplaceImageBuffer(*internal, newPixels, width, height)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure
