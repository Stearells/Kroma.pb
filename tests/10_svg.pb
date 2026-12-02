; ============================================================================
;  Kroma tests - SVG parsing, sizing and rendering
; ============================================================================

#TESTING_ASCII = 1

XIncludeFile "../Libs/Testing.pb-main/Testing.pbi"
XIncludeFile "../Kroma.pbi"
XIncludeFile "test_helpers.pbi"

Suite("Kroma / svg")

Procedure.s KromaSvgBasic()
  ProcedureReturn "<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64'>" +
                  "<rect x='0' y='0' width='32' height='32' fill='#ff0000'/>" +
                  "<circle cx='48' cy='16' r='12' fill='#0000ff'/>" +
                  "<path d='M4 40 L60 40 L60 60 Z' fill='#00ff00'/>" +
                  "</svg>"
EndProcedure

Procedure.s KromaSvgStyled()
  ProcedureReturn "<svg xmlns='http://www.w3.org/2000/svg' width='96' height='96'>" +
                  "<rect x='8' y='8' width='40' height='30' rx='6' fill='#ff8800' stroke='#ffffff' stroke-width='2'/>" +
                  "<ellipse cx='70' cy='24' rx='14' ry='8' fill='#00ffff'/>" +
                  "<line x1='8' y1='60' x2='88' y2='60' stroke='#ff00ff' stroke-width='3'/>" +
                  "<polygon points='10,90 40,70 70,90' fill='#8888ff'/>" +
                  "<polyline points='70,70 80,80 90,70' fill='none' stroke='#ffff00' stroke-width='2'/>" +
                  "<g transform='translate(4,4)'><rect x='60' y='80' width='10' height='10' fill='#ffffff'/></g>" +
                  "<text x='10' y='50' font-size='12' fill='#ffffff'>Hi</text>" +
                  "</svg>"
EndProcedure

Test(SVGSize)
  Define w.Kroma::KDoubleRef
  Define h.Kroma::KDoubleRef
  Assert(Kroma::GetSVGSize(KromaSvgBasic(), @w, @h))
  AssertApproxEqual(w\value, 64.0, 0.001)
  AssertApproxEqual(h\value, 64.0, 0.001)

  Assert(Kroma::GetSVGSize("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 200 100'></svg>", @w, @h))
  AssertApproxEqual(w\value, 200.0, 0.001)
  AssertApproxEqual(h\value, 100.0, 0.001)

  Assert(Kroma::GetSVGSize("<svg></svg>", @w, @h))
  AssertApproxEqual(w\value, 300.0, 0.001)
  AssertApproxEqual(h\value, 150.0, 0.001)

  AssertEqual(Kroma::GetSVGSize("", @w, @h), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_SVG)
  AssertEqual(Kroma::GetSVGSize(KromaSvgBasic(), 0, @h), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
EndTest(SVGSize)

Test(RenderBasicShapes)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_TRANSPARENT)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::RenderSVG(*img, KromaSvgBasic(), 0, 0, 0, 0, 1.0))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 48, 16), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 50, 55), Kroma::#KROMA_GREEN))
  AssertEqual(Alpha(Kroma::GetPixel(*img, 62, 2)), 0)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(RenderBasicShapes)

Test(RenderScaledAndOffset)
  Define *img = Kroma::NewImage(128, 128, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::RenderSVG(*img, KromaSvgBasic(), 0, 0, 128, 128, 1.0))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 20, 20), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 96, 32), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 100, 110), Kroma::#KROMA_GREEN))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)

  *img = Kroma::NewImage(128, 128, Kroma::#KROMA_BLACK)
  *ctx = Kroma::Begin(*img)
  Assert(Kroma::RenderSVG(*img, KromaSvgBasic(), 48, 48, 32, 32, 1.0))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 52, 52), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, (48 + 24), (48 + 8)), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 2, 2), Kroma::#KROMA_BLACK))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(RenderScaledAndOffset)

Test(RenderOpacity)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::RenderSVG(*img, KromaSvgBasic(), 0, 0, 64, 64, 0.5))
  Define px.l = Kroma::GetPixel(*img, 10, 10)
  Assert(Red(px) > 60)
  Assert(Red(px) < 200)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)

  *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  *ctx = Kroma::Begin(*img)
  Assert(Kroma::RenderSVG(*img, KromaSvgBasic(), 0, 0, 64, 64, 0.0))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::#KROMA_BLACK))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(RenderOpacity)

Test(RenderStyledShapes)
  Define *img = Kroma::NewImage(96, 96, Kroma::#KROMA_TRANSPARENT)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::RenderSVG(*img, KromaSvgStyled(), 0, 0, 0, 0, 1.0))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 20, 20), Kroma::Color(255, 136, 0)))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 2, 2), Kroma::#KROMA_TRANSPARENT))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 70, 24), Kroma::#KROMA_CYAN))
  Assert(KromaTestHasColor(*img, 8, 58, 88, 63, Kroma::#KROMA_MAGENTA))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 40, 85), Kroma::Color(136, 136, 255)))
  Assert(KromaTestHasColor(*img, 65, 78, 95, 90, Kroma::#KROMA_WHITE))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(RenderStyledShapes)

Test(RenderWithoutContext)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Assert(Kroma::RenderSVG(*img, KromaSvgBasic(), 0, 0, 0, 0, 1.0))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::#KROMA_RED))
  AssertEqual(Kroma::CurrentContext(), 0)
  Kroma::DestroyImage(*img)

  AssertEqual(Kroma::RenderSVG(0, KromaSvgBasic(), 0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  *img = Kroma::NewImage(32, 32, Kroma::#KROMA_BLACK)
  AssertEqual(Kroma::RenderSVG(*img, "", 0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_SVG)
  Kroma::DestroyImage(*img)
EndTest(RenderWithoutContext)

Test(LoadSVGFileAndMemory)
  KromaTestInit()
  Define path.s = KromaTestPath("sample.svg")
  Define f.i = CreateFile(#PB_Any, path)
  Assert(f <> 0)
  WriteString(f, KromaSvgBasic(), #PB_UTF8)
  CloseFile(f)
  Assert(FileSize(path) > 0)

  Define *img = Kroma::LoadSVGFile(path)
  AssertNotNull(*img)
  AssertEqual(Kroma::GetImageWidth(*img), 64)
  AssertEqual(Kroma::GetImageHeight(*img), 64)
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::#KROMA_RED))
  Kroma::DestroyImage(*img)

  *img = Kroma::LoadSVGFile(path, 100, 50)
  AssertNotNull(*img)
  AssertEqual(Kroma::GetImageWidth(*img), 100)
  AssertEqual(Kroma::GetImageHeight(*img), 50)
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 20, 20), Kroma::#KROMA_RED))
  Kroma::DestroyImage(*img)

  Define svg.s = KromaSvgBasic()
  Define *buf = AllocateMemory(Len(svg) + 1)
  AssertNotNull(*buf)
  PokeS(*buf, svg, -1, #PB_UTF8)
  *img = Kroma::LoadSVGMemory(*buf, MemorySize(*buf))
  AssertNotNull(*img)
  AssertEqual(Kroma::GetImageWidth(*img), 64)
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 48, 16), Kroma::#KROMA_BLUE))
  Kroma::DestroyImage(*img)
  FreeMemory(*buf)

  AssertEqual(Kroma::LoadSVGFile(KromaTestPath("missing.svg")), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_NOT_FOUND)
  AssertEqual(Kroma::LoadSVGFile(""), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_ARGUMENT)
  AssertEqual(Kroma::LoadSVGMemory(0, 0), 0)
EndTest(LoadSVGFileAndMemory)

RunAll()
