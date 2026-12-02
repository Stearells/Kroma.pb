; ============================================================================
;  Kroma example 09 - SVG
;
;  Loads SVG from disk and memory, renders inline SVG at arbitrary sizes,
;  queries intrinsic sizes and demonstrates paths, groups, transforms,
;  opacity, strokes and SVG text.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1220
#H = 940

Procedure SLabel(text.s, x.d, y.d, color.l = $FF96A4C6)
  Kroma::SetTextColor(color)
  Kroma::SetFillColor(color)
  Kroma::DrawString(text, x, y)
EndProcedure

Procedure.s ReadAllText(path.s)
  Protected f.i = ReadFile(#PB_Any, path)
  If f = 0
    ProcedureReturn ""
  EndIf
  Protected text.s = ReadString(f, #PB_File_IgnoreEOL)
  CloseFile(f)
  ProcedureReturn text
EndProcedure

Define samplePath.s = KromaAsset("sample.svg")
Define sampleText.s = ReadAllText(samplePath)
If sampleText = ""
  PrintN("Could not read " + samplePath)
  End
EndIf

Define *img = Kroma::NewImage(#W, #H, Kroma::Color(10, 14, 26))
Define *ctx = Kroma::Begin(*img)

Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(11, 15, 28))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(26, 20, 46))
Kroma::GradientSetLinear(*bg, 0, 0, #W, #H)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)

Define *titleFont = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Define *labelFont = Kroma::NewFont("Segoe UI", 12, Kroma::#KROMA_TEXT_NONE)
Define *smallFont = Kroma::NewFont("Segoe UI", 10, Kroma::#KROMA_TEXT_NONE)
Kroma::SetFont(*titleFont, *ctx)
SLabel("SVG", 46, 46, Kroma::#KROMA_WHITE)
Kroma::SetFont(*labelFont, *ctx)
SLabel("Vector scenes from files or memory, scaled to any size and composited like any other Kroma image.", 48, 96)

; ============================================================================
;  Intrinsic size and file loading
; ============================================================================
Define widthRef.Kroma::KDoubleRef
Define heightRef.Kroma::KDoubleRef
Define infoOk.i = Kroma::GetSVGSize(sampleText, @widthRef, @heightRef)
Define *svgFile = Kroma::LoadSVGFile(samplePath)
Define *svgScaled = Kroma::LoadSVGFile(samplePath, 480, 270)

; Memory loading.
Define f.i = ReadFile(#PB_Any, samplePath)
Define memSize.i = 0
Define *mem = 0
If f
  memSize = Lof(f)
  *mem = AllocateMemory(memSize)
  If *mem
    ReadData(f, *mem, memSize)
  EndIf
  CloseFile(f)
EndIf
Define *svgMemory = 0
If *mem
  *svgMemory = Kroma::LoadSVGMemory(*mem, memSize)
  FreeMemory(*mem)
EndIf

Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(46, 136, 700, 420, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(46, 136, 700, 420, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
If *svgFile
  Kroma::BlitImage(*svgFile, 76, 166, 640, 360, 1.0, *ctx)
EndIf
Kroma::SetFont(*smallFont, *ctx)
SLabel("LoadSVGFile -> " + Str(Kroma::GetImageWidth(*svgFile)) + "x" + Str(Kroma::GetImageHeight(*svgFile)) + "  (640x360 logical scene)", 76, 540)

Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(770, 136, 404, 420, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(770, 136, 404, 420, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Define *logo = Kroma::LoadSVGFile(KromaAsset("logo.svg"), 256, 256)
If *logo
  Kroma::BlitImage(*logo, 844, 166, 256, 256, 1.0, *ctx)
EndIf
Kroma::SetFont(*smallFont, *ctx)
SLabel("logo.svg loaded at 256x256", 844, 434)
SLabel("GetSVGSize = " + StrD(widthRef\value, 1) + " x " + StrD(heightRef\value, 1), 790, 468)
SLabel("LoadSVGFile(sample, 480, 270) = " + Str(Kroma::GetImageWidth(*svgScaled)) + "x" + Str(Kroma::GetImageHeight(*svgScaled)), 790, 490)
If *svgMemory
  SLabel("LoadSVGMemory = " + Str(Kroma::GetImageWidth(*svgMemory)) + "x" + Str(Kroma::GetImageHeight(*svgMemory)), 790, 512)
EndIf
SLabel("GetSVGSize error path: " + Str(Kroma::GetSVGSize("<not-svg", @widthRef, @heightRef)), 790, 534)

; ============================================================================
;  Inline SVG and arbitrary scale
; ============================================================================
Define inline.s = "<svg xmlns='http://www.w3.org/2000/svg' width='420' height='240' viewBox='0 0 420 240'>"
inline + "<rect width='420' height='240' rx='18' fill='#10162a'/>"
inline + "<g transform='translate(28,26)'>"
inline + "<path d='M 0 150 C 40 20 120 20 170 150' fill='none' stroke='#5ef2d6' stroke-width='8' stroke-opacity='0.9'/>"
inline + "<path d='M 40 150 C 80 80 120 80 160 150' fill='none' stroke='#5aa8ff' stroke-width='5'/>"
inline + "<circle cx='230' cy='90' r='54' fill='#ff5c8a' fill-opacity='0.7'/>"
inline + "<circle cx='230' cy='90' r='28' fill='#ffcf7a'/>"
inline + "<rect x='300' y='34' width='72' height='112' rx='16' fill='#b06bff' opacity='0.65'/>"
inline + "<text x='0' y='196' font-family='Arial' font-size='24' font-weight='bold' fill='#e8eeff'>Inline SVG</text>"
inline + "</g></svg>"

Define *inlineImg = Kroma::NewImage(420, 240, Kroma::#KROMA_TRANSPARENT)
Kroma::RenderSVG(*inlineImg, inline, 0, 0, 420, 240, 1.0)

Define *inlineSmall = Kroma::NewImage(210, 120, Kroma::#KROMA_TRANSPARENT)
Kroma::RenderSVG(*inlineSmall, inline, 0, 0, 210, 120, 1.0)

Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(46, 586, 700, 300, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(46, 586, 700, 300, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::BlitImage(*inlineImg, 76, 618, 420, 240, 1.0, *ctx)
Kroma::BlitImage(*inlineSmall, 526, 618, 210, 120, 1.0, *ctx)
Kroma::SetFont(*smallFont, *ctx)
SLabel("RenderSVG(inline, 420x240)", 76, 872)
SLabel("RenderSVG(inline, 210x120)", 526, 872)

; Scaled file copy and opacity test.
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(770, 586, 404, 300, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(770, 586, 404, 300, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
If *svgScaled
  Kroma::BlitImage(*svgScaled, 790, 606, 300, 169, 1.0, *ctx)
EndIf
If *svgMemory
  Kroma::BlitImage(*svgMemory, 990, 606, 160, 90, 0.45, *ctx)
EndIf
Kroma::SetFont(*smallFont, *ctx)
SLabel("480x270 direct load", 790, 800)
SLabel("Memory load, 45%", 990, 800)

If *inlineSmall : Kroma::DestroyImage(*inlineSmall) : EndIf
If *inlineImg : Kroma::DestroyImage(*inlineImg) : EndIf
If *logo : Kroma::DestroyImage(*logo) : EndIf
If *svgMemory : Kroma::DestroyImage(*svgMemory) : EndIf
If *svgScaled : Kroma::DestroyImage(*svgScaled) : EndIf
If *svgFile : Kroma::DestroyImage(*svgFile) : EndIf
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*smallFont)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "09_svg.png")
Kroma::Shutdown()
