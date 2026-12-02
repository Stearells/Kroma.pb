; ============================================================================
;  Kroma examples - shared helpers
;
;  Every example is a standalone program.  This helper only resolves paths so
;  the examples work no matter which directory they are launched from, and
;  provides a tiny console-friendly save routine.
; ============================================================================

#KROMA_EXAMPLE_DIR$ = #PB_Compiler_FilePath
#KROMA_ASSET_DIR$   = #PB_Compiler_FilePath + "../assets/content/"
#KROMA_OUT_DIR$     = #PB_Compiler_FilePath + "out/"

Procedure.s KromaAsset(name.s)
  ProcedureReturn #KROMA_ASSET_DIR$ + name
EndProcedure

Procedure.s KromaOut(name.s)
  ProcedureReturn #KROMA_OUT_DIR$ + name
EndProcedure

Procedure KromaPrepareOut()
  CreateDirectory(#KROMA_OUT_DIR$)
EndProcedure

; Saves an example render and releases the image. Returns 1 on success.
Procedure KromaSave(*img.Kroma::KImage, name.s)
  KromaPrepareOut()
  Protected path.s = KromaOut(name)
  Protected ok.i = Kroma::SaveImageFile(*img, path, Kroma::#KROMA_FORMAT_PNG)
  If ok
    PrintN("  saved " + path)
  Else
    PrintN("  FAILED " + path + " (" + Kroma::LastErrorText() + ")")
  EndIf
  Kroma::DestroyImage(*img)
  ProcedureReturn ok
EndProcedure

; Loads a PNG from assets/content, or returns 0 when it is missing.
Procedure KromaLoadAsset(name.s)
  ProcedureReturn Kroma::LoadImageFile(KromaAsset(name))
EndProcedure
