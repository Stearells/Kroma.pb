; ============================================================================
;  Kroma.pbi - a modern 2D graphics framework for PureBasic
;
;  Kroma is an immediate-mode, software-rendered 2D graphics library with a
;  focus on images, paths, effects, text and interoperability with the native
;  PureBasic 2DDrawing / VectorDrawing model.
;
;  Quick start:
;
;    XIncludeFile "Kroma.pbi"
;
;    *img = Kroma::NewImage(640, 480, Kroma::#KROMA_WHITE)
;    *ctx = Kroma::Begin(*img)
;      Kroma::SetFillColor(Kroma::Color(30, 120, 220))
;      Kroma::FillRoundRect(40, 40, 240, 120, 18, 18)
;      Kroma::DrawString("Hello, Kroma!", 40, 200)
;    Kroma::Finish(*ctx)
;    Kroma::SaveImageFile(*img, "hello.png")
;    Kroma::DestroyImage(*img)
;
;  License: MIT
; ============================================================================

CompilerIf Defined(KROMA_PB_INCLUDED, #PB_Constant)
  CompilerError "Kroma.pbi is already included."
CompilerEndIf
#KROMA_PB_INCLUDED = #True

CompilerIf Defined(KROMA_SRC_ROOT, #PB_Constant) = 0
  #KROMA_SRC_ROOT = #PB_Compiler_FilePath
CompilerEndIf

XIncludeFile #KROMA_SRC_ROOT + "src/kroma_declare.pbi"
XIncludeFile #KROMA_SRC_ROOT + "src/kroma_module.pbi"
