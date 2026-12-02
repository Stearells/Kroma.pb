; ============================================================================
;  Kroma - module implementation
;
;  The implementation is split into small, focused include files.  The order
;  below is the dependency order: runtime, value types, surfaces, geometry,
;  paths, rasterizer, paint, context, drawing, effects, SVG and outputs.
; ============================================================================

Module Kroma

  CompilerIf Defined(__KROMA_MODULE_ROOT, #PB_Constant) = 0
    #__KROMA_MODULE_ROOT = #PB_Compiler_FilePath
  CompilerEndIf

  XIncludeFile #PB_Compiler_FilePath + "core/private.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/runtime.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/color.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/geometry.pbi"
  XIncludeFile #PB_Compiler_FilePath + "surface/blend.pbi"
  XIncludeFile #PB_Compiler_FilePath + "image/image.pbi"
  XIncludeFile #PB_Compiler_FilePath + "image/pb.pbi"
  XIncludeFile #PB_Compiler_FilePath + "image/io.pbi"
  XIncludeFile #PB_Compiler_FilePath + "image/transform.pbi"
  XIncludeFile #PB_Compiler_FilePath + "path/path.pbi"
  XIncludeFile #PB_Compiler_FilePath + "path/flatten.pbi"
  XIncludeFile #PB_Compiler_FilePath + "path/stroke.pbi"
  XIncludeFile #PB_Compiler_FilePath + "path/svgpath.pbi"
  XIncludeFile #PB_Compiler_FilePath + "paint/gradient.pbi"
  XIncludeFile #PB_Compiler_FilePath + "raster/raster.pbi"
  XIncludeFile #PB_Compiler_FilePath + "mask/mask.pbi"
  XIncludeFile #PB_Compiler_FilePath + "text/font.pbi"
  XIncludeFile #PB_Compiler_FilePath + "text/text.pbi"
  XIncludeFile #PB_Compiler_FilePath + "context/context.pbi"
  XIncludeFile #PB_Compiler_FilePath + "draw/primitives.pbi"
  XIncludeFile #PB_Compiler_FilePath + "draw/images.pbi"
  XIncludeFile #PB_Compiler_FilePath + "effects/effects.pbi"
  XIncludeFile #PB_Compiler_FilePath + "svg/svg.pbi"
  XIncludeFile #PB_Compiler_FilePath + "output/output.pbi"

EndModule
