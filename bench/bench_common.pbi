; ============================================================================
;  Kroma benchmark harness
;
;  Shared timing helpers for the files in bench/.  PureBasic's
;  ElapsedMilliseconds() is millisecond based, so each benchmark repeats an
;  operation enough times for the measurement to be meaningful; ns/op is the
;  derived per-iteration cost and is only comparable on the same machine.
;
;    BenchStart(title)           print a table header
;    BenchBegin()                start one measurement
;    BenchStop(name, iterations) stop, print a row and return ns/op
;    BenchConsume(value)         feed a result into a global sink
;    BenchDone()                 print the footer and "BENCH: OK"
; ============================================================================

EnableExplicit

Global g_benchStart.q
Global g_benchSink.q

Macro BenchConsume(Value)
  g_benchSink = g_benchSink ! (Value)
EndMacro

Procedure BenchStart(title.s)
  g_benchSink = 0
  PrintN("")
  PrintN("== " + title + " ==")
  PrintN(RSet("case", 42) + RSet("iterations", 12) + RSet("total ms", 12) + RSet("ns/op", 14))
  PrintN(RSet("", 80, "-"))
EndProcedure

Procedure BenchBegin()
  g_benchStart = ElapsedMilliseconds()
EndProcedure

Procedure.d BenchStop(name.s, iterations.i)
  Protected elapsed.q = ElapsedMilliseconds() - g_benchStart
  If elapsed < 1
    elapsed = 1
  EndIf
  If iterations < 1
    iterations = 1
  EndIf
  Protected totalMs.d = elapsed
  Protected perOp.d = (elapsed * 1000000.0) / iterations
  PrintN(RSet(name, 42) + RSet(Str(iterations), 12) + RSet(StrD(totalMs, 1), 12) + RSet(StrD(perOp, 1), 14))
  ProcedureReturn perOp
EndProcedure

Procedure BenchDone()
  PrintN(RSet("", 80, "-"))
  PrintN("sink=" + Str(g_benchSink))
  PrintN("BENCH: OK")
EndProcedure
