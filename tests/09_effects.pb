; ============================================================================
;  Kroma tests - image effects, masks and effect regions
; ============================================================================

#TESTING_ASCII = 1

XIncludeFile "../Libs/Testing.pb-main/Testing.pbi"
XIncludeFile "../Kroma.pbi"
XIncludeFile "test_helpers.pbi"

Suite("Kroma / effects")

Procedure KromaEffectSolid(color.l, w.i = 64, h.i = 64)
  ProcedureReturn Kroma::NewImage(w, h, color)
EndProcedure

Procedure KromaEffectSplit()
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Kroma::FillRect(0, 0, 32, 64, Kroma::#KROMA_RED, *ctx)
  Kroma::FillRect(32, 0, 32, 64, Kroma::#KROMA_BLUE, *ctx)
  Kroma::Finish(*ctx)
  ProcedureReturn *img
EndProcedure

Procedure KromaEffectPattern()
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Kroma::FillCheckerboard(0, 0, 64, 64, 16, 16, Kroma::Color(220, 60, 40), Kroma::Color(30, 80, 200), *ctx)
  Kroma::FillCircle(32, 32, 12, Kroma::#KROMA_WHITE, *ctx)
  Kroma::Finish(*ctx)
  ProcedureReturn *img
EndProcedure

Procedure.i KromaEffectDiff(*a.Kroma::KImage, *b.Kroma::KImage)
  Protected x.i, y.i
  Protected n.i = 0
  For y = 0 To Kroma::GetImageHeight(*a) - 1
    For x = 0 To Kroma::GetImageWidth(*a) - 1
      If Not Kroma::ColorEqual(Kroma::GetPixel(*a, x, y), Kroma::GetPixel(*b, x, y))
        n = n + 1
      EndIf
    Next
  Next
  ProcedureReturn n
EndProcedure

Test(ColorTransformEffects)
  Define *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  Define px.l

  Assert(Kroma::Grayscale(*img, 1.0))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert(Abs(Red(px) - Green(px)) <= 1)
  Assert(Abs(Green(px) - Blue(px)) <= 1)
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  Assert(Kroma::Sepia(*img, 1.0))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert(Red(px) > Green(px))
  Assert(Green(px) > Blue(px))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  Assert(Kroma::Invert(*img, 1.0))
  px = Kroma::GetPixel(*img, 32, 32)
  AssertInRange(Red(px), 56, 54)
  AssertInRange(Green(px), 156, 154)
  AssertInRange(Blue(px), 206, 204)
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  Assert(Kroma::AdjustBrightness(*img, 40.0))
  Assert(Red(Kroma::GetPixel(*img, 32, 32)) > 200)
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(120, 120, 120))
  Define before.l = Kroma::GetPixel(*img, 32, 32)
  Assert(Kroma::AdjustContrast(*img, 1.8))
  Assert(Not Kroma::ColorEqual(Kroma::GetPixel(*img, 32, 32), before))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  Assert(Kroma::AdjustSaturation(*img, 0.0))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert(Abs(Red(px) - Green(px)) <= 1)
  Assert(Abs(Green(px) - Blue(px)) <= 1)
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  before = Kroma::GetPixel(*img, 32, 32)
  Assert(Kroma::HueRotate(*img, 120.0))
  Assert(Not Kroma::ColorEqual(Kroma::GetPixel(*img, 32, 32), before))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(128, 128, 128))
  before = Kroma::GetPixel(*img, 32, 32)
  Assert(Kroma::AdjustTemperature(*img, 60.0))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert(Red(px) > Blue(px))
  Assert(Not Kroma::ColorEqual(px, before))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  Assert(Kroma::Threshold(*img, 128))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert((Red(px) = 0 Or Red(px) = 255))
  Assert((Green(px) = 0 Or Green(px) = 255))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(200, 100, 50))
  Assert(Kroma::Posterize(*img, 2))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert((Red(px) = 0 Or Red(px) = 255))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(120, 120, 120))
  before = Kroma::GetPixel(*img, 32, 32)
  Assert(Kroma::GammaCorrection(*img, 2.2))
  Assert(Not Kroma::ColorEqual(Kroma::GetPixel(*img, 32, 32), before))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(120, 120, 120))
  Assert(Kroma::Levels(*img, 32.0, 224.0, 1.0, 0.0, 255.0))
  Assert(Not Kroma::ColorEqual(Kroma::GetPixel(*img, 32, 32), Kroma::Color(120, 120, 120)))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(160, 120, 90))
  Assert(Kroma::Tint(*img, Kroma::#KROMA_RED, 0.75))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert(Red(px) > Green(px))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(160, 120, 90))
  Assert(Kroma::Colorize(*img, Kroma::#KROMA_BLUE))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert(Blue(px) >= Red(px))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::Color(160, 120, 90))
  Assert(Kroma::Duotone(*img, Kroma::Color(20, 20, 60), Kroma::Color(240, 220, 180)))
  px = Kroma::GetPixel(*img, 32, 32)
  Assert(Blue(px) > 0)
  Kroma::DestroyImage(*img)
EndTest(ColorTransformEffects)

Test(BlurEffects)
  Define *a = KromaEffectSplit()
  Define *b = KromaEffectSplit()
  Define pxA.l = Kroma::GetPixel(*a, 32, 32)
  Assert(Kroma::Blur(*a, 5.0))
  Define px.l = Kroma::GetPixel(*a, 32, 32)
  Assert(Not Kroma::ColorEqual(px, pxA))
  Assert(Red(px) > 0 Or Blue(px) > 0)
  Assert(Kroma::GaussianBlur(*b, 3.0))
  Assert(Not Kroma::ColorEqual(Kroma::GetPixel(*b, 32, 32), Kroma::GetPixel(*b, 0, 32)))
  Assert(Kroma::Blur(*a, 0.0))
  Kroma::DestroyImage(*a)
  Kroma::DestroyImage(*b)
EndTest(BlurEffects)

Test(ConvolutionAndTextureEffects)
  Define *img = KromaEffectPattern()
  Define *ref = KromaEffectPattern()
  Define *noiseA = KromaEffectSplit()
  Define *noiseB = KromaEffectSplit()

  Assert(Kroma::Sharpen(*img, 1.5))
  Assert(KromaEffectDiff(*img, *ref) > 0)
  Kroma::DestroyImage(*img)
  *img = KromaEffectPattern()
  Assert(Kroma::Emboss(*img, 1.0))
  Assert(KromaEffectDiff(*img, *ref) > 0)
  Kroma::DestroyImage(*img)
  *img = KromaEffectPattern()
  Assert(Kroma::EdgeDetect(*img, 1.0))
  Assert(KromaEffectDiff(*img, *ref) > 0)
  Kroma::DestroyImage(*img)

  *img = KromaEffectSplit()
  Assert(Kroma::Pixelate(*img, 8))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 1, 1), Kroma::GetPixel(*img, 6, 6)))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 40, 40), Kroma::GetPixel(*img, 45, 45)))
  Kroma::DestroyImage(*img)

  Assert(Kroma::AddNoise(*noiseA, 0.25, 7))
  Assert(Kroma::AddNoise(*noiseB, 0.25, 7))
  Assert(KromaEffectDiff(*noiseA, *noiseB) = 0)
  Assert(KromaEffectDiff(*noiseA, *ref) > 0)
  Kroma::DestroyImage(*noiseA)
  Kroma::DestroyImage(*noiseB)

  *img = KromaEffectSolid(Kroma::#KROMA_WHITE, 64, 64)
  Assert(Kroma::Vignette(*img, 0.9, 0.8))
  Assert(Red(Kroma::GetPixel(*img, 0, 0)) < Red(Kroma::GetPixel(*img, 32, 32)))
  Kroma::DestroyImage(*img)

  *img = KromaEffectPattern()
  Assert(Kroma::ChromaticAberration(*img, 4))
  Assert(KromaEffectDiff(*img, *ref) > 0)
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::#KROMA_WHITE, 64, 64)
  Assert(Kroma::Scanlines(*img, 2, 0.6))
  Assert(Not Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::GetPixel(*img, 10, 11)))
  Kroma::DestroyImage(*img)

  *img = KromaEffectPattern()
  Assert(Kroma::Halftone(*img, 6))
  Assert(KromaEffectDiff(*img, *ref) > 0)
  Kroma::DestroyImage(*img)

  Kroma::DestroyImage(*ref)
EndTest(ConvolutionAndTextureEffects)

Test(AlphaEffects)
  Define *img = Kroma::NewImage(64, 64, Kroma::#KROMA_TRANSPARENT)
  Define *ctx = Kroma::Begin(*img)
  Kroma::FillCircle(32, 32, 10, Kroma::#KROMA_RED, *ctx)
  Kroma::Finish(*ctx)

  Define outline.l = Kroma::GetPixel(*img, 22, 32)
  Assert(Kroma::Glow(*img, Kroma::#KROMA_WHITE, 8.0, 1.0))
  Assert(Not Kroma::ColorEqual(Kroma::GetPixel(*img, 32, 32), Kroma::GetPixel(*img, 10, 10)))
  Kroma::DestroyImage(*img)

  *img = Kroma::NewImage(64, 64, Kroma::#KROMA_TRANSPARENT)
  *ctx = Kroma::Begin(*img)
  Kroma::FillCircle(32, 32, 10, Kroma::#KROMA_RED, *ctx)
  Kroma::Finish(*ctx)
  Assert(Kroma::DropShadow(*img, Kroma::Color(0, 0, 0, 160), 4, 4, 6.0, 1.0))
  Assert(Alpha(Kroma::GetPixel(*img, 46, 46)) > 0)
  Kroma::DestroyImage(*img)

  *img = Kroma::NewImage(64, 64, Kroma::#KROMA_TRANSPARENT)
  *ctx = Kroma::Begin(*img)
  Kroma::FillCircle(32, 32, 10, Kroma::#KROMA_RED, *ctx)
  Kroma::Finish(*ctx)
  Assert(Kroma::Outline(*img, Kroma::#KROMA_WHITE, 2))
  Assert(KromaTestCountInk(*img, 38, 28, 48, 38, Kroma::#KROMA_TRANSPARENT) > 0)
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 32, 32), Kroma::#KROMA_RED))
  Kroma::DestroyImage(*img)
EndTest(AlphaEffects)

Test(ApplyEffectAllConstants)
  Define effects.i
  Dim list.i(27)
  list(0) = Kroma::#KROMA_EFFECT_BLUR
  list(1) = Kroma::#KROMA_EFFECT_GAUSSIAN
  list(2) = Kroma::#KROMA_EFFECT_GRAYSCALE
  list(3) = Kroma::#KROMA_EFFECT_SEPIA
  list(4) = Kroma::#KROMA_EFFECT_INVERT
  list(5) = Kroma::#KROMA_EFFECT_BRIGHTNESS
  list(6) = Kroma::#KROMA_EFFECT_CONTRAST
  list(7) = Kroma::#KROMA_EFFECT_SATURATION
  list(8) = Kroma::#KROMA_EFFECT_HUE
  list(9) = Kroma::#KROMA_EFFECT_TEMPERATURE
  list(10) = Kroma::#KROMA_EFFECT_THRESHOLD
  list(11) = Kroma::#KROMA_EFFECT_POSTERIZE
  list(12) = Kroma::#KROMA_EFFECT_GAMMA
  list(13) = Kroma::#KROMA_EFFECT_SHARPEN
  list(14) = Kroma::#KROMA_EFFECT_EMBOSS
  list(15) = Kroma::#KROMA_EFFECT_EDGE
  list(16) = Kroma::#KROMA_EFFECT_PIXELATE
  list(17) = Kroma::#KROMA_EFFECT_NOISE
  list(18) = Kroma::#KROMA_EFFECT_VIGNETTE
  list(19) = Kroma::#KROMA_EFFECT_TINT
  list(20) = Kroma::#KROMA_EFFECT_COLORIZE
  list(21) = Kroma::#KROMA_EFFECT_DUOTONE
  list(22) = Kroma::#KROMA_EFFECT_GLOW
  list(23) = Kroma::#KROMA_EFFECT_DROPSHADOW
  list(24) = Kroma::#KROMA_EFFECT_OUTLINE
  list(25) = Kroma::#KROMA_EFFECT_CHROMATIC
  list(26) = Kroma::#KROMA_EFFECT_SCANLINES
  list(27) = Kroma::#KROMA_EFFECT_HALFTONE

  For effects = 0 To 27
    Define *img = KromaEffectSolid(Kroma::Color(180, 120, 60))
    Assert(Kroma::ApplyEffect(*img, list(effects), 1.0, 4.0, Kroma::#KROMA_RED))
    Kroma::DestroyImage(*img)
  Next

  Define *img = KromaEffectSolid(Kroma::#KROMA_WHITE)
  AssertEqual(Kroma::ApplyEffect(*img, 9999, 1.0, 1.0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_UNSUPPORTED)
  Kroma::DestroyImage(*img)
  AssertEqual(Kroma::ApplyEffect(0, Kroma::#KROMA_EFFECT_INVERT, 1.0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
EndTest(ApplyEffectAllConstants)

Test(MaskAndRegionEffects)
  Define *img = KromaEffectSolid(Kroma::#KROMA_WHITE, 64, 64)
  Define *mask = Kroma::NewMask(64, 64, 0)
  Assert(Kroma::MaskFillRect(*mask, 0, 0, 32, 64, 255))
  Define maskPtr.i = *mask
  Assert(Kroma::Invert(*img, 1.0, maskPtr))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::#KROMA_BLACK))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 50, 10), Kroma::#KROMA_WHITE))
  Kroma::DestroyImage(*img)
  Kroma::FreeMask(*mask)

  *img = KromaEffectSolid(Kroma::#KROMA_WHITE, 64, 64)
  Define rc.Kroma::KRect
  Kroma::MakeRect(0, 0, 32, 32, @rc)
  Assert(Kroma::Invert(*img, 1.0, 0, @rc))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::#KROMA_BLACK))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 50, 50), Kroma::#KROMA_WHITE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 50, 10), Kroma::#KROMA_WHITE))
  Kroma::DestroyImage(*img)

  *img = KromaEffectSolid(Kroma::#KROMA_WHITE, 64, 64)
  *mask = Kroma::NewMask(64, 64, 0)
  Kroma::MaskFillRect(*mask, 0, 0, 64, 32, 255)
  maskPtr = *mask
  Assert(Kroma::ApplyEffect(*img, Kroma::#KROMA_EFFECT_INVERT, 1.0, 0.0, Kroma::#KROMA_TRANSPARENT, maskPtr, 0))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 10), Kroma::#KROMA_BLACK))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 10, 50), Kroma::#KROMA_WHITE))
  Kroma::DestroyImage(*img)
  Kroma::FreeMask(*mask)
EndTest(MaskAndRegionEffects)

RunAll()
