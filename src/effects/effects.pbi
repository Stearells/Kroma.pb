; ============================================================================
;  Kroma - raster image effects
; ============================================================================

Procedure.i __KEffectMaskPtr(mask.i)
  If mask = 0
    ProcedureReturn 0
  EndIf
  Protected *w.KMask = mask
  If *w\handle = 0
    ProcedureReturn 0
  EndIf
  ProcedureReturn *w\handle
EndProcedure

Procedure.i __KEffectRectPtr(rect.i)
  ProcedureReturn rect
EndProcedure

Procedure.d __KEffectMaskAt(*mask.__KMask, x.i, y.i)
  If *mask = 0
    ProcedureReturn 1.0
  EndIf
  If x < 0 Or y < 0 Or x >= *mask\width Or y >= *mask\height
    ProcedureReturn 0.0
  EndIf
  Protected *b.__KByteBuf = *mask\bits
  ProcedureReturn *b\v[y * *mask\stride + x] / 255.0
EndProcedure

Procedure __KEffectRange(*img.__KImage, *rect.KRect, *x0.KIntRef, *y0.KIntRef, *x1.KIntRef, *y1.KIntRef)
  Protected rx0.i = 0, ry0.i = 0, rx1.i = *img\width, ry1.i = *img\height
  If *rect
    rx0 = Int(*rect\x)
    ry0 = Int(*rect\y)
    rx1 = Int(*rect\x + *rect\width + 0.9999)
    ry1 = Int(*rect\y + *rect\height + 0.9999)
  EndIf
  If rx0 < 0 : rx0 = 0 : EndIf
  If ry0 < 0 : ry0 = 0 : EndIf
  If rx1 > *img\width : rx1 = *img\width : EndIf
  If ry1 > *img\height : ry1 = *img\height : EndIf
  If rx1 < rx0 : rx1 = rx0 : EndIf
  If ry1 < ry0 : ry1 = ry0 : EndIf
  *x0\value = rx0
  *y0\value = ry0
  *x1\value = rx1
  *y1\value = ry1
EndProcedure

Procedure.i __KCloneInternal(*img.__KImage)
  If *img = 0
    ProcedureReturn 0
  EndIf
  Protected *c.__KImage = __KCreateImageRaw(*img\width, *img\height, *img\depth, 0)
  If *c = 0
    ProcedureReturn 0
  EndIf
  CopyMemory(*img\pixels, *c\pixels, IntQ(*img\width) * IntQ(*img\height) * 4)
  *c\flags = *img\flags
  ProcedureReturn *c
EndProcedure

Procedure.l __KClampColorCh(i.i)
  If i < 0 : ProcedureReturn 0 : EndIf
  If i > 255 : ProcedureReturn 255 : EndIf
  ProcedureReturn i
EndProcedure

; ----------------------------------------------------------------------------
;  Separable box blur
; ----------------------------------------------------------------------------
Procedure.i __KBoxBlur(*img.__KImage, radius.i, passes.i)
  If radius < 1 Or *img = 0
    ProcedureReturn 1
  EndIf
  If passes < 1 : passes = 1 : EndIf
  If radius > 200 : radius = 200 : EndIf
  Protected w.i = *img\width
  Protected h.i = *img\height
  If w <= 0 Or h <= 0
    ProcedureReturn 1
  EndIf
  Protected count.q = IntQ(w) * IntQ(h)
  Protected pass.i, y.i, x.i, k.i
  Protected sumR.q, sumG.q, sumB.q, sumA.q, n.q
  Protected *tmp = AllocateMemory(count * 4)
  If *tmp = 0
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *src.__KLongBuf = *img\pixels
  Protected *dst.__KLongBuf = *tmp
  For pass = 1 To passes
    ; Horizontal.
    For y = 0 To h - 1
      For x = 0 To w - 1
        sumR = 0 : sumG = 0 : sumB = 0 : sumA = 0 : n = 0
        For k = x - radius To x + radius
          If k >= 0 And k < w
            Protected c.l = *src\v[y * w + k]
            sumR = sumR + (c & $FF)
            sumG = sumG + ((c >> 8) & $FF)
            sumB = sumB + ((c >> 16) & $FF)
            sumA = sumA + ((c >> 24) & $FF)
            n = n + 1
          EndIf
        Next
        If n > 0
          *dst\v[y * w + x] = Color(sumR / n, sumG / n, sumB / n, sumA / n)
        Else
          *dst\v[y * w + x] = 0
        EndIf
      Next
    Next
    ; Vertical (write through tmp then back to source).
    For y = 0 To h - 1
      For x = 0 To w - 1
        sumR = 0 : sumG = 0 : sumB = 0 : sumA = 0 : n = 0
        For k = y - radius To y + radius
          If k >= 0 And k < h
            Protected c2.l = *dst\v[k * w + x]
            sumR = sumR + (c2 & $FF)
            sumG = sumG + ((c2 >> 8) & $FF)
            sumB = sumB + ((c2 >> 16) & $FF)
            sumA = sumA + ((c2 >> 24) & $FF)
            n = n + 1
          EndIf
        Next
        If n > 0
          *src\v[y * w + x] = Color(sumR / n, sumG / n, sumB / n, sumA / n)
        EndIf
      Next
    Next
  Next
  FreeMemory(*tmp)
  ProcedureReturn 1
EndProcedure

; ----------------------------------------------------------------------------
;  Helper: mix an effected pixel with the original based on amount and mask
; ----------------------------------------------------------------------------
Procedure.l __KMixEffect(orig.l, effected.l, amount.d, maskA.d)
  Protected t.d = __KClampD(amount, 0.0, 1.0) * __KClampD(maskA, 0.0, 1.0)
  If t <= 0.0001
    ProcedureReturn orig
  EndIf
  If t >= 0.9999
    ProcedureReturn effected
  EndIf
  ProcedureReturn ColorLerp(orig, effected, t)
EndProcedure

; ----------------------------------------------------------------------------
;  Simple per-pixel effects
; ----------------------------------------------------------------------------
Procedure.i __KMapPixels(*img.__KImage, *rect.KRect, *mask.__KMask, mode.i, amount.d, param.d, color.l)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*img, *rect, @x0, @y0, @x1, @y1)
  Protected *buf.__KLongBuf = *img\pixels
  Protected x.i, y.i, c.l, r.i, g.i, b.i, a.i
  Protected nr.i, ng.i, nb.i, eff.l
  Protected maskA.d
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      maskA = __KEffectMaskAt(*mask, x, y)
      If maskA <= 0.0
        Continue
      EndIf
      c = *buf\v[y * *img\stride + x]
      r = c & $FF
      g = (c >> 8) & $FF
      b = (c >> 16) & $FF
      a = (c >> 24) & $FF
      Select mode
        Case #KROMA_EFFECT_GRAYSCALE
          nr = Int(r * 0.299 + g * 0.587 + b * 0.114)
          eff = Color(nr, nr, nr, a)
        Case #KROMA_EFFECT_SEPIA
          nr = __KClampColorCh(Int(r * 0.393 + g * 0.769 + b * 0.189))
          ng = __KClampColorCh(Int(r * 0.349 + g * 0.686 + b * 0.168))
          nb = __KClampColorCh(Int(r * 0.272 + g * 0.534 + b * 0.131))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_INVERT
          eff = Color(255 - r, 255 - g, 255 - b, a)
        Case #KROMA_EFFECT_BRIGHTNESS
          nr = __KClampColorCh(r + Int(param))
          ng = __KClampColorCh(g + Int(param))
          nb = __KClampColorCh(b + Int(param))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_CONTRAST
          nr = __KClampColorCh(Int((r - 128) * param + 128))
          ng = __KClampColorCh(Int((g - 128) * param + 128))
          nb = __KClampColorCh(Int((b - 128) * param + 128))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_SATURATION
          Protected lum.d = r * 0.299 + g * 0.587 + b * 0.114
          nr = __KClampColorCh(Int(lum + (r - lum) * param))
          ng = __KClampColorCh(Int(lum + (g - lum) * param))
          nb = __KClampColorCh(Int(lum + (b - lum) * param))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_HUE
          Protected hsl.KColorHSL
          ColorToHSL(c, @hsl)
          hsl\h = hsl\h + param
          While hsl\h >= 360.0 : hsl\h = hsl\h - 360.0 : Wend
          While hsl\h < 0.0 : hsl\h = hsl\h + 360.0 : Wend
          eff = ColorFromHSL(hsl\h, hsl\s, hsl\l, a)
        Case #KROMA_EFFECT_TEMPERATURE
          nr = __KClampColorCh(r + Int(param * 60.0))
          nb = __KClampColorCh(b - Int(param * 60.0))
          eff = Color(nr, g, nb, a)
        Case #KROMA_EFFECT_THRESHOLD
          nr = Int(r * 0.299 + g * 0.587 + b * 0.114)
          If nr >= param
            eff = Color(255, 255, 255, a)
          Else
            eff = Color(0, 0, 0, a)
          EndIf
        Case #KROMA_EFFECT_POSTERIZE
          Protected levels.i = Int(param)
          If levels < 2 : levels = 2 : EndIf
          nr = Int(r / 255.0 * (levels - 1) + 0.5) * 255 / (levels - 1)
          ng = Int(g / 255.0 * (levels - 1) + 0.5) * 255 / (levels - 1)
          nb = Int(b / 255.0 * (levels - 1) + 0.5) * 255 / (levels - 1)
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_GAMMA
          If param <= 0.0 : param = 1.0 : EndIf
          nr = __KClampColorCh(Int(255.0 * Pow(r / 255.0, 1.0 / param) + 0.5))
          ng = __KClampColorCh(Int(255.0 * Pow(g / 255.0, 1.0 / param) + 0.5))
          nb = __KClampColorCh(Int(255.0 * Pow(b / 255.0, 1.0 / param) + 0.5))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_TINT
          Protected tr.i = color & $FF
          Protected tg.i = (color >> 8) & $FF
          Protected tb.i = (color >> 16) & $FF
          nr = __KClampColorCh(Int(r + (tr - r) * param))
          ng = __KClampColorCh(Int(g + (tg - g) * param))
          nb = __KClampColorCh(Int(b + (tb - b) * param))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_COLORIZE
          Protected cl.d = (r * 0.299 + g * 0.587 + b * 0.114) / 255.0
          Protected cor.i = color & $FF
          Protected cog.i = (color >> 8) & $FF
          Protected cob.i = (color >> 16) & $FF
          nr = __KClampColorCh(Int(cor * cl))
          ng = __KClampColorCh(Int(cog * cl))
          nb = __KClampColorCh(Int(cob * cl))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_VIGNETTE
          Protected vx.d = (x + 0.5 - *img\width * 0.5) / (*img\width * 0.5)
          Protected vy.d = (y + 0.5 - *img\height * 0.5) / (*img\height * 0.5)
          Protected vd.d = Sqr(vx * vx + vy * vy)
          Protected radius.d = param
          If radius <= 0.0001 : radius = 0.8 : EndIf
          Protected dark.d = (vd - radius) / (1.4 - radius)
          If dark < 0.0 : dark = 0.0 : EndIf
          If dark > 1.0 : dark = 1.0 : EndIf
          nr = Int(r * (1.0 - dark))
          ng = Int(g * (1.0 - dark))
          nb = Int(b * (1.0 - dark))
          eff = Color(nr, ng, nb, a)
        Case #KROMA_EFFECT_DUOTONE
          Protected dl.d = (r * 0.299 + g * 0.587 + b * 0.114) / 255.0
          eff = ColorLerp(color, param, dl)
          eff = ColorWithAlpha(eff, a)
        Default
          eff = c
      EndSelect
      *buf\v[y * *img\stride + x] = __KMixEffect(c, eff, amount, maskA)
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i __KConvolve(*img.__KImage, *src.__KImage, *rect.KRect, *mask.__KMask, kernel.i, amount.d)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*img, *rect, @x0, @y0, @x1, @y1)
  Protected *dst.__KLongBuf = *img\pixels
  Protected *srcBuf.__KLongBuf = *src\pixels
  Protected x.i, y.i, kx.i, ky.i, c.l
  Protected sr.d, sg.d, sb.d
  Protected rr.i, gg.i, bb.i, eff.l, orig.l
  Dim k.d(8)
  Select kernel
    Case #KROMA_EFFECT_SHARPEN
      k(0)=0 : k(1)=-1 : k(2)=0 : k(3)=-1 : k(4)=5 : k(5)=-1 : k(6)=0 : k(7)=-1 : k(8)=0
    Case #KROMA_EFFECT_EMBOSS
      k(0)=-2 : k(1)=-1 : k(2)=0 : k(3)=-1 : k(4)=1 : k(5)=1 : k(6)=0 : k(7)=1 : k(8)=2
    Default
      k(0)=0 : k(1)=1 : k(2)=0 : k(3)=1 : k(4)=-4 : k(5)=1 : k(6)=0 : k(7)=1 : k(8)=0
  EndSelect
  Protected idx.i = 0
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected maskA.d = __KEffectMaskAt(*mask, x, y)
      If maskA <= 0.0
        Continue
      EndIf
      sr = 0.0 : sg = 0.0 : sb = 0.0
      idx = 0
      For ky = -1 To 1
        For kx = -1 To 1
          Protected px.i = x + kx
          Protected py.i = y + ky
          If px < 0 : px = 0 : EndIf
          If py < 0 : py = 0 : EndIf
          If px >= *src\width : px = *src\width - 1 : EndIf
          If py >= *src\height : py = *src\height - 1 : EndIf
          c = *srcBuf\v[py * *src\stride + px]
          Protected ccr.i = c & $FF
          Protected ccg.i = (c >> 8) & $FF
          Protected ccb.i = (c >> 16) & $FF
          sr = sr + ccr * k(idx)
          sg = sg + ccg * k(idx)
          sb = sb + ccb * k(idx)
          idx = idx + 1
        Next
      Next
      orig = *srcBuf\v[y * *src\stride + x]
      If kernel = #KROMA_EFFECT_EMBOSS
        rr = __KClampColorCh(Int(sr + 128))
        gg = __KClampColorCh(Int(sg + 128))
        bb = __KClampColorCh(Int(sb + 128))
      ElseIf kernel = #KROMA_EFFECT_EDGE
        rr = __KClampColorCh(Int(Abs(sr)))
        gg = __KClampColorCh(Int(Abs(sg)))
        bb = __KClampColorCh(Int(Abs(sb)))
      Else
        rr = __KClampColorCh(Int(sr))
        gg = __KClampColorCh(Int(sg))
        bb = __KClampColorCh(Int(sb))
      EndIf
      eff = Color(rr, gg, bb, (orig >> 24) & $FF)
      *dst\v[y * *img\stride + x] = __KMixEffect(orig, eff, amount, maskA)
    Next
  Next
  ProcedureReturn 1
EndProcedure

Procedure.i __KApplySimple(*img.KImage, effect.i, amount.d, param.d, color.l, mask.i, rect.i)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected *rectPtr.KRect = __KEffectRectPtr(rect)
  Protected r.i
  If effect = #KROMA_EFFECT_SHARPEN Or effect = #KROMA_EFFECT_EMBOSS Or effect = #KROMA_EFFECT_EDGE
    Protected *copy.__KImage = __KCloneInternal(*internal)
    If *copy = 0
      __KUnlockImage(*internal)
      ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
    EndIf
    r = __KConvolve(*internal, *copy, *rectPtr, *maskInternal, effect, amount)
    __KReleaseImage(*copy)
  Else
    r = __KMapPixels(*internal, *rectPtr, *maskInternal, effect, amount, param, color)
  EndIf
  __KUnlockImage(*internal)
  ProcedureReturn r
EndProcedure

; ----------------------------------------------------------------------------
;  Public effects
; ----------------------------------------------------------------------------
Procedure.i Grayscale(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_GRAYSCALE, amount, 0.0, 0, mask, rect)
EndProcedure

Procedure.i Sepia(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_SEPIA, amount, 0.0, 0, mask, rect)
EndProcedure

Procedure.i Invert(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_INVERT, amount, 0.0, 0, mask, rect)
EndProcedure

Procedure.i AdjustBrightness(*img.KImage, delta.d, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_BRIGHTNESS, 1.0, delta * 255.0, 0, mask, rect)
EndProcedure

Procedure.i AdjustContrast(*img.KImage, factor.d, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_CONTRAST, 1.0, factor, 0, mask, rect)
EndProcedure

Procedure.i AdjustSaturation(*img.KImage, factor.d, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_SATURATION, 1.0, factor, 0, mask, rect)
EndProcedure

Procedure.i HueRotate(*img.KImage, degrees.d, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_HUE, 1.0, degrees, 0, mask, rect)
EndProcedure

Procedure.i AdjustTemperature(*img.KImage, delta.d, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_TEMPERATURE, 1.0, delta, 0, mask, rect)
EndProcedure

Procedure.i Tint(*img.KImage, color.l, amount.d = 1.0, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_TINT, 1.0, __KClampD(amount, 0.0, 1.0), color, mask, rect)
EndProcedure

Procedure.i Threshold(*img.KImage, level.i = 128, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_THRESHOLD, 1.0, level, 0, mask, rect)
EndProcedure

Procedure.i Posterize(*img.KImage, levels.i = 4, mask.i = 0, rect.i = 0)
  If levels < 2 : levels = 2 : EndIf
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_POSTERIZE, 1.0, levels, 0, mask, rect)
EndProcedure

Procedure.i GammaCorrection(*img.KImage, gamma.d, mask.i = 0, rect.i = 0)
  If gamma <= 0.0 : gamma = 1.0 : EndIf
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_GAMMA, 1.0, gamma, 0, mask, rect)
EndProcedure

Procedure.i Levels(*img.KImage, inBlack.d, inWhite.d, gamma.d, outBlack.d = 0.0, outWhite.d = 255.0, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If inWhite <= inBlack : inWhite = inBlack + 1.0 : EndIf
  If gamma <= 0.0 : gamma = 1.0 : EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected x.i, y.i, c.l, a.i
  Protected rr.d, gg.d, bb.d
  Protected lut.i
  Dim lut.i(255)
  For lut = 0 To 255
    Protected v.d = (lut - inBlack) / (inWhite - inBlack)
    v = __KClampD(v, 0.0, 1.0)
    v = Pow(v, 1.0 / gamma)
    lut(lut) = __KClampColorCh(Int(outBlack + v * (outWhite - outBlack) + 0.5))
  Next
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
      If maskA <= 0.0
        Continue
      EndIf
      c = *buf\v[y * *internal\stride + x]
      a = (c >> 24) & $FF
      Protected eff.l = Color(lut(c & $FF), lut((c >> 8) & $FF), lut((c >> 16) & $FF), a)
      *buf\v[y * *internal\stride + x] = __KMixEffect(c, eff, 1.0, maskA)
    Next
  Next
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i Sharpen(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_SHARPEN, amount, 0.0, 0, mask, rect)
EndProcedure

Procedure.i Emboss(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_EMBOSS, amount, 0.0, 0, mask, rect)
EndProcedure

Procedure.i EdgeDetect(*img.KImage, amount.d = 1.0, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_EDGE, amount, 0.0, 0, mask, rect)
EndProcedure

Procedure.i Pixelate(*img.KImage, blockSize.i = 8, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If blockSize < 1 : blockSize = 1 : EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected bx.i, by.i, x.i, y.i
  Protected sr.q, sg.q, sb.q, sa.q, n.q
  Protected c.l
  by = y0\value
  While by < y1\value
    bx = x0\value
    While bx < x1\value
      sr = 0 : sg = 0 : sb = 0 : sa = 0 : n = 0
      Protected ex.i = bx + blockSize - 1
      Protected ey.i = by + blockSize - 1
      If ex >= x1\value : ex = x1\value - 1 : EndIf
      If ey >= y1\value : ey = y1\value - 1 : EndIf
      For y = by To ey
        For x = bx To ex
          c = *buf\v[y * *internal\stride + x]
          sr = sr + (c & $FF)
          sg = sg + ((c >> 8) & $FF)
          sb = sb + ((c >> 16) & $FF)
          sa = sa + ((c >> 24) & $FF)
          n = n + 1
        Next
      Next
      If n > 0
        Protected avg.l = Color(sr / n, sg / n, sb / n, sa / n)
        For y = by To ey
          For x = bx To ex
            Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
            If maskA > 0.0
              *buf\v[y * *internal\stride + x] = __KMixEffect(*buf\v[y * *internal\stride + x], avg, 1.0, maskA)
            EndIf
          Next
        Next
      EndIf
      bx = bx + blockSize
    Wend
    by = by + blockSize
  Wend
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i AddNoise(*img.KImage, amount.d = 0.1, seed.i = 1, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected x.i, y.i, c.l
  Protected state.q = seed * 2654435761 + 12345
  If state = 0 : state = 12345 : EndIf
  Protected amp.d = __KClampD(amount, 0.0, 1.0) * 128.0
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
      If maskA <= 0.0
        Continue
      EndIf
      state = state * 6364136223846793005 + 1442695040888963407
      Protected nraw.i = (state >> 16) & $FFFF
      Protected noise.i = Int(nraw / 65535.0 * amp * 2.0 - amp)
      c = *buf\v[y * *internal\stride + x]
      Protected nr.i = __KClampColorCh((c & $FF) + noise)
      Protected ng.i = __KClampColorCh(((c >> 8) & $FF) + noise)
      Protected nb.i = __KClampColorCh(((c >> 16) & $FF) + noise)
      Protected eff.l = Color(nr, ng, nb, (c >> 24) & $FF)
      *buf\v[y * *internal\stride + x] = __KMixEffect(c, eff, 1.0, maskA)
    Next
  Next
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i Vignette(*img.KImage, strength.d = 0.6, radius.d = 0.8, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_VIGNETTE, 1.0, radius, 0, mask, rect)
EndProcedure

Procedure.i Colorize(*img.KImage, color.l, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_COLORIZE, 1.0, 0.0, color, mask, rect)
EndProcedure

Procedure.i Duotone(*img.KImage, darkColor.l, lightColor.l, mask.i = 0, rect.i = 0)
  ProcedureReturn __KApplySimple(*img, #KROMA_EFFECT_DUOTONE, 1.0, lightColor, darkColor, mask, rect)
EndProcedure

Procedure.i Blur(*img.KImage, radius.d, mask.i = 0, rect.i = 0, strength.d = 1.0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  Protected rad.i = Int(radius + 0.5)
  If rad < 1
    ProcedureReturn 1
  EndIf
  __KLockImage(*internal)
  Protected *orig.__KImage = 0
  If mask <> 0 Or rect <> 0 Or strength < 0.999
    *orig = __KCloneInternal(*internal)
  EndIf
  Protected r.i = __KBoxBlur(*internal, rad, 1)
  If *orig
    Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
    Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
    __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
    Protected *buf.__KLongBuf = *internal\pixels
    Protected *ob.__KLongBuf = *orig\pixels
    Protected x.i, y.i
    For y = y0\value To y1\value - 1
      For x = x0\value To x1\value - 1
        Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
        Protected idx.i = y * *internal\stride + x
        *buf\v[idx] = __KMixEffect(*ob\v[idx], *buf\v[idx], strength, maskA)
      Next
    Next
    __KReleaseImage(*orig)
  EndIf
  __KUnlockImage(*internal)
  ProcedureReturn r
EndProcedure

Procedure.i GaussianBlur(*img.KImage, sigma.d, mask.i = 0, rect.i = 0, strength.d = 1.0)
  Protected rad.i = Int(sigma * 2.0 + 0.5)
  If rad < 1 : rad = Int(sigma + 0.5) : EndIf
  If rad < 1 : rad = 1 : EndIf
  ProcedureReturn Blur(*img, rad, mask, rect, strength)
EndProcedure

Procedure.i Glow(*img.KImage, color.l, radius.d = 8.0, strength.d = 1.0, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *orig.__KImage = __KCloneInternal(*internal)
  If *orig = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *glow.__KImage = __KCloneInternal(*internal)
  If *glow = 0
    __KReleaseImage(*orig)
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *gb.__KLongBuf = *glow\pixels
  Protected total.q = IntQ(*glow\width) * IntQ(*glow\height)
  Protected i.i
  For i = 0 To total - 1
    Protected a.i = (*gb\v[i] >> 24) & $FF
    *gb\v[i] = ColorWithAlpha(color, a)
  Next
  Protected rad.i = Int(radius + 0.5)
  If rad < 1 : rad = 1 : EndIf
  __KBoxBlur(*glow, rad, 2)
  Protected *ob.__KLongBuf = *orig\pixels
  Protected *db.__KLongBuf = *internal\pixels
  Protected *mb.__KLongBuf = *glow\pixels
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  Protected x.i, y.i
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
      Protected idx.i = y * *internal\stride + x
      Protected ga.i = (*mb\v[idx] >> 24) & $FF
      Protected ca.l = ColorWithAlpha(*mb\v[idx], Int(ga * __KClampD(strength, 0.0, 1.0) + 0.5))
      Protected base.l = *ob\v[idx]
      Protected over.l = ColorBlendOver(base, ca)
      *db\v[idx] = __KMixEffect(base, over, 1.0, maskA)
    Next
  Next
  __KReleaseImage(*glow)
  __KReleaseImage(*orig)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i DropShadow(*img.KImage, color.l = $80000000, offsetX.i = 2, offsetY.i = 2, blurRadius.d = 4.0, strength.d = 1.0, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected w.i = *internal\width
  Protected h.i = *internal\height
  Protected *orig.__KImage = __KCloneInternal(*internal)
  If *orig = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *shadow.__KImage = __KCreateImageRaw(w, h, 32, 0)
  If *shadow = 0
    __KReleaseImage(*orig)
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *ob.__KLongBuf = *orig\pixels
  Protected *sb.__KLongBuf = *shadow\pixels
  Protected total.q = IntQ(w) * IntQ(h)
  Protected i.i
  For i = 0 To total - 1
    *sb\v[i] = ColorWithAlpha(color, (*ob\v[i] >> 24) & $FF)
  Next
  Protected rad.i = Int(blurRadius + 0.5)
  If rad >= 1
    __KBoxBlur(*shadow, rad, 2)
  EndIf
  ; Shift the shadow.
  Protected *shift.__KImage = __KCreateImageRaw(w, h, 32, 0)
  If *shift = 0
    __KReleaseImage(*shadow)
    __KReleaseImage(*orig)
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *shb.__KLongBuf = *shift\pixels
  Protected x.i, y.i, sx.i, sy.i, c.l
  For y = 0 To h - 1
    For x = 0 To w - 1
      sx = x - offsetX
      sy = y - offsetY
      If sx >= 0 And sy >= 0 And sx < w And sy < h
        c = *sb\v[sy * w + sx]
        Protected sa.i = (c >> 24) & $FF
        If sa > 0
          *shb\v[y * w + x] = ColorWithAlpha(c, Int(sa * __KClampD(strength, 0.0, 1.0) + 0.5))
        EndIf
      EndIf
    Next
  Next
  Protected *db.__KLongBuf = *internal\pixels
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
      Protected idx.i = y * *internal\stride + x
      Protected combined.l = ColorBlendOver(*shb\v[idx], *ob\v[idx])
      *db\v[idx] = __KMixEffect(*ob\v[idx], combined, 1.0, maskA)
    Next
  Next
  __KReleaseImage(*shift)
  __KReleaseImage(*shadow)
  __KReleaseImage(*orig)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i Outline(*img.KImage, color.l, width.i = 1, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If width < 1 : width = 1 : EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected w.i = *internal\width
  Protected h.i = *internal\height
  Protected *orig.__KImage = __KCloneInternal(*internal)
  If *orig = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *ob.__KLongBuf = *orig\pixels
  Protected *db.__KLongBuf = *internal\pixels
  Protected x.i, y.i, kx.i, ky.i, c.l, maxA.i
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected idx.i = y * *internal\stride + x
      c = *ob\v[idx]
      If ((c >> 24) & $FF) >= 128
        Continue
      EndIf
      maxA = 0
      For ky = -width To width
        For kx = -width To width
          If kx = 0 And ky = 0
            Continue
          EndIf
          Protected px.i = x + kx
          Protected py.i = y + ky
          If px < 0 Or py < 0 Or px >= w Or py >= h
            Continue
          EndIf
          Protected na.i = (*ob\v[py * w + px] >> 24) & $FF
          If na > maxA
            maxA = na
          EndIf
        Next
      Next
      If maxA > 0
        Protected oc.l = ColorWithAlpha(color, maxA)
        Protected base.l = *ob\v[idx]
        Protected combined.l = ColorBlendOver(oc, base)
        *db\v[idx] = __KMixEffect(base, combined, 1.0, __KEffectMaskAt(*maskInternal, x, y))
      EndIf
    Next
  Next
  __KReleaseImage(*orig)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i ChromaticAberration(*img.KImage, amount.i = 2, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *orig.__KImage = __KCloneInternal(*internal)
  If *orig = 0
    __KUnlockImage(*internal)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  Protected *ob.__KLongBuf = *orig\pixels
  Protected *db.__KLongBuf = *internal\pixels
  Protected w.i = *internal\width
  Protected h.i = *internal\height
  Protected x.i, y.i
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected idx.i = y * *internal\stride + x
      Protected cr.l = *ob\v[y * w + x]
      Protected lx.i = x - amount : If lx < 0 : lx = 0 : EndIf
      Protected rx.i = x + amount : If rx >= w : rx = w - 1 : EndIf
      Protected rl.l = *ob\v[y * w + lx]
      Protected bl.l = *ob\v[y * w + rx]
      Protected eff.l = Color(rl & $FF, (cr >> 8) & $FF, (bl >> 16) & $FF, (cr >> 24) & $FF)
      *db\v[idx] = __KMixEffect(cr, eff, 1.0, __KEffectMaskAt(*maskInternal, x, y))
    Next
  Next
  __KReleaseImage(*orig)
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i Scanlines(*img.KImage, spacing.i = 4, strength.d = 0.35, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If spacing < 1 : spacing = 1 : EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  Protected x.i, y.i, c.l
  Protected f.d = 1.0 - __KClampD(strength, 0.0, 1.0)
  For y = y0\value To y1\value - 1
    If (y % spacing) <> 0
      Continue
    EndIf
    For x = x0\value To x1\value - 1
      Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
      If maskA <= 0.0
        Continue
      EndIf
      c = *buf\v[y * *internal\stride + x]
      Protected scr.i = c & $FF
      Protected scg.i = (c >> 8) & $FF
      Protected scb.i = (c >> 16) & $FF
      Protected eff.l = Color(Int(scr * f), Int(scg * f), Int(scb * f), (c >> 24) & $FF)
      *buf\v[y * *internal\stride + x] = __KMixEffect(c, eff, 1.0, maskA)
    Next
  Next
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i Halftone(*img.KImage, cellSize.i = 6, mask.i = 0, rect.i = 0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  If cellSize < 2 : cellSize = 2 : EndIf
  Protected *internal.__KImage = *img\handle
  __KLockImage(*internal)
  Protected *buf.__KLongBuf = *internal\pixels
  Protected *maskInternal.__KMask = __KEffectMaskPtr(mask)
  Protected x0.KIntRef, y0.KIntRef, x1.KIntRef, y1.KIntRef
  __KEffectRange(*internal, __KEffectRectPtr(rect), @x0, @y0, @x1, @y1)
  Protected x.i, y.i, c.l
  Protected cellX.i, cellY.i, dx.i, dy.i
  Protected lum.d, rad.d, dist.d
  For y = y0\value To y1\value - 1
    For x = x0\value To x1\value - 1
      Protected maskA.d = __KEffectMaskAt(*maskInternal, x, y)
      If maskA <= 0.0
        Continue
      EndIf
      c = *buf\v[y * *internal\stride + x]
      Protected hlr.i = c & $FF
      Protected hlg.i = (c >> 8) & $FF
      Protected hlb.i = (c >> 16) & $FF
      lum = (hlr * 0.299 + hlg * 0.587 + hlb * 0.114) / 255.0
      cellX = (x / cellSize) * cellSize
      cellY = (y / cellSize) * cellSize
      dx = x - cellX - cellSize / 2
      dy = y - cellY - cellSize / 2
      dist = Sqr(dx * dx + dy * dy) / (cellSize * 0.5)
      If dist <= lum
        Protected v.i = 255
        Protected eff.l = Color(v, v, v, (c >> 24) & $FF)
        *buf\v[y * *internal\stride + x] = __KMixEffect(c, eff, 1.0, maskA)
      Else
        Protected eff2.l = Color(0, 0, 0, (c >> 24) & $FF)
        *buf\v[y * *internal\stride + x] = __KMixEffect(c, eff2, 1.0, maskA)
      EndIf
    Next
  Next
  __KUnlockImage(*internal)
  ProcedureReturn 1
EndProcedure

Procedure.i ApplyEffect(*img.KImage, effect.i, amount.d = 1.0, radius.d = 0.0, color.l = #KROMA_TRANSPARENT, mask.i = 0, rect.i = 0)
  Select effect
    Case #KROMA_EFFECT_BLUR     : ProcedureReturn Blur(*img, radius, mask, rect, amount)
    Case #KROMA_EFFECT_GAUSSIAN : ProcedureReturn GaussianBlur(*img, radius, mask, rect, amount)
    Case #KROMA_EFFECT_GRAYSCALE : ProcedureReturn Grayscale(*img, amount, mask, rect)
    Case #KROMA_EFFECT_SEPIA     : ProcedureReturn Sepia(*img, amount, mask, rect)
    Case #KROMA_EFFECT_INVERT    : ProcedureReturn Invert(*img, amount, mask, rect)
    Case #KROMA_EFFECT_BRIGHTNESS: ProcedureReturn AdjustBrightness(*img, amount, mask, rect)
    Case #KROMA_EFFECT_CONTRAST  : ProcedureReturn AdjustContrast(*img, amount, mask, rect)
    Case #KROMA_EFFECT_SATURATION: ProcedureReturn AdjustSaturation(*img, amount, mask, rect)
    Case #KROMA_EFFECT_HUE       : ProcedureReturn HueRotate(*img, amount, mask, rect)
    Case #KROMA_EFFECT_TEMPERATURE: ProcedureReturn AdjustTemperature(*img, amount, mask, rect)
    Case #KROMA_EFFECT_THRESHOLD : ProcedureReturn Threshold(*img, Int(amount), mask, rect)
    Case #KROMA_EFFECT_POSTERIZE : ProcedureReturn Posterize(*img, Int(amount), mask, rect)
    Case #KROMA_EFFECT_GAMMA     : ProcedureReturn GammaCorrection(*img, amount, mask, rect)
    Case #KROMA_EFFECT_SHARPEN   : ProcedureReturn Sharpen(*img, amount, mask, rect)
    Case #KROMA_EFFECT_EMBOSS    : ProcedureReturn Emboss(*img, amount, mask, rect)
    Case #KROMA_EFFECT_EDGE      : ProcedureReturn EdgeDetect(*img, amount, mask, rect)
    Case #KROMA_EFFECT_PIXELATE  : ProcedureReturn Pixelate(*img, Int(radius), mask, rect)
    Case #KROMA_EFFECT_NOISE     : ProcedureReturn AddNoise(*img, amount, Int(radius), mask, rect)
    Case #KROMA_EFFECT_VIGNETTE  : ProcedureReturn Vignette(*img, amount, radius, mask, rect)
    Case #KROMA_EFFECT_TINT      : ProcedureReturn Tint(*img, color, amount, mask, rect)
    Case #KROMA_EFFECT_COLORIZE  : ProcedureReturn Colorize(*img, color, mask, rect)
    Case #KROMA_EFFECT_DUOTONE   : ProcedureReturn Duotone(*img, color, #KROMA_WHITE, mask, rect)
    Case #KROMA_EFFECT_GLOW      : ProcedureReturn Glow(*img, color, radius, amount, mask, rect)
    Case #KROMA_EFFECT_DROPSHADOW: ProcedureReturn DropShadow(*img, color, Int(radius), Int(radius), radius, amount, mask, rect)
    Case #KROMA_EFFECT_OUTLINE   : ProcedureReturn Outline(*img, color, Int(radius), mask, rect)
    Case #KROMA_EFFECT_CHROMATIC : ProcedureReturn ChromaticAberration(*img, Int(radius), mask, rect)
    Case #KROMA_EFFECT_SCANLINES : ProcedureReturn Scanlines(*img, Int(radius), amount, mask, rect)
    Case #KROMA_EFFECT_HALFTONE  : ProcedureReturn Halftone(*img, Int(radius), mask, rect)
  EndSelect
  ProcedureReturn __KError(#KROMA_ERROR_UNSUPPORTED)
EndProcedure

Procedure.i __KApplyEffectMasked(*img.__KImage, effect.i, amount.d, radius.d, color.l, *mask.__KImage, *rect.KRect)
  If *img = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected w.KImage
  w\handle = *img
  Protected mw.KMask
  mw\handle = *mask
  Protected maskPtr.i = 0
  If *mask
    maskPtr = @mw
  EndIf
  Protected rectPtr.i = 0
  If *rect
    rectPtr = *rect
  EndIf
  ProcedureReturn ApplyEffect(@w, effect, amount, radius, color, maskPtr, rectPtr)
EndProcedure