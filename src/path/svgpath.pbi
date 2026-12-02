; ============================================================================
;  Kroma - SVG path data parser
; ============================================================================

Procedure __KSVGSep(c.i)
  ProcedureReturn Bool(c = 32 Or c = 9 Or c = 10 Or c = 13 Or c = 44)
EndProcedure

Procedure.i __KSVGSkip(s.s, pos.i)
  While pos <= Len(s)
    If Not __KSVGSep(Asc(Mid(s, pos, 1)))
      Break
    EndIf
    pos = pos + 1
  Wend
  ProcedureReturn pos
EndProcedure

Procedure.i __KSVGReadNumber(s.s, *pos.__KIntRef, *value.__KDoubleRef)
  Protected pos.i = *pos\value
  pos = __KSVGSkip(s, pos)
  Protected start.i = pos
  Protected c.i = Asc(Mid(s, pos, 1))
  If c = 43 Or c = 45
    pos = pos + 1
    c = Asc(Mid(s, pos, 1))
  EndIf
  Protected digits.i = 0
  While c >= 48 And c <= 57
    pos = pos + 1
    digits = digits + 1
    c = Asc(Mid(s, pos, 1))
  Wend
  If c = 46
    pos = pos + 1
    c = Asc(Mid(s, pos, 1))
    While c >= 48 And c <= 57
      pos = pos + 1
      digits = digits + 1
      c = Asc(Mid(s, pos, 1))
    Wend
  EndIf
  If digits = 0
    *pos\value = start
    *value\value = 0.0
    ProcedureReturn 0
  EndIf
  c = Asc(Mid(s, pos, 1))
  If c = 101 Or c = 69
    Protected save.i = pos
    pos = pos + 1
    c = Asc(Mid(s, pos, 1))
    If c = 43 Or c = 45
      pos = pos + 1
      c = Asc(Mid(s, pos, 1))
    EndIf
    Protected edigits.i = 0
    While c >= 48 And c <= 57
      pos = pos + 1
      edigits = edigits + 1
      c = Asc(Mid(s, pos, 1))
    Wend
    If edigits = 0
      pos = save
    EndIf
  EndIf
  *value\value = ValD(Mid(s, start, pos - start))
  *pos\value = pos
  ProcedureReturn 1
EndProcedure

Procedure.i __KSVGReadFlag(s.s, *pos.__KIntRef, *value.__KIntRef)
  Protected pos.i = *pos\value
  pos = __KSVGSkip(s, pos)
  Protected c.i = Asc(Mid(s, pos, 1))
  If c <> 48 And c <> 49
    ProcedureReturn 0
  EndIf
  *value\value = c - 48
  *pos\value = pos + 1
  ProcedureReturn 1
EndProcedure

Procedure.i __KPathFromSVGData(svg.s)
  __KEnsureInit()
  Protected *p.__KPath = __KPathCreate()
  If *p = 0
    ProcedureReturn 0
  EndIf
  Protected s.s = Trim(svg)
  Protected n.i = Len(s)
  Protected pos.i = 1
  Protected cmd.i = 0
  Protected cx.d = 0.0, cy.d = 0.0
  Protected sx.d = 0.0, sy.d = 0.0
  Protected lastCtrlX.d = 0.0, lastCtrlY.d = 0.0
  Protected lastCmd.i = 0
  Protected v.KDoubleRef
  Protected iv.KIntRef
  Protected rel.i = 0
  Protected c.i
  Protected firstMove.i = 0

  While pos <= n
    pos = __KSVGSkip(s, pos)
    If pos > n
      Break
    EndIf
    c = Asc(Mid(s, pos, 1))
    If (c >= 65 And c <= 90) Or (c >= 97 And c <= 122)
      cmd = c
      pos = pos + 1
      rel = Bool(c >= 97)
    Else
      If cmd = 0
        Break
      EndIf
      ; Implicit repeat: M/m becomes L/l after the first pair.
      If cmd = 77 : cmd = 76 : EndIf
      If cmd = 109 : cmd = 108 : EndIf
    EndIf

    Select cmd
      Case 77, 109 ; M / m
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected mx.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected my.d = v\value
        If rel
          mx = cx + mx
          my = cy + my
        EndIf
        cx = mx : cy = my
        sx = mx : sy = my
        __KPathPush(*p, #__K_PATH_MOVE, 2)
        __KPathNum(*p, cx)
        __KPathNum(*p, cy)
        firstMove = 1
        lastCmd = cmd
        If rel
          cmd = 108
        Else
          cmd = 76
        EndIf
        lastCtrlX = cx : lastCtrlY = cy

      Case 76, 108 ; L / l
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected lx.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected ly.d = v\value
        If rel
          lx = cx + lx
          ly = cy + ly
        EndIf
        cx = lx : cy = ly
        __KPathPush(*p, #__K_PATH_LINE, 2)
        __KPathNum(*p, cx)
        __KPathNum(*p, cy)
        lastCmd = cmd
        lastCtrlX = cx : lastCtrlY = cy

      Case 72, 104 ; H / h
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        If rel
          cx = cx + v\value
        Else
          cx = v\value
        EndIf
        __KPathPush(*p, #__K_PATH_LINE, 2)
        __KPathNum(*p, cx)
        __KPathNum(*p, cy)
        lastCmd = cmd
        lastCtrlX = cx : lastCtrlY = cy

      Case 86, 118 ; V / v
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        If rel
          cy = cy + v\value
        Else
          cy = v\value
        EndIf
        __KPathPush(*p, #__K_PATH_LINE, 2)
        __KPathNum(*p, cx)
        __KPathNum(*p, cy)
        lastCmd = cmd
        lastCtrlX = cx : lastCtrlY = cy

      Case 67, 99 ; C / c
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected c1x.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected c1y.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected c2x.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected c2y.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected ex.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected ey.d = v\value
        If rel
          c1x = cx + c1x : c1y = cy + c1y
          c2x = cx + c2x : c2y = cy + c2y
          ex = cx + ex : ey = cy + ey
        EndIf
        __KPathPush(*p, #__K_PATH_CUBIC, 6)
        __KPathNum(*p, c1x) : __KPathNum(*p, c1y)
        __KPathNum(*p, c2x) : __KPathNum(*p, c2y)
        __KPathNum(*p, ex) : __KPathNum(*p, ey)
        lastCtrlX = c2x : lastCtrlY = c2y
        cx = ex : cy = ey
        lastCmd = cmd

      Case 83, 115 ; S / s
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected s2x.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected s2y.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected sex.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected sey.d = v\value
        If rel
          s2x = cx + s2x : s2y = cy + s2y
          sex = cx + sex : sey = cy + sey
        EndIf
        Protected sc1x.d = cx
        Protected sc1y.d = cy
        If lastCmd = 67 Or lastCmd = 99 Or lastCmd = 83 Or lastCmd = 115
          sc1x = cx * 2.0 - lastCtrlX
          sc1y = cy * 2.0 - lastCtrlY
        EndIf
        __KPathPush(*p, #__K_PATH_CUBIC, 6)
        __KPathNum(*p, sc1x) : __KPathNum(*p, sc1y)
        __KPathNum(*p, s2x) : __KPathNum(*p, s2y)
        __KPathNum(*p, sex) : __KPathNum(*p, sey)
        lastCtrlX = s2x : lastCtrlY = s2y
        cx = sex : cy = sey
        lastCmd = cmd

      Case 81, 113 ; Q / q
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected qcx.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected qcy.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected qx.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected qy.d = v\value
        If rel
          qcx = cx + qcx : qcy = cy + qcy
          qx = cx + qx : qy = cy + qy
        EndIf
        __KPathPush(*p, #__K_PATH_QUAD, 4)
        __KPathNum(*p, qcx) : __KPathNum(*p, qcy)
        __KPathNum(*p, qx) : __KPathNum(*p, qy)
        lastCtrlX = qcx : lastCtrlY = qcy
        cx = qx : cy = qy
        lastCmd = cmd

      Case 84, 116 ; T / t
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected tx.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected ty.d = v\value
        If rel
          tx = cx + tx
          ty = cy + ty
        EndIf
        Protected tcpx.d = cx, tcpy.d = cy
        If lastCmd = 81 Or lastCmd = 113 Or lastCmd = 84 Or lastCmd = 116
          tcpx = cx * 2.0 - lastCtrlX
          tcpy = cy * 2.0 - lastCtrlY
        EndIf
        __KPathPush(*p, #__K_PATH_QUAD, 4)
        __KPathNum(*p, tcpx) : __KPathNum(*p, tcpy)
        __KPathNum(*p, tx) : __KPathNum(*p, ty)
        lastCtrlX = tcpx : lastCtrlY = tcpy
        cx = tx : cy = ty
        lastCmd = cmd

      Case 65, 97 ; A / a
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected arx.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected ary.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected arot.d = v\value
        If Not __KSVGReadFlag(s, @pos, @iv) : Break : EndIf
        Protected alarge.i = iv\value
        If Not __KSVGReadFlag(s, @pos, @iv) : Break : EndIf
        Protected asweep.i = iv\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected aex.d = v\value
        If Not __KSVGReadNumber(s, @pos, @v) : Break : EndIf
        Protected aey.d = v\value
        If rel
          aex = cx + aex
          aey = cy + aey
        EndIf
        ; Emit using a temporary path and append, because PathArcTo derives its
        ; start point from the last command.
        Protected tmp.KPath
        tmp\handle = *p
        PathArcTo(@tmp, arx, ary, arot, alarge, asweep, aex, aey)
        cx = aex : cy = aey
        lastCtrlX = cx : lastCtrlY = cy
        lastCmd = cmd

      Case 90, 122 ; Z / z
        __KPathCmd(*p, #__K_PATH_CLOSE)
        cx = sx : cy = sy
        lastCtrlX = cx : lastCtrlY = cy
        lastCmd = cmd
        firstMove = 0

      Default
        ; Unknown command: skip a number if present, otherwise stop.
        If Not __KSVGReadNumber(s, @pos, @v)
          Break
        EndIf
    EndSelect
  Wend

  Protected *w.KPath = AllocateStructure(KPath)
  If *w = 0
    __KPathRelease(*p)
    ProcedureReturn __KError(#KROMA_ERROR_OUT_OF_MEMORY)
  EndIf
  *w\handle = *p
  ProcedureReturn *w
EndProcedure
