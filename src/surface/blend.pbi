; ============================================================================
;  Kroma - pixel blending
; ============================================================================

Declare.i __KSoftLight(src.i, dst.i)

Procedure.i __KBlendPixelPtr(dstPtr, srcColor.l, alpha.i, mode.i)
  If dstPtr = 0
    ProcedureReturn 0
  EndIf
  alpha = __KClampI(alpha, 0, 255)
  If alpha = 0
    ProcedureReturn 1
  EndIf

  Protected dst.l = PeekL(dstPtr)
  Protected sa.i = ((srcColor >> 24) & $FF) * alpha
  sa = __KDiv255(sa)
  If sa = 0
    ProcedureReturn 1
  EndIf

  Protected sr.i = srcColor & $FF
  Protected sg.i = (srcColor >> 8) & $FF
  Protected sb.i = (srcColor >> 16) & $FF
  Protected da.i = (dst >> 24) & $FF
  Protected dr.i = dst & $FF
  Protected dg.i = (dst >> 8) & $FF
  Protected db.i = (dst >> 16) & $FF

  If mode = #KROMA_BLEND_REPLACE
    PokeL(dstPtr, Color(sr, sg, sb, sa))
    ProcedureReturn 1
  EndIf

  Protected outA.i
  Protected ia.i = 255 - sa
  Protected br.i, bg.i, bb.i

  If mode = #KROMA_BLEND_NORMAL
    If sa = 255
      PokeL(dstPtr, Color(sr, sg, sb, 255))
      ProcedureReturn 1
    EndIf
    If da = 0
      PokeL(dstPtr, Color(sr, sg, sb, sa))
      ProcedureReturn 1
    EndIf
    If da = 255
      PokeL(dstPtr, Color(__KDiv255(sr * sa + dr * ia), __KDiv255(sg * sa + dg * ia), __KDiv255(sb * sa + db * ia), 255))
      ProcedureReturn 1
    EndIf
    outA = sa + __KDiv255(da * ia)
    If outA = 0
      PokeL(dstPtr, 0)
      ProcedureReturn 1
    EndIf
    PokeL(dstPtr, Color((sr * sa * 255 + dr * da * ia) / (outA * 255), (sg * sa * 255 + dg * da * ia) / (outA * 255), (sb * sa * 255 + db * da * ia) / (outA * 255), outA))
    ProcedureReturn 1
  EndIf

  ; Blend function operates on straight RGB values.
  Select mode
    Case #KROMA_BLEND_ADD
      br = sr + dr : bg = sg + dg : bb = sb + db
      If br > 255 : br = 255 : EndIf
      If bg > 255 : bg = 255 : EndIf
      If bb > 255 : bb = 255 : EndIf
    Case #KROMA_BLEND_SUBTRACT
      br = dr - sr : bg = dg - sg : bb = db - sb
      If br < 0 : br = 0 : EndIf
      If bg < 0 : bg = 0 : EndIf
      If bb < 0 : bb = 0 : EndIf
    Case #KROMA_BLEND_MULTIPLY
      br = __KDiv255(sr * dr)
      bg = __KDiv255(sg * dg)
      bb = __KDiv255(sb * db)
    Case #KROMA_BLEND_SCREEN
      br = 255 - __KDiv255((255 - sr) * (255 - dr))
      bg = 255 - __KDiv255((255 - sg) * (255 - dg))
      bb = 255 - __KDiv255((255 - sb) * (255 - db))
    Case #KROMA_BLEND_OVERLAY
      If dr < 128 : br = __KDiv255(2 * sr * dr) : Else : br = 255 - __KDiv255(2 * (255 - sr) * (255 - dr)) : EndIf
      If dg < 128 : bg = __KDiv255(2 * sg * dg) : Else : bg = 255 - __KDiv255(2 * (255 - sg) * (255 - dg)) : EndIf
      If db < 128 : bb = __KDiv255(2 * sb * db) : Else : bb = 255 - __KDiv255(2 * (255 - sb) * (255 - db)) : EndIf
    Case #KROMA_BLEND_DARKEN
      br = sr : If dr < br : br = dr : EndIf
      bg = sg : If dg < bg : bg = dg : EndIf
      bb = sb : If db < bb : bb = db : EndIf
    Case #KROMA_BLEND_LIGHTEN
      br = sr : If dr > br : br = dr : EndIf
      bg = sg : If dg > bg : bg = dg : EndIf
      bb = sb : If db > bb : bb = db : EndIf
    Case #KROMA_BLEND_COLOR_DODGE
      If sr >= 255 : br = 255 : Else : br = __KDiv255(dr * 255 / (255 - sr)) : If br > 255 : br = 255 : EndIf : EndIf
      If sg >= 255 : bg = 255 : Else : bg = __KDiv255(dg * 255 / (255 - sg)) : If bg > 255 : bg = 255 : EndIf : EndIf
      If sb >= 255 : bb = 255 : Else : bb = __KDiv255(db * 255 / (255 - sb)) : If bb > 255 : bb = 255 : EndIf : EndIf
    Case #KROMA_BLEND_COLOR_BURN
      If sr <= 0 : br = 0 : Else : br = 255 - __KDiv255((255 - dr) * 255 / sr) : If br < 0 : br = 0 : EndIf : EndIf
      If sg <= 0 : bg = 0 : Else : bg = 255 - __KDiv255((255 - dg) * 255 / sg) : If bg < 0 : bg = 0 : EndIf : EndIf
      If sb <= 0 : bb = 0 : Else : bb = 255 - __KDiv255((255 - db) * 255 / sb) : If bb < 0 : bb = 0 : EndIf : EndIf
    Case #KROMA_BLEND_HARD_LIGHT
      If sr < 128 : br = __KDiv255(2 * sr * dr) : Else : br = 255 - __KDiv255(2 * (255 - sr) * (255 - dr)) : EndIf
      If sg < 128 : bg = __KDiv255(2 * sg * dg) : Else : bg = 255 - __KDiv255(2 * (255 - sg) * (255 - dg)) : EndIf
      If sb < 128 : bb = __KDiv255(2 * sb * db) : Else : bb = 255 - __KDiv255(2 * (255 - sb) * (255 - db)) : EndIf
    Case #KROMA_BLEND_SOFT_LIGHT
      br = __KSoftLight(sr, dr)
      bg = __KSoftLight(sg, dg)
      bb = __KSoftLight(sb, db)
    Case #KROMA_BLEND_DIFFERENCE
      br = Abs(sr - dr) : bg = Abs(sg - dg) : bb = Abs(sb - db)
    Case #KROMA_BLEND_EXCLUSION
      br = sr + dr - __KDiv255(2 * sr * dr)
      bg = sg + dg - __KDiv255(2 * sg * dg)
      bb = sb + db - __KDiv255(2 * sb * db)
    Default
      br = sr : bg = sg : bb = sb
  EndSelect

  outA = sa + __KDiv255(da * ia)
  If outA = 0
    PokeL(dstPtr, 0)
    ProcedureReturn 1
  EndIf
  If da = 255
    PokeL(dstPtr, Color(__KDiv255(br * sa + dr * ia), __KDiv255(bg * sa + dg * ia), __KDiv255(bb * sa + db * ia), 255))
  Else
    PokeL(dstPtr, Color((br * sa * 255 + dr * da * ia) / (outA * 255), (bg * sa * 255 + dg * da * ia) / (outA * 255), (bb * sa * 255 + db * da * ia) / (outA * 255), outA))
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure.i __KSoftLight(src.i, dst.i)
  Protected sf.d = src / 255.0
  Protected df.d = dst / 255.0
  Protected r.d
  Protected d2.d
  If sf <= 0.5
    r = df - (1.0 - 2.0 * sf) * df * (1.0 - df)
  Else
    If df <= 0.25
      d2 = ((16.0 * df - 12.0) * df + 4.0) * df
    Else
      d2 = Sqr(df)
    EndIf
    r = df + (2.0 * sf - 1.0) * (d2 - df)
  EndIf
  ProcedureReturn __KClampI(Int(r * 255.0 + 0.5), 0, 255)
EndProcedure

Procedure.i __KBlendSpanPtr(dstPtr, count.i, srcColor.l, alpha.i, mode.i)
  If dstPtr = 0 Or count <= 0
    ProcedureReturn 0
  EndIf
  Protected *buf.__KLongBuf = dstPtr
  Protected i.i

  alpha = __KClampI(alpha, 0, 255)
  If alpha = 0
    ProcedureReturn 1
  EndIf

  Protected sa.i = __KDiv255(((srcColor >> 24) & $FF) * alpha)
  If sa = 0
    ProcedureReturn 1
  EndIf
  Protected sr.i = srcColor & $FF
  Protected sg.i = (srcColor >> 8) & $FF
  Protected sb.i = (srcColor >> 16) & $FF

  If mode = #KROMA_BLEND_NORMAL And sa = 255
    Protected packed.l = Color(sr, sg, sb, 255)
    For i = 0 To count - 1
      *buf\v[i] = packed
    Next
    ProcedureReturn 1
  EndIf

  If mode = #KROMA_BLEND_NORMAL
    Protected ia.i = 255 - sa
    Protected packed2.l = Color(sr, sg, sb, sa)
    For i = 0 To count - 1
      Protected d.l = *buf\v[i]
      Protected da.i = (d >> 24) & $FF
      If da = 0
        *buf\v[i] = packed2
      ElseIf da = 255
        *buf\v[i] = Color(__KDiv255(sr * sa + (d & $FF) * ia), __KDiv255(sg * sa + ((d >> 8) & $FF) * ia), __KDiv255(sb * sa + ((d >> 16) & $FF) * ia), 255)
      Else
        Protected oa.i = sa + __KDiv255(da * ia)
        *buf\v[i] = Color((sr * sa * 255 + (d & $FF) * da * ia) / (oa * 255), (sg * sa * 255 + ((d >> 8) & $FF) * da * ia) / (oa * 255), (sb * sa * 255 + ((d >> 16) & $FF) * da * ia) / (oa * 255), oa)
      EndIf
    Next
    ProcedureReturn 1
  EndIf

  For i = 0 To count - 1
    __KBlendPixelPtr(@*buf\v[i], srcColor, alpha, mode)
  Next
  ProcedureReturn 1
EndProcedure
