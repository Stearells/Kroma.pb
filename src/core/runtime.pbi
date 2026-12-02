; ============================================================================
;  Kroma - runtime, errors, synchronization, timing
; ============================================================================

CompilerIf #PB_Compiler_OS = #PB_OS_Windows
  Import "Kernel32.lib"
    __KQPC(*count) As "QueryPerformanceCounter"
    __KQPF(*freq) As "QueryPerformanceFrequency"
  EndImport
  Global g_kromaQPCFreq.q = 0
CompilerEndIf

Threaded g_kromaRngState.i = 0

Procedure Init()
  If g_kromaInitLock = 0
    g_kromaInitLock = CreateMutex()
  EndIf
  If g_kromaPBLock = 0
    g_kromaPBLock = CreateMutex()
  EndIf

  If g_kromaInitLock
    LockMutex(g_kromaInitLock)
  EndIf

  If g_kromaInit = 0
    ; Register the native image codecs supplied with PureBasic.  The calls are
    ; harmless when the corresponding plugin is already registered.
    UsePNGImageDecoder()
    UseJPEGImageDecoder()
    UseJPEG2000ImageDecoder()
    UseTIFFImageDecoder()
    UseTGAImageDecoder()
    UseGIFImageDecoder()

    UsePNGImageEncoder()
    UseJPEGImageEncoder()
    UseJPEG2000ImageEncoder()

    CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      If g_kromaQPCFreq = 0
        __KQPF(@g_kromaQPCFreq)
        If g_kromaQPCFreq = 0
          g_kromaQPCFreq = 1
        EndIf
      EndIf
    CompilerEndIf

    g_kromaInit = 1
  EndIf

  If g_kromaInitLock
    UnlockMutex(g_kromaInitLock)
  EndIf
EndProcedure

Procedure Shutdown()
  ; Kroma keeps no process-global host resources that must be freed at exit.
  ; This entry point exists for symmetry and for applications that want to
  ; release the internal text scratch images eagerly.
  g_kromaInit = 0
EndProcedure

Procedure __KEnsureInit()
  If g_kromaInit = 0
    Init()
  EndIf
EndProcedure

Procedure.s Version()
  ProcedureReturn #KROMA_VERSION$
EndProcedure

Procedure.i LastError()
  ProcedureReturn g_kromaError
EndProcedure

Procedure.s LastErrorText()
  If g_kromaErrorText = ""
    ProcedureReturn __KErrorString(g_kromaError)
  EndIf
  ProcedureReturn g_kromaErrorText
EndProcedure

Procedure ClearError()
  g_kromaError = #KROMA_OK
  g_kromaErrorText = ""
EndProcedure

Procedure.s __KErrorString(code.i)
  Select code
    Case #KROMA_OK
      ProcedureReturn "ok"
    Case #KROMA_ERROR_INVALID_ARGUMENT
      ProcedureReturn "invalid argument"
    Case #KROMA_ERROR_OUT_OF_MEMORY
      ProcedureReturn "out of memory"
    Case #KROMA_ERROR_INVALID_HANDLE
      ProcedureReturn "invalid handle"
    Case #KROMA_ERROR_IO
      ProcedureReturn "i/o error"
    Case #KROMA_ERROR_DECODE
      ProcedureReturn "image decode error"
    Case #KROMA_ERROR_ENCODE
      ProcedureReturn "image encode error"
    Case #KROMA_ERROR_UNSUPPORTED
      ProcedureReturn "unsupported operation"
    Case #KROMA_ERROR_STATE
      ProcedureReturn "invalid state"
    Case #KROMA_ERROR_NOT_FOUND
      ProcedureReturn "not found"
    Case #KROMA_ERROR_SVG
      ProcedureReturn "svg parse error"
    Case #KROMA_ERROR_LIMIT
      ProcedureReturn "limit exceeded"
    Default
      ProcedureReturn "unknown error"
  EndSelect
EndProcedure

Procedure.i __KError(code.i)
  g_kromaError = code
  g_kromaErrorText = __KErrorString(code)
  ProcedureReturn 0
EndProcedure

Procedure.i __KErrorText(code.i, message.s)
  g_kromaError = code
  g_kromaErrorText = message
  ProcedureReturn 0
EndProcedure

Procedure.i __KLockImage(*img.__KImage)
  If *img = 0
    ProcedureReturn 0
  EndIf
  CompilerIf #PB_Compiler_Thread
    If *img\lock
      LockMutex(*img\lock)
    EndIf
  CompilerEndIf
  ProcedureReturn 1
EndProcedure

Procedure __KUnlockImage(*img.__KImage)
  If *img = 0
    ProcedureReturn
  EndIf
  CompilerIf #PB_Compiler_Thread
    If *img\lock
      UnlockMutex(*img\lock)
    EndIf
  CompilerEndIf
EndProcedure

Procedure.i __KLockPB()
  __KEnsureInit()
  If g_kromaPBLock
    LockMutex(g_kromaPBLock)
  EndIf
  ProcedureReturn 1
EndProcedure

Procedure __KUnlockPB()
  If g_kromaPBLock
    UnlockMutex(g_kromaPBLock)
  EndIf
EndProcedure

Procedure.q NowMicroseconds()
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    Protected counter.q
    If g_kromaQPCFreq = 0
      Init()
    EndIf
    __KQPC(@counter)
    ProcedureReturn (counter * 1000000) / g_kromaQPCFreq
  CompilerElse
    ProcedureReturn IntQ(ElapsedMilliseconds()) * 1000
  CompilerEndIf
EndProcedure


Procedure.i __KRandomI()
  If g_kromaRngState = 0
    g_kromaRngState = Int(NowMicroseconds()) ! ElapsedMilliseconds() ! $2545F491
    If g_kromaRngState = 0
      g_kromaRngState = $2545F491
    EndIf
  EndIf
  Protected x.i = g_kromaRngState
  x = x ! (x << 13)
  x = x ! (x >> 7)
  x = x ! (x << 17)
  g_kromaRngState = x
  ProcedureReturn x & $7FFFFFFF
EndProcedure

Procedure.d __KRandomUnit()
  Protected v.i = __KRandomI() & $FFFFFF
  ProcedureReturn v / 16777215.0
EndProcedure

Procedure.l ColorRandom()
  ProcedureReturn Color(Random(255), Random(255), Random(255), 255)
EndProcedure