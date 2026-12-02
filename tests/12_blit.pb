; ============================================================================
;  Kroma tests - image blitting, tiling, transformed blits and shutdown
; ============================================================================

#TESTING_ASCII = 1

XIncludeFile "../Libs/Testing.pb-main/Testing.pbi"
XIncludeFile "../Kroma.pbi"
XIncludeFile "test_helpers.pbi"

Suite("Kroma / blit")

Test(BlitImageBasic)
  Define *dst = Kroma::NewImage(32, 32, Kroma::#KROMA_BLACK)
  Define *src = Kroma::NewImage(8, 8, Kroma::#KROMA_BLUE)
  Define *ctx = Kroma::Begin(*dst)

  Assert(Kroma::BlitImage(*src, 4, 4, 16, 16, 1.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 12, 12), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 2, 2), Kroma::#KROMA_BLACK))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 30, 30), Kroma::#KROMA_BLACK))

  ; Default width/height use the source size.
  Assert(Kroma::BlitImage(*src, 20, 20, 0, 0, 1.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 24, 24), Kroma::#KROMA_BLUE))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 29, 29), Kroma::#KROMA_BLACK))

  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*src)
  Kroma::DestroyImage(*dst)
EndTest(BlitImageBasic)

Test(BlitImageOpacityAndCurrentContext)
  Define *dst = Kroma::NewImage(16, 16, Kroma::#KROMA_BLACK)
  Define *src = Kroma::NewImage(16, 16, Kroma::#KROMA_WHITE)
  Define *ctx = Kroma::Begin(*dst)

  ; No explicit context: BlitImage uses the current one.
  Assert(Kroma::BlitImage(*src, 0, 0, 16, 16, 0.5))
  Define px.l = Kroma::GetPixel(*dst, 8, 8)
  Assert(Red(px) > 100 And Red(px) < 160)
  AssertEqual(Alpha(px), 255)

  Assert(Kroma::BlitImage(*src, 0, 0, 16, 16, 0.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 8, 8), px))

  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*src)
  Kroma::DestroyImage(*dst)
EndTest(BlitImageOpacityAndCurrentContext)

Test(BlitImageRect)
  Define *dst = Kroma::NewImage(16, 16, Kroma::#KROMA_BLACK)
  Define *src = Kroma::NewImage(8, 8, Kroma::#KROMA_BLACK)
  Define x.i, y.i
  For y = 0 To 7
    For x = 0 To 7
      If x < 4 And y < 4
        Kroma::SetPixel(*src, x, y, Kroma::#KROMA_RED)
      ElseIf x >= 4 And y < 4
        Kroma::SetPixel(*src, x, y, Kroma::#KROMA_BLUE)
      ElseIf x < 4
        Kroma::SetPixel(*src, x, y, Kroma::#KROMA_GREEN)
      Else
        Kroma::SetPixel(*src, x, y, Kroma::#KROMA_WHITE)
      EndIf
    Next
  Next

  Define srcRect.Kroma::KRect
  Define dstRect.Kroma::KRect
  Kroma::MakeRect(0, 0, 4, 4, @srcRect)
  Kroma::MakeRect(0, 0, 8, 8, @dstRect)

  Define *ctx = Kroma::Begin(*dst)
  Assert(Kroma::BlitImageRect(*src, @srcRect, @dstRect, 1.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 4, 4), Kroma::#KROMA_RED))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 12, 12), Kroma::#KROMA_BLACK))

  ; Copy the blue quadrant into the right half.
  Kroma::MakeRect(4, 0, 4, 4, @srcRect)
  Kroma::MakeRect(8, 8, 8, 8, @dstRect)
  Assert(Kroma::BlitImageRect(*src, @srcRect, @dstRect, 1.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 12, 12), Kroma::#KROMA_BLUE))

  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*src)
  Kroma::DestroyImage(*dst)
EndTest(BlitImageRect)

Test(BlitImageTransformed)
  Define *dst = Kroma::NewImage(32, 32, Kroma::#KROMA_BLACK)
  Define *src = Kroma::NewImage(8, 8, Kroma::#KROMA_GREEN)
  Define *ctx = Kroma::Begin(*dst)
  Define m.Kroma::KMatrix

  Kroma::MatrixIdentity(@m)
  Assert(Kroma::BlitImageTransformed(*src, @m, 1.0, Kroma::#KROMA_FILTER_NEAREST, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 4, 4), Kroma::#KROMA_GREEN))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 12, 12), Kroma::#KROMA_BLACK))

  Kroma::MatrixIdentity(@m)
  Kroma::MatrixTranslate(@m, 16, 16)
  Assert(Kroma::BlitImageTransformed(*src, @m, 1.0, Kroma::#KROMA_FILTER_BILINEAR, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 20, 20), Kroma::#KROMA_GREEN))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 4, 4), Kroma::#KROMA_GREEN))

  ; Context transform must affect a normal blit as well.
  Kroma::MatrixIdentity(@m)
  Kroma::MatrixTranslate(@m, 8, 0)
  Assert(Kroma::SetTransform(@m, *ctx))
  Assert(Kroma::BlitImage(*src, 0, 0, 0, 0, 1.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 10, 2), Kroma::#KROMA_GREEN))
  Assert(Kroma::ResetTransform(*ctx))

  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*src)
  Kroma::DestroyImage(*dst)
EndTest(BlitImageTransformed)

Test(BlitImageTiled)
  Define *dst = Kroma::NewImage(16, 16, Kroma::#KROMA_BLACK)
  Define *tile = Kroma::NewImage(2, 2, Kroma::#KROMA_YELLOW)
  Define *ctx = Kroma::Begin(*dst)

  Assert(Kroma::BlitImageTiled(*tile, 0, 0, 8, 8, 1.0, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 0, 0), Kroma::#KROMA_YELLOW))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 4, 4), Kroma::#KROMA_YELLOW))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 7, 7), Kroma::#KROMA_YELLOW))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*dst, 10, 10), Kroma::#KROMA_BLACK))

  ; Offset region and opacity.
  Assert(Kroma::BlitImageTiled(*tile, 8, 8, 4, 4, 0.5, *ctx))
  Define px.l = Kroma::GetPixel(*dst, 9, 9)
  Assert(Red(px) > 100 And Red(px) < 160)
  Assert(Green(px) > 100 And Green(px) < 160)

  Assert(Kroma::BlitImageTiled(*tile, 0, 0, 0, 4, 1.0, *ctx))
  Assert(Kroma::BlitImageTiled(*tile, 0, 0, 4, -1, 1.0, *ctx))

  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*tile)
  Kroma::DestroyImage(*dst)
EndTest(BlitImageTiled)

Test(BlitErrors)
  Define *img = Kroma::NewImage(8, 8, Kroma::#KROMA_WHITE)
  Define m.Kroma::KMatrix
  Kroma::MatrixIdentity(@m)

  ; No active context and no explicit context.
  AssertEqual(Kroma::BlitImage(*img, 0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::BlitImageRect(*img, 0, 0), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::BlitImageTransformed(*img, @m), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)
  AssertEqual(Kroma::BlitImageTiled(*img, 0, 0, 4, 4), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_STATE)

  Define *dst = Kroma::NewImage(8, 8, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*dst)
  Assert(Kroma::BlitImage(0, 0, 0, 0, 0, 1.0, *ctx) = 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  AssertEqual(Kroma::BlitImageRect(0, 0, 0, 1.0, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  AssertEqual(Kroma::BlitImageTransformed(0, @m, 1.0, Kroma::#KROMA_FILTER_NEAREST, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  AssertEqual(Kroma::BlitImageTransformed(*img, 0, 1.0, Kroma::#KROMA_FILTER_NEAREST, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  AssertEqual(Kroma::BlitImageTiled(0, 0, 0, 4, 4, 1.0, *ctx), 0)
  AssertEqual(Kroma::LastError(), Kroma::#KROMA_ERROR_INVALID_HANDLE)
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*dst)
  Kroma::DestroyImage(*img)
EndTest(BlitErrors)

Test(ShutdownAndReinit)
  Kroma::Shutdown()
  Kroma::Init()
  Define *img = Kroma::NewImage(8, 8, Kroma::#KROMA_BLACK)
  Define *ctx = Kroma::Begin(*img)
  Assert(Kroma::FillRect(0, 0, 8, 8, Kroma::#KROMA_RED, *ctx))
  Assert(Kroma::ColorEqual(Kroma::GetPixel(*img, 4, 4), Kroma::#KROMA_RED))
  Assert(Kroma::Finish(*ctx))
  Kroma::DestroyImage(*img)
EndTest(ShutdownAndReinit)

RunAll()
