; ============================================================================
;  Kroma benchmark - image processing
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "bench_common.pbi"

OpenConsole()
Kroma::Init()

Define *base = Kroma::NewImage(1024, 1024, Kroma::Color(12, 16, 30))
Define *bc = Kroma::Begin(*base)
Define *grad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*grad, 0.0, Kroma::Color(64, 96, 220))
Kroma::GradientAddStop(*grad, 0.45, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*grad, 1.0, Kroma::Color(255, 92, 138))
Kroma::GradientSetLinear(*grad, 0, 0, 1024, 1024)
Kroma::SetFillGradient(*grad, *bc)
Kroma::FillRect(0, 0, 1024, 1024, Kroma::#KROMA_CURRENT, *bc)
Kroma::SetFillColor(Kroma::Color(10, 12, 26, 160), *bc)
Kroma::FillCircle(512, 512, 320, Kroma::#KROMA_CURRENT, *bc)
Kroma::Finish(*bc)
Kroma::FreeGradient(*grad)

BenchStart("images / geometry")

Define i.i
Define *work = 0

BenchBegin()
For i = 0 To 9
  *work = Kroma::CloneImage(*base)
  Kroma::ScaleImage(*work, 256, 256, Kroma::#KROMA_FILTER_BILINEAR)
  BenchConsume(Kroma::GetPixel(*work, 128, 128))
  Kroma::DestroyImage(*work)
Next
BenchStop("ScaleImage 1024->256 bilinear", 10)

BenchBegin()
For i = 0 To 9
  *work = Kroma::CloneImage(*base)
  Kroma::ScaleImage(*work, 256, 256, Kroma::#KROMA_FILTER_BICUBIC)
  BenchConsume(Kroma::GetPixel(*work, 128, 128))
  Kroma::DestroyImage(*work)
Next
BenchStop("ScaleImage 1024->256 bicubic", 10)

BenchBegin()
For i = 0 To 19
  *work = Kroma::CloneImage(*base)
  Kroma::RotateImage90(*work, Bool(i & 1))
  BenchConsume(Kroma::GetImageWidth(*work))
  Kroma::DestroyImage(*work)
Next
BenchStop("RotateImage90 1024x1024", 20)

BenchBegin()
For i = 0 To 19
  *work = Kroma::CloneImage(*base)
  Kroma::FlipImageHorizontal(*work)
  BenchConsume(Kroma::GetPixel(*work, 4, 4))
  Kroma::DestroyImage(*work)
Next
BenchStop("FlipImageHorizontal", 20)

BenchBegin()
For i = 0 To 19
  *work = Kroma::CloneImage(*base)
  Kroma::CropImage(*work, 128, 128, 512, 512)
  BenchConsume(Kroma::GetImageWidth(*work))
  Kroma::DestroyImage(*work)
Next
BenchStop("CropImage 512x512", 20)

; ----------------------------------------------------------------------------
BenchStart("images / filters")

BenchBegin()
For i = 0 To 9
  *work = Kroma::CloneImage(*base)
  Kroma::AdjustBrightness(*work, 0.2)
  BenchConsume(Kroma::GetPixel(*work, 80, 80))
  Kroma::DestroyImage(*work)
Next
BenchStop("AdjustBrightness 0.2", 10)

BenchBegin()
For i = 0 To 9
  *work = Kroma::CloneImage(*base)
  Kroma::Grayscale(*work, 1.0)
  BenchConsume(Kroma::GetPixel(*work, 80, 80))
  Kroma::DestroyImage(*work)
Next
BenchStop("Grayscale", 10)

BenchBegin()
For i = 0 To 19
  *work = Kroma::CloneImage(*base)
  Kroma::AdjustContrast(*work, 1.15)
  BenchConsume(Kroma::GetPixel(*work, 80, 80))
  Kroma::DestroyImage(*work)
Next
BenchStop("AdjustContrast 1.15", 20)

BenchBegin()
For i = 0 To 19
  *work = Kroma::CloneImage(*base)
  Kroma::AdjustSaturation(*work, 1.2)
  BenchConsume(Kroma::GetPixel(*work, 80, 80))
  Kroma::DestroyImage(*work)
Next
BenchStop("AdjustSaturation 1.2", 20)

BenchBegin()
For i = 0 To 4
  *work = Kroma::CloneImage(*base)
  Kroma::Blur(*work, 6.0)
  BenchConsume(Kroma::GetPixel(*work, 300, 300))
  Kroma::DestroyImage(*work)
Next
BenchStop("Blur radius 6", 5)

BenchBegin()
For i = 0 To 4
  *work = Kroma::CloneImage(*base)
  Kroma::GaussianBlur(*work, 4.0)
  BenchConsume(Kroma::GetPixel(*work, 300, 300))
  Kroma::DestroyImage(*work)
Next
BenchStop("GaussianBlur sigma 4", 5)

BenchBegin()
For i = 0 To 19
  *work = Kroma::CloneImage(*base)
  Kroma::Invert(*work)
  BenchConsume(Kroma::GetPixel(*work, 80, 80))
  Kroma::DestroyImage(*work)
Next
BenchStop("Invert", 20)

; ----------------------------------------------------------------------------
BenchStart("images / encode")

Define *small = Kroma::CloneImage(*base)
Kroma::ScaleImage(*small, 512, 512, Kroma::#KROMA_FILTER_BILINEAR)
Define sizeRef.Kroma::KIntRef

BenchBegin()
For i = 0 To 4
  Define *mem = Kroma::EncodeImageToMemory(*small, Kroma::#KROMA_FORMAT_PNG, 7, @sizeRef)
  BenchConsume(sizeRef\value)
  If *mem : FreeMemory(*mem) : EndIf
Next
BenchStop("EncodeImageToMemory PNG 512x512", 5)

BenchBegin()
For i = 0 To 4
  Define *mem2 = Kroma::EncodeImageToMemory(*small, Kroma::#KROMA_FORMAT_JPEG, 85, @sizeRef)
  BenchConsume(sizeRef\value)
  If *mem2 : FreeMemory(*mem2) : EndIf
Next
BenchStop("EncodeImageToMemory JPEG 512x512", 5)

BenchBegin()
For i = 0 To 9
  Kroma::TrimImage(*small, 0)
  BenchConsume(Kroma::GetImageWidth(*small))
Next
BenchStop("TrimImage 512x512", 10)

Kroma::DestroyImage(*small)
Kroma::DestroyImage(*base)
BenchDone()
Kroma::Shutdown()
