; ============================================================================
;  Kroma - sample asset generator
;
;  Regenerates the PNG content used by the examples and documentation.  Run
;  from the repository root:
;
;      pbcompiler scripts/make_assets.pb /OUTPUT scripts/make_assets.exe /CONSOLE
;      scripts/make_assets.exe
;
;  The SVG artwork in assets/content is authored by hand and is not touched by
;  this program.
; ============================================================================

XIncludeFile "../Kroma.pbi"

EnableExplicit

#OUT$ = "assets/content/"

Procedure SavePNG(*img.Kroma::KImage, name.s)
  Protected path.s = #OUT$ + name
  If Kroma::SaveImageFile(*img, path, Kroma::#KROMA_FORMAT_PNG)
    PrintN("wrote " + path)
  Else
    PrintN("FAILED " + path + " (" + Kroma::LastErrorText() + ")")
  EndIf
  Kroma::DestroyImage(*img)
EndProcedure

Procedure MakeCheckerboard()
  Protected *img = Kroma::NewImage(64, 64, Kroma::Color(32, 36, 52))
  Protected *ctx = Kroma::Begin(*img)
  Kroma::FillCheckerboard(0, 0, 64, 64, 8, 8, Kroma::Color(52, 58, 82), Kroma::Color(32, 36, 52), *ctx)
  Kroma::Finish(*ctx)
  SavePNG(*img, "checker.png")
EndProcedure

Procedure MakeTiles()
  Protected *img = Kroma::NewImage(128, 128, Kroma::Color(18, 22, 38))
  Protected *ctx = Kroma::Begin(*img)
  Protected *grad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(*grad, 0.0, Kroma::Color(94, 242, 214))
  Kroma::GradientAddStop(*grad, 0.5, Kroma::Color(90, 168, 255))
  Kroma::GradientAddStop(*grad, 1.0, Kroma::Color(176, 107, 255))
  Kroma::GradientSetLinear(*grad, 0, 0, 128, 128)
  Kroma::SetFillGradient(*grad, *ctx)
  Kroma::FillRoundRect(8, 8, 112, 112, 24, 24, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(16, 20, 34, 210), *ctx)
  Kroma::FillCircle(42, 46, 22, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FillCircle(86, 46, 22, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FillRoundRect(36, 72, 56, 26, 13, 13, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::#KROMA_WHITE, *ctx)
  Kroma::SetStrokeWidth(3.0, *ctx)
  Kroma::StrokeRoundRect(8, 8, 112, 112, 24, 24, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FreeGradient(*grad)
  Kroma::Finish(*ctx)
  SavePNG(*img, "tiles.png")
EndProcedure

Procedure MakePhoto()
  Protected *img = Kroma::NewImage(320, 200, Kroma::Color(20, 26, 46))
  Protected *ctx = Kroma::Begin(*img)
  Protected y.i
  For y = 0 To 199
    Protected t.d = y / 199.0
    Kroma::FillRect(0, y, 320, 1, Kroma::ColorLerp(Kroma::Color(22, 30, 58), Kroma::Color(78, 46, 106), t), *ctx)
  Next
  Protected *sun = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_RADIAL)
  Kroma::GradientAddStop(*sun, 0.0, Kroma::Color(255, 236, 180))
  Kroma::GradientAddStop(*sun, 0.45, Kroma::Color(255, 176, 92, 220))
  Kroma::GradientAddStop(*sun, 1.0, Kroma::Color(255, 96, 138, 0))
  Kroma::GradientSetRadial(*sun, 238, 58, 86)
  Kroma::SetFillGradient(*sun, *ctx)
  Kroma::FillCircle(238, 58, 86, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FreeGradient(*sun)

  Dim hills.Kroma::KPoint(3)
  hills(0)\x = 0   : hills(0)\y = 200
  hills(1)\x = 0   : hills(1)\y = 132
  hills(2)\x = 150 : hills(2)\y = 92
  hills(3)\x = 320 : hills(3)\y = 200
  Kroma::SetFillColor(Kroma::Color(24, 34, 56), *ctx)
  Kroma::FillPolygon(@hills(0), 4, Kroma::#KROMA_CURRENT, *ctx)

  Dim hills2.Kroma::KPoint(4)
  hills2(0)\x = 0   : hills2(0)\y = 200
  hills2(1)\x = 0   : hills2(1)\y = 162
  hills2(2)\x = 128 : hills2(2)\y = 118
  hills2(3)\x = 250 : hills2(3)\y = 168
  hills2(4)\x = 320 : hills2(4)\y = 138
  Kroma::SetFillColor(Kroma::Color(14, 20, 36), *ctx)
  Kroma::FillPolygon(@hills2(0), 5, Kroma::#KROMA_CURRENT, *ctx)

  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 210), *ctx)
  Kroma::FillCircle(60, 48, 2, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FillCircle(96, 32, 1.5, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FillCircle(140, 62, 2, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FillCircle(286, 36, 1.5, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::Finish(*ctx)
  SavePNG(*img, "photo.png")
EndProcedure

Procedure MakeAvatar()
  Protected *img = Kroma::NewImage(128, 128, Kroma::#KROMA_TRANSPARENT)
  Protected *ctx = Kroma::Begin(*img)
  Protected *grad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(*grad, 0.0, Kroma::Color(94, 242, 214))
  Kroma::GradientAddStop(*grad, 1.0, Kroma::Color(176, 107, 255))
  Kroma::GradientSetLinear(*grad, 0, 0, 128, 128)
  Kroma::SetFillGradient(*grad, *ctx)
  Kroma::FillCircle(64, 64, 60, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(16, 20, 34), *ctx)
  Kroma::FillCircle(64, 50, 20, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FillEllipse(64, 100, 31, 24, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FreeGradient(*grad)
  Kroma::Finish(*ctx)
  SavePNG(*img, "avatar.png")
EndProcedure

Procedure MakeLogo()
  Protected *img = Kroma::NewImage(256, 256, Kroma::#KROMA_TRANSPARENT)
  Protected *ctx = Kroma::Begin(*img)
  Kroma::SetFillColor(Kroma::Color(18, 22, 38), *ctx)
  Kroma::FillRoundRect(8, 8, 240, 240, 56, 56, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(94, 242, 214), *ctx)
  Kroma::FillRoundRect(76, 62, 34, 132, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(90, 168, 255), *ctx)
  Kroma::FillTriangle(110, 128, 186, 64, 186, 104, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(176, 107, 255), *ctx)
  Kroma::FillTriangle(110, 128, 186, 152, 186, 192, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(255, 179, 92), *ctx)
  Kroma::FillCircle(190, 72, 15, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::Finish(*ctx)
  SavePNG(*img, "logo.png")
EndProcedure

Kroma::Init()
CreateDirectory("assets")
CreateDirectory("assets/content")

MakeCheckerboard()
MakeTiles()
MakePhoto()
MakeAvatar()
MakeLogo()

Kroma::Shutdown()
PrintN("Assets generated.")
