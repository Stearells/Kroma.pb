; ============================================================================
;  Kroma - color helpers
; ============================================================================

Procedure.i __KClampI(value.i, lo.i, hi.i)
  If value < lo
    ProcedureReturn lo
  EndIf
  If value > hi
    ProcedureReturn hi
  EndIf
  ProcedureReturn value
EndProcedure

Procedure.d __KClampD(value.d, lo.d, hi.d)
  If value < lo
    ProcedureReturn lo
  EndIf
  If value > hi
    ProcedureReturn hi
  EndIf
  ProcedureReturn value
EndProcedure

Procedure.l __KNormalizeColor(color.l)
  ; PureBasic's RGB() produces a 24-bit value whose alpha byte is zero.  Kroma
  ; treats such a value as opaque while keeping the canonical transparent color
  ; (#KROMA_TRANSPARENT, i.e. zero) transparent.  Use Color()/ColorWithAlpha()
  ; for explicit 32-bit colors.
  If ((color >> 24) & $FF) = 0 And (color & $FFFFFF) <> 0
    color = color | $FF000000
  EndIf
  ProcedureReturn color
EndProcedure

Procedure.l Color(r.i, g.i, b.i, a.i = 255)
  ProcedureReturn (__KClampI(a, 0, 255) << 24) | (__KClampI(b, 0, 255) << 16) | (__KClampI(g, 0, 255) << 8) | __KClampI(r, 0, 255)
EndProcedure

Procedure.l __KHexNibble(c.i)
  If c >= '0' And c <= '9'
    ProcedureReturn c - '0'
  ElseIf c >= 'a' And c <= 'f'
    ProcedureReturn c - 'a' + 10
  ElseIf c >= 'A' And c <= 'F'
    ProcedureReturn c - 'A' + 10
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure.l __KColorName(name.s)
  Select LCase(name)
    Case "transparent" : ProcedureReturn #KROMA_TRANSPARENT
    Case "black"       : ProcedureReturn #KROMA_BLACK
    Case "white"       : ProcedureReturn #KROMA_WHITE
    Case "red"         : ProcedureReturn #KROMA_RED
    Case "green"       : ProcedureReturn #KROMA_GREEN
    Case "lime"        : ProcedureReturn $FF00FF00
    Case "blue"        : ProcedureReturn #KROMA_BLUE
    Case "yellow"      : ProcedureReturn #KROMA_YELLOW
    Case "cyan"        : ProcedureReturn #KROMA_CYAN
    Case "aqua"        : ProcedureReturn #KROMA_CYAN
    Case "magenta"     : ProcedureReturn #KROMA_MAGENTA
    Case "fuchsia"     : ProcedureReturn #KROMA_MAGENTA
    Case "orange"      : ProcedureReturn #KROMA_ORANGE
    Case "gray"        : ProcedureReturn #KROMA_GRAY
    Case "grey"        : ProcedureReturn #KROMA_GRAY
    Case "darkgray"    : ProcedureReturn #KROMA_DARKGRAY
    Case "lightgray"   : ProcedureReturn #KROMA_LIGHTGRAY
    Case "silver"      : ProcedureReturn $FFC0C0C0
    Case "maroon"      : ProcedureReturn $FF000080
    Case "olive"       : ProcedureReturn $FF008080
    Case "navy"        : ProcedureReturn $FF800000
    Case "purple"      : ProcedureReturn $FF800080
    Case "teal"        : ProcedureReturn $FF808000
    Case "pink"        : ProcedureReturn $FFCBC0FF
    Case "gold"        : ProcedureReturn $FF00D7FF
  EndSelect
  ProcedureReturn -1
EndProcedure

Procedure.l ColorHex(hex.s, a.i = 255)
  Protected s.s = Trim(hex)
  If Left(s, 1) = "#"
    s = Mid(s, 2)
  EndIf
  If Len(s) = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf

  Protected named.l = __KColorName(s)
  If named <> -1
    If a <> 255
      named = ColorWithAlpha(named, a)
    EndIf
    ProcedureReturn named
  EndIf

  Protected n.i = Len(s)
  Protected r.i, g.i, b.i, alpha.i = a
  Protected i.i, v.i

  If n = 3 Or n = 4
    For i = 1 To 3
      v = __KHexNibble(Asc(Mid(s, i, 1)))
      If v < 0
        ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
      EndIf
      If i = 1 : r = v * 17
      ElseIf i = 2 : g = v * 17
      Else : b = v * 17
      EndIf
    Next
    If n = 4
      v = __KHexNibble(Asc(Mid(s, 4, 1)))
      If v < 0
        ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
      EndIf
      alpha = v * 17
    EndIf
    ProcedureReturn Color(r, g, b, alpha)
  EndIf

  If n <> 6 And n <> 8
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf

  r = (__KHexNibble(Asc(Mid(s, 1, 1))) << 4) | __KHexNibble(Asc(Mid(s, 2, 1)))
  g = (__KHexNibble(Asc(Mid(s, 3, 1))) << 4) | __KHexNibble(Asc(Mid(s, 4, 1)))
  b = (__KHexNibble(Asc(Mid(s, 5, 1))) << 4) | __KHexNibble(Asc(Mid(s, 6, 1)))
  If r < 0 Or g < 0 Or b < 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If n = 8
    alpha = (__KHexNibble(Asc(Mid(s, 7, 1))) << 4) | __KHexNibble(Asc(Mid(s, 8, 1)))
    If alpha < 0
      ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
    EndIf
  EndIf
  ProcedureReturn Color(r, g, b, alpha)
EndProcedure

Procedure.l ColorWithAlpha(color.l, a.i)
  ProcedureReturn (color & $FFFFFF) | (__KClampI(a, 0, 255) << 24)
EndProcedure

Procedure.l ColorLerp(fromColor.l, toColor.l, t.d)
  t = __KClampD(t, 0.0, 1.0)
  Protected fr.i = fromColor & $FF
  Protected fg.i = (fromColor >> 8) & $FF
  Protected fb.i = (fromColor >> 16) & $FF
  Protected fa.i = (fromColor >> 24) & $FF
  Protected tr.i = toColor & $FF
  Protected tg.i = (toColor >> 8) & $FF
  Protected tb.i = (toColor >> 16) & $FF
  Protected ta.i = (toColor >> 24) & $FF
  ProcedureReturn Color(Int(fr + (tr - fr) * t + 0.5), Int(fg + (tg - fg) * t + 0.5), Int(fb + (tb - fb) * t + 0.5), Int(fa + (ta - fa) * t + 0.5))
EndProcedure

Procedure.l ColorMultiply(color.l, factor.d)
  Protected cr.i = color & $FF
  Protected cg.i = (color >> 8) & $FF
  Protected cb.i = (color >> 16) & $FF
  Protected ca.i = (color >> 24) & $FF
  ProcedureReturn Color(Int(cr * factor + 0.5), Int(cg * factor + 0.5), Int(cb * factor + 0.5), ca)
EndProcedure

Procedure.l ColorLighten(color.l, amount.d)
  amount = __KClampD(amount, 0.0, 1.0)
  ProcedureReturn ColorLerp(color, ColorWithAlpha(#KROMA_WHITE, (color >> 24) & $FF), amount)
EndProcedure

Procedure.l ColorDarken(color.l, amount.d)
  amount = __KClampD(amount, 0.0, 1.0)
  ProcedureReturn ColorLerp(color, ColorWithAlpha(#KROMA_BLACK, (color >> 24) & $FF), amount)
EndProcedure

Procedure.d __KLuma01(color.l)
  Protected r.i = color & $FF
  Protected g.i = (color >> 8) & $FF
  Protected b.i = (color >> 16) & $FF
  ProcedureReturn (r * 0.299 + g * 0.587 + b * 0.114) / 255.0
EndProcedure

Procedure.d ColorLuminance(color.l)
  ProcedureReturn __KLuma01(color)
EndProcedure

Procedure.l ColorGrayscale(color.l)
  Protected v.i = Int(__KLuma01(color) * 255.0 + 0.5)
  ProcedureReturn Color(v, v, v, (color >> 24) & $FF)
EndProcedure

Procedure.l ColorFromHSL(h.d, s.d, l.d, a.i = 255)
  h = h - Int(h / 360.0) * 360.0
  If h < 0
    h + 360.0
  EndIf
  s = __KClampD(s, 0.0, 1.0)
  l = __KClampD(l, 0.0, 1.0)

  Protected c.d = (1.0 - Abs(2.0 * l - 1.0)) * s
  Protected hp.d = h / 60.0
  Protected x.d = c * (1.0 - Abs(hp - Int(hp / 2.0) * 2.0 - 1.0))
  Protected r.d = 0.0
  Protected g.d = 0.0
  Protected b.d = 0.0

  If hp < 1.0
    r = c : g = x
  ElseIf hp < 2.0
    r = x : g = c
  ElseIf hp < 3.0
    g = c : b = x
  ElseIf hp < 4.0
    g = x : b = c
  ElseIf hp < 5.0
    r = x : b = c
  Else
    r = c : b = x
  EndIf

  Protected m.d = l - c / 2.0
  ProcedureReturn Color(Int((r + m) * 255.0 + 0.5), Int((g + m) * 255.0 + 0.5), Int((b + m) * 255.0 + 0.5), a)
EndProcedure

Procedure ColorToHSL(color.l, *hsl.KColorHSL)
  If *hsl = 0
    ProcedureReturn
  EndIf
  Protected ri.i = color & $FF
  Protected gi.i = (color >> 8) & $FF
  Protected bi.i = (color >> 16) & $FF
  Protected r.d = ri / 255.0
  Protected g.d = gi / 255.0
  Protected b.d = bi / 255.0
  Protected maxv.d = r
  If g > maxv : maxv = g : EndIf
  If b > maxv : maxv = b : EndIf
  Protected minv.d = r
  If g < minv : minv = g : EndIf
  If b < minv : minv = b : EndIf
  Protected d.d = maxv - minv
  Protected h.d = 0.0
  Protected s.d = 0.0
  Protected l.d = (maxv + minv) / 2.0

  If d > 0.0
    If l > 0.5
      s = d / (2.0 - maxv - minv)
    Else
      s = d / (maxv + minv)
    EndIf
    If maxv = r
      h = (g - b) / d
      If g < b : h + 6.0 : EndIf
    ElseIf maxv = g
      h = (b - r) / d + 2.0
    Else
      h = (r - g) / d + 4.0
    EndIf
    h * 60.0
  EndIf

  *hsl\h = h
  *hsl\s = s
  *hsl\l = l
  Protected ca.i = (color >> 24) & $FF
  *hsl\a = ca / 255.0
EndProcedure

Procedure.l ColorSaturate(color.l, amount.d)
  Protected hsl.KColorHSL
  ColorToHSL(color, @hsl)
  hsl\s = __KClampD(hsl\s + amount, 0.0, 1.0)
  ProcedureReturn ColorFromHSL(hsl\h, hsl\s, hsl\l, (color >> 24) & $FF)
EndProcedure

Procedure.l ColorDesaturate(color.l, amount.d)
  Protected hsl.KColorHSL
  ColorToHSL(color, @hsl)
  hsl\s = __KClampD(hsl\s - amount, 0.0, 1.0)
  ProcedureReturn ColorFromHSL(hsl\h, hsl\s, hsl\l, (color >> 24) & $FF)
EndProcedure

Procedure.i __KDiv255(v.i)
  ProcedureReturn (v + 1 + (v >> 8)) >> 8
EndProcedure

Procedure.l ColorBlendOver(bottom.l, top.l)
  Protected sa.i = (top >> 24) & $FF
  If sa = 0
    ProcedureReturn bottom
  EndIf
  If sa = 255
    ProcedureReturn top
  EndIf
  Protected da.i = (bottom >> 24) & $FF
  Protected ia.i = 255 - sa
  Protected outA.i = sa + __KDiv255(da * ia)
  If outA = 0
    ProcedureReturn 0
  EndIf
  Protected sr.i = top & $FF
  Protected sg.i = (top >> 8) & $FF
  Protected sb.i = (top >> 16) & $FF
  Protected br.i = bottom & $FF
  Protected bg.i = (bottom >> 8) & $FF
  Protected bb.i = (bottom >> 16) & $FF
  Protected orr.i = (sr * sa * 255 + br * da * ia) / (outA * 255)
  Protected og.i = (sg * sa * 255 + bg * da * ia) / (outA * 255)
  Protected ob.i = (sb * sa * 255 + bb * da * ia) / (outA * 255)
  ProcedureReturn Color(orr, og, ob, outA)
EndProcedure

Procedure.i ColorEqual(a.l, b.l)
  ProcedureReturn Bool(__KNormalizeColor(a) = __KNormalizeColor(b))
EndProcedure
