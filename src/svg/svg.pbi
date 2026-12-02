; ============================================================================
;  Kroma - compact SVG renderer built on the PureBasic XML library
; ============================================================================

Procedure.s __KStyleGet(style.s, key.s)
  If style = ""
    ProcedureReturn ""
  EndIf
  Protected parts.i = CountString(style, ";")
  Protected i.i
  For i = 1 To parts + 1
    Protected decl.s = Trim(StringField(style, i, ";"))
    If decl <> ""
      Protected colon.i = FindString(decl, ":", 1)
      If colon > 0
        Protected k.s = Trim(LCase(Left(decl, colon - 1)))
        If k = LCase(key)
          ProcedureReturn Trim(Mid(decl, colon + 1))
        EndIf
      EndIf
    EndIf
  Next
  ProcedureReturn ""
EndProcedure

Procedure.s __KSVGAttr(*node, name.s, style.s)
  Protected v.s = __KStyleGet(style, name)
  If v = ""
    v = GetXMLAttribute(*node, name)
  EndIf
  ProcedureReturn v
EndProcedure

Procedure.d __KSVGNum(s.s, def.d)
  Protected t.s = Trim(s)
  If t = ""
    ProcedureReturn def
  EndIf
  Protected v.d = ValD(t)
  ProcedureReturn v
EndProcedure

Procedure.l __KSVGColor(s.s, def.l, *has.KIntRef)
  Protected t.s = Trim(s)
  If t = ""
    *has\value = 0
    ProcedureReturn def
  EndIf
  If LCase(t) = "none"
    *has\value = 0
    ProcedureReturn def
  EndIf
  *has\value = 1
  If Left(LCase(t), 4) = "rgb("
    Protected body.s = Mid(t, 5, Len(t) - 5)
    Protected r.i = Int(__KSVGNum(StringField(body, 1, ","), 0))
    Protected g.i = Int(__KSVGNum(StringField(body, 2, ","), 0))
    Protected b.i = Int(__KSVGNum(StringField(body, 3, ","), 0))
    ProcedureReturn Color(r, g, b, 255)
  EndIf
  Protected c.l = ColorHex(t, 255)
  If c = 0 And LCase(t) <> "#000000" And LCase(t) <> "#000" And LCase(t) <> "black"
    *has\value = 0
    ProcedureReturn def
  EndIf
  ProcedureReturn c
EndProcedure

Procedure __KSVGApplyTransform(*ctx.__KContext, s.s)
  If s = ""
    ProcedureReturn
  EndIf
  Protected pos.i = 1
  Protected n.i = Len(s)
  While pos <= n
    Protected open.i = FindString(s, "(", pos)
    If open = 0
      Break
    EndIf
    Protected close.i = FindString(s, ")", open)
    If close = 0
      Break
    EndIf
    Protected name.s = Trim(LCase(Mid(s, pos, open - pos)))
    Protected body.s = Mid(s, open + 1, close - open - 1)
    Protected args.i = CountString(body, ",") + 1
    If CountString(body, " ") > CountString(body, ",")
      args = CountString(body, " ") + 1
    EndIf
    Dim vals.d(args - 1)
    Protected i.i
    For i = 0 To args - 1
      Protected piece.s
      If CountString(body, ",") > 0
        piece = StringField(body, i + 1, ",")
      Else
        piece = StringField(body, i + 1, " ")
      EndIf
      vals(i) = __KSVGNum(piece, 0.0)
    Next
    Select name
      Case "translate"
        Protected ty.d = 0.0
        If args >= 2 : ty = vals(1) : EndIf
        MatrixTranslate(@*ctx\matrix, vals(0), ty)
      Case "scale"
        Protected sy.d = vals(0)
        If args >= 2 : sy = vals(1) : EndIf
        MatrixScale(@*ctx\matrix, vals(0), sy)
      Case "rotate"
        Protected ang.d = vals(0) * #KROMA_DEG2RAD
        If args >= 3
          MatrixTranslate(@*ctx\matrix, vals(1), vals(2))
          MatrixRotate(@*ctx\matrix, ang)
          MatrixTranslate(@*ctx\matrix, -vals(1), -vals(2))
        Else
          MatrixRotate(@*ctx\matrix, ang)
        EndIf
      Case "skewx"
        MatrixSkew(@*ctx\matrix, Tan(vals(0) * #KROMA_DEG2RAD), 0.0)
      Case "skewy"
        MatrixSkew(@*ctx\matrix, 0.0, Tan(vals(0) * #KROMA_DEG2RAD))
      Case "matrix"
        If args >= 6
          Protected m.KMatrix
          m\a = vals(0) : m\b = vals(1)
          m\c = vals(2) : m\d = vals(3)
          m\e = vals(4) : m\f = vals(5)
          Protected out.KMatrix
          MatrixMultiply(@*ctx\matrix, @m, @out)
          *ctx\matrix = out
        EndIf
    EndSelect
    pos = close + 1
  Wend
  MatrixInvert(@*ctx\matrix, @*ctx\inv)
EndProcedure

Procedure __KSVGPoints(s.s, *out.KPath)
  Protected body.s = Trim(s)
  If body = ""
    ProcedureReturn
  EndIf
  Protected count.i = 0
  Protected i.i
  ; Normalize separators to commas.
  Protected norm.s = ""
  For i = 1 To Len(body)
    Protected ch.s = Mid(body, i, 1)
    If ch = "," Or ch = " " Or ch = Chr(9) Or ch = Chr(10) Or ch = Chr(13)
      norm = norm + " "
    Else
      norm = norm + ch
    EndIf
  Next
  ; Collapse duplicate separators.
  Protected parts.i = 0
  Protected lastSpace.i = 0
  Protected clean.s = ""
  For i = 1 To Len(norm)
    ch = Mid(norm, i, 1)
    If ch = " "
      If lastSpace = 0 And Len(clean) > 0
        clean = clean + " "
        lastSpace = 1
      EndIf
    Else
      clean = clean + ch
      lastSpace = 0
    EndIf
  Next
  clean = Trim(clean)
  If clean = ""
    ProcedureReturn
  EndIf
  parts = CountString(clean, " ") + 1
  Protected pairs.i = parts / 2
  If pairs < 1
    ProcedureReturn
  EndIf
  Dim pts.KPoint(pairs - 1)
  For i = 0 To pairs - 1
    pts(i)\x = __KSVGNum(StringField(clean, i * 2 + 1, " "), 0.0)
    pts(i)\y = __KSVGNum(StringField(clean, i * 2 + 2, " "), 0.0)
  Next
  PathAddPolygon(*out, @pts(0), pairs, #True)
EndProcedure

Procedure __KSVGRenderNode(*ctx.__KContext, *node, inheritFill.l, inheritHasFill.i, inheritStroke.l, inheritHasStroke.i, inheritWidth.d, inheritOpacity.d, inheritRule.i, *defs)

  Protected name.s = LCase(GetXMLNodeName(*node))
  If name = "defs"
    ProcedureReturn
  EndIf
  If name = "title" Or name = "desc" Or name = "metadata"
    ProcedureReturn
  EndIf

  Protected style.s = GetXMLAttribute(*node, "style")
  Protected fill.l = inheritFill
  Protected hasFill.i = inheritHasFill
  Protected stroke.l = inheritStroke
  Protected hasStroke.i = inheritHasStroke
  Protected strokeWidth.d = inheritWidth
  Protected opacity.d = inheritOpacity
  Protected fillRule.i = inheritRule
  Protected hasTmp.KIntRef

  Protected fv.s = __KSVGAttr(*node, "fill", style)
  If fv <> ""
    fill = __KSVGColor(fv, fill, @hasTmp)
    hasFill = hasTmp\value
  EndIf
  Protected sv.s = __KSVGAttr(*node, "stroke", style)
  If sv <> ""
    stroke = __KSVGColor(sv, stroke, @hasTmp)
    hasStroke = hasTmp\value
  EndIf
  Protected sw.s = __KSVGAttr(*node, "stroke-width", style)
  If sw <> ""
    strokeWidth = __KSVGNum(sw, strokeWidth)
  EndIf
  Protected ov.s = __KSVGAttr(*node, "opacity", style)
  If ov <> ""
    opacity = opacity * __KClampD(__KSVGNum(ov, 1.0), 0.0, 1.0)
  EndIf
  Protected fov.s = __KSVGAttr(*node, "fill-opacity", style)
  Protected fillOpacity.d = 1.0
  If fov <> ""
    fillOpacity = __KClampD(__KSVGNum(fov, 1.0), 0.0, 1.0)
  EndIf
  Protected sov.s = __KSVGAttr(*node, "stroke-opacity", style)
  Protected strokeOpacity.d = 1.0
  If sov <> ""
    strokeOpacity = __KClampD(__KSVGNum(sov, 1.0), 0.0, 1.0)
  EndIf
  Protected fr.s = __KSVGAttr(*node, "fill-rule", style)
  If LCase(fr) = "evenodd"
    fillRule = #KROMA_FILL_EVENODD
  EndIf

  Protected saved.KMatrix
  MatrixCopy(@*ctx\matrix, @saved)
  Protected tr.s = GetXMLAttribute(*node, "transform")
  __KSVGApplyTransform(*ctx, tr)

  Protected *p.KPath = 0
  Dim pts.KPoint(0)

  Select name
    Case "svg", "g", "a", "symbol"
      ; Container: recurse into children.
    Case "rect"
      Protected rx.d = __KSVGNum(__KSVGAttr(*node, "rx", style), 0.0)
      Protected ry.d = __KSVGNum(__KSVGAttr(*node, "ry", style), rx)
      If ry = 0.0 : ry = rx : EndIf
      If rx > 0.0 Or ry > 0.0
        *p = NewPath()
        PathAddRoundRect(*p, __KSVGNum(GetXMLAttribute(*node, "x"), 0.0), __KSVGNum(GetXMLAttribute(*node, "y"), 0.0), __KSVGNum(GetXMLAttribute(*node, "width"), 0.0), __KSVGNum(GetXMLAttribute(*node, "height"), 0.0), rx, ry)
      Else
        *p = NewPath()
        PathAddRect(*p, __KSVGNum(GetXMLAttribute(*node, "x"), 0.0), __KSVGNum(GetXMLAttribute(*node, "y"), 0.0), __KSVGNum(GetXMLAttribute(*node, "width"), 0.0), __KSVGNum(GetXMLAttribute(*node, "height"), 0.0))
      EndIf
    Case "circle"
      *p = NewPath()
      PathAddCircle(*p, __KSVGNum(GetXMLAttribute(*node, "cx"), 0.0), __KSVGNum(GetXMLAttribute(*node, "cy"), 0.0), __KSVGNum(GetXMLAttribute(*node, "r"), 0.0))
    Case "ellipse"
      *p = NewPath()
      PathAddEllipse(*p, __KSVGNum(GetXMLAttribute(*node, "cx"), 0.0), __KSVGNum(GetXMLAttribute(*node, "cy"), 0.0), __KSVGNum(GetXMLAttribute(*node, "rx"), 0.0), __KSVGNum(GetXMLAttribute(*node, "ry"), 0.0))
    Case "line"
      *p = NewPath()
      PathMoveTo(*p, __KSVGNum(GetXMLAttribute(*node, "x1"), 0.0), __KSVGNum(GetXMLAttribute(*node, "y1"), 0.0))
      PathLineTo(*p, __KSVGNum(GetXMLAttribute(*node, "x2"), 0.0), __KSVGNum(GetXMLAttribute(*node, "y2"), 0.0))
      hasFill = 0
      hasStroke = 1
    Case "polyline", "polygon"
      *p = NewPath()
      __KSVGPoints(GetXMLAttribute(*node, "points"), *p)
      If name = "polyline"
        hasFill = 0
      EndIf
    Case "path"
      Protected d.s = GetXMLAttribute(*node, "d")
      If d <> ""
        *p = PathFromSVG(d)
      EndIf
  EndSelect

  If *p
    If hasFill
      Protected fa.i = (fill >> 24) & $FF
      Protected fc.l = ColorWithAlpha(fill, Int(fa * fillOpacity * opacity + 0.5))
      Protected temp.__KPaint
      temp\kind = #__K_PAINT_SOLID
      temp\color = fc
      __KDrawPathRule(*ctx, *p, @temp, 0, -1.0, fillRule)
    EndIf
    If hasStroke And strokeWidth > 0.0
      Protected sa.i = (stroke >> 24) & $FF
      Protected sc.l = ColorWithAlpha(stroke, Int(sa * strokeOpacity * opacity + 0.5))
      Protected st.__KPaint
      st\kind = #__K_PAINT_SOLID
      st\color = sc
      __KDrawPathRule(*ctx, *p, @st, 1, strokeWidth, #KROMA_FILL_NONZERO)
    EndIf
    FreePath(*p)
  EndIf

  If name = "text"
    Protected tx.d = __KSVGNum(GetXMLAttribute(*node, "x"), 0.0)
    Protected ty.d = __KSVGNum(GetXMLAttribute(*node, "y"), 0.0)
    Protected fs.d = __KSVGNum(__KSVGAttr(*node, "font-size", style), 16.0)
    Protected txt.s = Trim(GetXMLNodeText(*node))
    If txt <> ""
      Protected tflags.i = 0
      Protected fw.s = __KSVGAttr(*node, "font-weight", style)
      If fw = "bold" Or fw = "700" Or fw = "800" Or fw = "900"
        tflags = tflags | #KROMA_TEXT_BOLD
      EndIf
      Protected fst.s = __KSVGAttr(*node, "font-style", style)
      If fst = "italic" Or fst = "oblique"
        tflags = tflags | #KROMA_TEXT_ITALIC
      EndIf
      Protected ffam.s = __KSVGAttr(*node, "font-family", style)
      If ffam = "" : ffam = "Arial" : EndIf
      Protected *font.KFont = NewFont(ffam, fs, tflags)
      If *font
        Protected ascent.d = TextAscent(*font)
        Protected anchor.s = __KSVGAttr(*node, "text-anchor", style)
        If anchor <> ""
          Protected tw.d = MeasureTextWidth(txt, *font)
          If anchor = "middle"
            tx = tx - tw * 0.5
          ElseIf anchor = "end"
            tx = tx - tw
          EndIf
        EndIf
        SetFont(*font, *ctx\pub)
        Protected tfa.i = (fill >> 24) & $FF
        SetTextColor(ColorWithAlpha(fill, Int(tfa * fillOpacity * opacity + 0.5)), *ctx\pub)
        DrawString(txt, tx, ty - ascent, #KROMA_CURRENT, *ctx\pub)
        DestroyFont(*font)
      EndIf
    EndIf
  EndIf

  ; Recurse.
  Protected child = ChildXMLNode(*node)
  While child
    __KSVGRenderNode(*ctx, child, fill, hasFill, stroke, hasStroke, strokeWidth, opacity, fillRule, *defs)
    child = NextXMLNode(child)
  Wend

  MatrixCopy(@saved, @*ctx\matrix)
  MatrixInvert(@*ctx\matrix, @*ctx\inv)
EndProcedure

Procedure.i __KSVGGetViewBox(*node, *minX.KDoubleRef, *minY.KDoubleRef, *vbW.KDoubleRef, *vbH.KDoubleRef)
  Protected vb.s = GetXMLAttribute(*node, "viewBox")
  If vb = ""
    *minX\value = 0.0 : *minY\value = 0.0
    *vbW\value = 0.0 : *vbH\value = 0.0
    ProcedureReturn 0
  EndIf
  Protected norm.s = Trim(vb)
  Protected i.i
  Protected clean.s = ""
  For i = 1 To Len(norm)
    Protected ch.s = Mid(norm, i, 1)
    If ch = "," Or ch = Chr(9) Or ch = Chr(10) Or ch = Chr(13)
      clean = clean + " "
    Else
      clean = clean + ch
    EndIf
  Next
  clean = Trim(clean)
  While FindString(clean, "  ", 1) > 0
    clean = ReplaceString(clean, "  ", " ")
  Wend
  *minX\value = __KSVGNum(StringField(clean, 1, " "), 0.0)
  *minY\value = __KSVGNum(StringField(clean, 2, " "), 0.0)
  *vbW\value = __KSVGNum(StringField(clean, 3, " "), 0.0)
  *vbH\value = __KSVGNum(StringField(clean, 4, " "), 0.0)
  ProcedureReturn 1
EndProcedure

Procedure.i __KSVGParse(svg.s)
  __KEnsureInit()
  Protected xml.i = ParseXML(#PB_Any, svg)
  If xml = 0
    ProcedureReturn __KError(#KROMA_ERROR_SVG)
  EndIf
  ProcedureReturn xml
EndProcedure

Procedure.i GetSVGSize(svg.s, *width.KDoubleRef, *height.KDoubleRef)
  If *width = 0 Or *height = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected xml.i = __KSVGParse(svg)
  If xml = 0
    ProcedureReturn 0
  EndIf
  Protected root = MainXMLNode(xml)
  If root = 0
    FreeXML(xml)
    ProcedureReturn __KError(#KROMA_ERROR_SVG)
  EndIf
  Protected w.d = 0.0, h.d = 0.0
  Protected minX.KDoubleRef, minY.KDoubleRef, vbW.KDoubleRef, vbH.KDoubleRef
  If root
    w = __KSVGNum(GetXMLAttribute(root, "width"), 0.0)
    h = __KSVGNum(GetXMLAttribute(root, "height"), 0.0)
    If w <= 0.0 Or h <= 0.0
      If __KSVGGetViewBox(root, @minX, @minY, @vbW, @vbH)
        If w <= 0.0 : w = vbW\value : EndIf
        If h <= 0.0 : h = vbH\value : EndIf
      EndIf
    EndIf
  EndIf
  FreeXML(xml)
  If w <= 0.0 : w = 300.0 : EndIf
  If h <= 0.0 : h = 150.0 : EndIf
  *width\value = w
  *height\value = h
  ProcedureReturn 1
EndProcedure

Procedure.i __KParseSVGToImage(svg.s, outW.i, outH.i)
  Protected xml.i = __KSVGParse(svg)
  If xml = 0
    ProcedureReturn 0
  EndIf
  Protected root = MainXMLNode(xml)
  If root = 0
    FreeXML(xml)
    ProcedureReturn __KError(#KROMA_ERROR_SVG)
  EndIf
  Protected minX.KDoubleRef, minY.KDoubleRef, vbW.KDoubleRef, vbH.KDoubleRef
  Protected hasVB.i = __KSVGGetViewBox(root, @minX, @minY, @vbW, @vbH)
  Protected w.d = outW
  Protected h.d = outH
  If w <= 0.0
    w = __KSVGNum(GetXMLAttribute(root, "width"), 0.0)
  EndIf
  If h <= 0.0
    h = __KSVGNum(GetXMLAttribute(root, "height"), 0.0)
  EndIf
  If hasVB
    If w <= 0.0 : w = vbW\value : EndIf
    If h <= 0.0 : h = vbH\value : EndIf
  EndIf
  If w <= 0.0 : w = 300.0 : EndIf
  If h <= 0.0 : h = 150.0 : EndIf
  If w > 16384.0 : w = 16384.0 : EndIf
  If h > 16384.0 : h = 16384.0 : EndIf

  Protected outWi.i = Int(w + 0.5)
  Protected outHi.i = Int(h + 0.5)
  Protected *img.__KImage = __KCreateImageRaw(outWi, outHi, 32, #KROMA_TRANSPARENT)
  If *img = 0
    FreeXML(xml)
    ProcedureReturn 0
  EndIf
  Protected *wrapper.KImage = AllocateStructure(KImage)
  If *wrapper = 0
    __KReleaseImage(*img)
    FreeXML(xml)
    ProcedureReturn 0
  EndIf
  *wrapper\handle = *img
  Protected *ctxPub.KContext = Begin(*wrapper)
  If *ctxPub = 0
    FreeStructure(*wrapper)
    __KReleaseImage(*img)
    FreeXML(xml)
    ProcedureReturn 0
  EndIf
  Protected *ctx.__KContext = *ctxPub\handle

  Protected scaleW.d = outWi
  Protected scaleH.d = outHi
  Protected ox.d = 0.0, oy.d = 0.0
  If hasVB And vbW\value > 0.0 And vbH\value > 0.0
    scaleW = vbW\value
    scaleH = vbH\value
    ox = minX\value
    oy = minY\value
  EndIf
  Protected sx.d = outWi / scaleW
  Protected sy.d = outHi / scaleH
  MatrixScale(@*ctx\matrix, sx, sy)
  MatrixTranslate(@*ctx\matrix, -ox, -oy)
  MatrixInvert(@*ctx\matrix, @*ctx\inv)

  Protected *defs = 0
  __KSVGRenderNode(*ctx, root, #KROMA_BLACK, 1, #KROMA_TRANSPARENT, 0, 1.0, 1.0, #KROMA_FILL_NONZERO, *defs)
  Finish(*ctxPub)
  FreeXML(xml)
  ProcedureReturn *wrapper
EndProcedure

Procedure.i RenderSVG(*img.KImage, svg.s, x.d = 0.0, y.d = 0.0, width.d = 0.0, height.d = 0.0, opacity.d = 1.0)
  If *img = 0 Or *img\handle = 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_HANDLE)
  EndIf
  Protected *svg.KImage = __KParseSVGToImage(svg, 0, 0)
  If *svg = 0
    ProcedureReturn 0
  EndIf
  ; RenderSVG always targets *img, even when another context is active.  Begin()
  ; pushes a new context and Finish() restores the caller's context.
  Protected *ctxPub.KContext = Begin(*img)
  If *ctxPub = 0
    DestroyImage(*svg)
    ProcedureReturn 0
  EndIf
  Protected *internal.__KImage = *svg\handle
  If width <= 0.0 : width = *internal\width : EndIf
  If height <= 0.0 : height = *internal\height : EndIf
  Protected r.i = BlitImage(*svg, x, y, width, height, opacity, *ctxPub)
  Finish(*ctxPub)
  DestroyImage(*svg)
  ProcedureReturn r
EndProcedure

Procedure.i LoadSVGFile(path.s, width.i = 0, height.i = 0)
  __KEnsureInit()
  If path = ""
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  If FileSize(path) < 0
    ProcedureReturn __KError(#KROMA_ERROR_NOT_FOUND)
  EndIf
  Protected f.i = ReadFile(#PB_Any, path)
  If f = 0
    ProcedureReturn __KError(#KROMA_ERROR_IO)
  EndIf
  Protected svg.s = ReadString(f, #PB_File_IgnoreEOL)
  While Not Eof(f)
    svg = svg + Chr(10) + ReadString(f, #PB_File_IgnoreEOL)
  Wend
  CloseFile(f)
  ProcedureReturn __KParseSVGToImage(svg, width, height)
EndProcedure

Procedure.i LoadSVGMemory(*buffer, size.i, width.i = 0, height.i = 0)
  __KEnsureInit()
  If *buffer = 0 Or size <= 0
    ProcedureReturn __KError(#KROMA_ERROR_INVALID_ARGUMENT)
  EndIf
  Protected svg.s = PeekS(*buffer, size, #PB_UTF8)
  If svg = ""
    svg = PeekS(*buffer, size, #PB_Ascii)
  EndIf
  ProcedureReturn __KParseSVGToImage(svg, width, height)
EndProcedure
