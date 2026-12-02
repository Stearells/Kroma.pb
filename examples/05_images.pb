; ============================================================================
;  Kroma example 05 - image processing
;
;  Loads a photo and walks through the image toolbox: cloning, scaling,
;  cropping, rotating, flipping, canvas resizing, tiling, trimming, pixel
;  access, statistics, diffs, memory encoding and PureBasic interop.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1240
#H = 1020

Procedure ILabel(text.s, x.d, y.d, color.l = $FF96A4C6)
  Kroma::SetTextColor(color)
  Kroma::SetFillColor(color)
  Kroma::DrawString(text, x, y)
EndProcedure

; Draws an image into a framed cell, preserving aspect ratio.
Procedure Cell(*img.Kroma::KImage, x.d, y.d, w.d, h.d, caption.s, *ctx.Kroma::KContext)
  Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
  Kroma::FillRoundRect(x, y, w, h, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 26), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRoundRect(x, y, w, h, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
  If *img
    Define iw.d = Kroma::GetImageWidth(*img)
    Define ih.d = Kroma::GetImageHeight(*img)
    Define scale.d = 1.0
    If iw > 0 And ih > 0
      scale = (w - 24) / iw
      If (h - 48) / ih < scale
        scale = (h - 48) / ih
      EndIf
    EndIf
    Define dw.d = iw * scale
    Define dh.d = ih * scale
    Kroma::BlitImage(*img, x + (w - dw) * 0.5, y + (h - 30 - dh) * 0.5, dw, dh, 1.0, *ctx)
  EndIf
  Kroma::SetTextColor(Kroma::Color(150, 164, 198), *ctx)
  Kroma::DrawString(caption, x + 12, y + h - 22, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

Define *photo = KromaLoadAsset("photo.png")
If *photo = 0
  PrintN("assets/content/photo.png is missing: " + Kroma::LastErrorText())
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
Define *labelFont = Kroma::NewFont("Segoe UI", 13, Kroma::#KROMA_TEXT_NONE)
Kroma::SetFont(*titleFont, *ctx)
ILabel("Image processing", 48, 52, Kroma::#KROMA_WHITE)
Kroma::SetFont(*labelFont, *ctx)
ILabel("Every transform returns a real pixel buffer, ready to blit, encode or hand back to PureBasic.", 50, 106)

; ============================================================================
;  Grid of operations
; ============================================================================
Define cw.d = 260
Define ch.d = 190
Define gapX.d = 22
Define gapY.d = 22
Define gx.d = 48
Define gy.d = 140

; Row 1: original, nearest scale, fit, cover, rotate 90.
Define *v = Kroma::CloneImage(*photo)
Kroma::ScaleImage(*v, 230, 145, Kroma::#KROMA_FILTER_NEAREST)
Cell(*v, gx, gy, cw, ch, "ScaleImage nearest", *ctx)
Kroma::DestroyImage(*v)

*v = Kroma::CloneImage(*photo)
Kroma::ScaleImageFit(*v, 230, 145, Kroma::#KROMA_FILTER_LANCZOS)
Cell(*v, gx + (cw + gapX), gy, cw, ch, "ScaleImageFit lanczos", *ctx)
Kroma::DestroyImage(*v)

*v = Kroma::CloneImage(*photo)
Kroma::ScaleImageCover(*v, 230, 145, Kroma::#KROMA_FILTER_BICUBIC)
Cell(*v, gx + (cw + gapX) * 2, gy, cw, ch, "ScaleImageCover bicubic", *ctx)
Kroma::DestroyImage(*v)

*v = Kroma::CloneImage(*photo)
Kroma::RotateImage90(*v, #True)
Kroma::ScaleImageFit(*v, 230, 145, Kroma::#KROMA_FILTER_BILINEAR)
Cell(*v, gx + (cw + gapX) * 3, gy, cw, ch, "RotateImage90 clockwise", *ctx)
Kroma::DestroyImage(*v)
; Row 2: rotate arbitrary, flip H/V, crop.
*v = Kroma::CloneImage(*photo)
Kroma::RotateImage(*v, 24.0, Kroma::Color(18, 23, 40), Kroma::#KROMA_FILTER_BICUBIC)
Cell(*v, gx, gy + ch + gapY, cw, ch, "RotateImage 24 degrees", *ctx)
Kroma::DestroyImage(*v)

*v = Kroma::CloneImage(*photo)
Kroma::FlipImageHorizontal(*v)
Cell(*v, gx + (cw + gapX), gy + ch + gapY, cw, ch, "FlipImageHorizontal", *ctx)
Kroma::DestroyImage(*v)

*v = Kroma::CloneImage(*photo)
Kroma::FlipImageVertical(*v)
Cell(*v, gx + (cw + gapX) * 2, gy + ch + gapY, cw, ch, "FlipImageVertical", *ctx)
Kroma::DestroyImage(*v)

*v = Kroma::CloneImage(*photo)
Kroma::CropImage(*v, 60, 18, 220, 140)
Cell(*v, gx + (cw + gapX) * 3, gy + ch + gapY, cw, ch, "CropImage 60,18 220x140", *ctx)
Kroma::DestroyImage(*v)
; Row 3: canvas, tile, trim, grab.
*v = Kroma::CloneImage(*photo)
Kroma::ScaleImage(*v, 120, 80)
Kroma::ResizeCanvas(*v, 230, 145, 60, 34, Kroma::Color(255, 179, 92))
Cell(*v, gx, gy + (ch + gapY) * 2, cw, ch, "ResizeCanvas (amber border)", *ctx)
Kroma::DestroyImage(*v)

*v = Kroma::NewImage(230, 145, Kroma::Color(0, 0, 0, 0))
Kroma::CopyImageRect(*v, *photo, 0, 0, 90, 90, 0, 0)
Kroma::TileImage(*v, 0, 0, 230, 145)
Cell(*v, gx + (cw + gapX), gy + (ch + gapY) * 2, cw, ch, "TileImage 90x90 source", *ctx)
Kroma::DestroyImage(*v)

; Trim removes transparent edges from a composed sprite.
*v = Kroma::NewImage(200, 140, Kroma::Color(0, 0, 0, 0))
Kroma::CopyImageRect(*v, *photo, 120, 30, 150, 100, 25, 20)
Define boundsBefore.Kroma::KRect
Kroma::ImageBounds(*v, @boundsBefore)
Kroma::TrimImage(*v, 0)
Define trimW.i = Kroma::GetImageWidth(*v)
Define trimH.i = Kroma::GetImageHeight(*v)
Kroma::ScaleImageFit(*v, 230, 145, Kroma::#KROMA_FILTER_NEAREST)
Cell(*v, gx + (cw + gapX) * 2, gy + (ch + gapY) * 2, cw, ch, "TrimImage " + Str(trimW) + "x" + Str(trimH), *ctx)
Kroma::DestroyImage(*v)

; GrabImageRect returns a new image.
*v = Kroma::GrabImageRect(*photo, 180, 40, 180, 110)
Cell(*v, gx + (cw + gapX) * 3, gy + (ch + gapY) * 2, cw, ch, "GrabImageRect (new image)", *ctx)
Kroma::DestroyImage(*v)

; ============================================================================
;  Pixel-level panel
; ============================================================================
Define py.d = gy + (ch + gapY) * 3 + 12
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(48, py, 1144, 196, 16, 16, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(48, py, 1144, 196, 16, 16, Kroma::#KROMA_CURRENT, *ctx)

Define *pix = Kroma::NewImage(180, 120, Kroma::Color(0, 0, 0, 0))
Define px.i, py2.i
For py2 = 0 To 119
  For px = 0 To 179
    Kroma::SetPixel(*pix, px, py2, Kroma::Color(px * 255 / 179, py2 * 255 / 119, 180, 70 + (px + py2) % 180))
  Next
Next
For px = 0 To 40
  Kroma::BlendPixelAt(*pix, 90 + px / 3, 60, Kroma::Color(255, 236, 180), 140, Kroma::#KROMA_BLEND_ADD)
Next
Kroma::SetFillColor(Kroma::Color(255, 255, 255), *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 92, 138), *ctx)
Kroma::StrokeCircle(118, 74, 20, Kroma::#KROMA_CURRENT, *ctx)
Kroma::BlitImage(*pix, 68, py + 38, 180, 120, 1.0, *ctx)

Define info.Kroma::KImageInfo
Kroma::ImageInfo(*photo, @info)
Define avg.l = Kroma::ImageAverageColor(*photo)
Define countRef.Kroma::KIntRef
Define dom.l = Kroma::ImageDominantColor(*photo, @countRef)
Define *diffImg = Kroma::CloneImage(*photo)
Kroma::SetPixel(*diffImg, 10, 10, Kroma::#KROMA_RED)
Kroma::SetPixel(*diffImg, 11, 10, Kroma::#KROMA_RED)
Define diffCount.i = Kroma::ImageDiff(*photo, *diffImg)
Define diffRect.Kroma::KRect
diffRect\width = Kroma::GetImageWidth(*photo)
diffRect\height = Kroma::GetImageHeight(*photo)
Define diffRectCount.i = Kroma::ImageDiffRect(*photo, *diffImg, @diffRect)
Kroma::DestroyImage(*diffImg)

Define encRef.Kroma::KIntRef
Define *encoded = Kroma::EncodeImageToMemory(*photo, Kroma::#KROMA_FORMAT_PNG, 7, @encRef)
Define *decoded = 0
If *encoded
  *decoded = Kroma::LoadImageMemory(*encoded, encRef\value)
EndIf

Define tx.d = 268
Kroma::SetFont(*labelFont, *ctx)
Kroma::SetTextColor(Kroma::Color(196, 208, 236), *ctx)
Kroma::DrawString("ImageInfo: " + Str(info\width) + "x" + Str(info\height) + ", depth " + Str(info\depth) + ", " + Str(info\frames) + " frame(s)", tx, py + 20, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawString("ImagePixels " + Str(Kroma::ImagePixels(*photo)) + "   stride " + Str(Kroma::ImageStride(*photo)) + " bytes", tx, py + 44, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawString("Average #" + RSet(Hex(avg & $FFFFFF), 6, "0") + "   Dominant #" + RSet(Hex(dom & $FFFFFF), 6, "0") + " (" + Str(countRef\value) + " px)", tx, py + 68, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawString("ImageDiff " + Str(diffCount) + " px   ImageDiffRect in full frame " + Str(diffRectCount) + " px", tx, py + 92, Kroma::#KROMA_CURRENT, *ctx)
If *decoded
  Kroma::DrawString("PNG memory round-trip: " + Str(encRef\value) + " bytes -> " + Str(Kroma::GetImageWidth(*decoded)) + "x" + Str(Kroma::GetImageHeight(*decoded)), tx, py + 116, Kroma::#KROMA_CURRENT, *ctx)
Else
  Kroma::DrawString("PNG memory round-trip failed: " + Kroma::LastErrorText(), tx, py + 116, Kroma::#KROMA_CURRENT, *ctx)
EndIf
Kroma::DrawString("Opaque " + Str(Kroma::ImageCountOpaque(*pix)) + " px   transparency " + Str(Kroma::ImageHasTransparency(*pix)) + "   alpha " + Str(Kroma::ImageHasAlpha(*pix)) + "   trim " + StrD(boundsBefore\width, 0) + "x" + StrD(boundsBefore\height, 0), tx, py + 140, Kroma::#KROMA_CURRENT, *ctx)


; ============================================================================
;  PureBasic interop
; ============================================================================
Define pbi.i = CreateImage(#PB_Any, 148, 96, 32)
If pbi
  If StartDrawing(ImageOutput(pbi))
    Box(0, 0, 148, 96, RGB(24, 32, 56))
    Circle(44, 48, 28, RGB(94, 242, 214))
    Box(82, 22, 40, 52, RGB(255, 92, 138))
    StopDrawing()
  EndIf
  Define *fromPB = Kroma::NewImageFromPB(pbi)
  If *fromPB
    Kroma::ApplyEffect(*fromPB, Kroma::#KROMA_EFFECT_SEPIA, 0.7)
    Kroma::BlitImage(*fromPB, 1010, py + 36, 148, 96, 1.0, *ctx)
    Define pbOut.i = CreateImage(#PB_Any, Kroma::GetImageWidth(*fromPB), Kroma::GetImageHeight(*fromPB), 32)
    If pbOut
      Kroma::CopyToPBImage(*fromPB, pbOut)
      Define *roundTrip = Kroma::CopyFromPBImage(pbOut)
      If *roundTrip : Kroma::DestroyImage(*roundTrip) : EndIf
      FreeImage(pbOut)
    EndIf
    Kroma::DestroyImage(*fromPB)
  EndIf
  FreeImage(pbi)
EndIf

Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::StrokeRoundRect(1010, py + 36, 148, 96, 6, 6, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetTextColor(Kroma::Color(150, 164, 198), *ctx)
Kroma::DrawString("PB image in / out", 1010, py + 152, Kroma::#KROMA_CURRENT, *ctx)
ILabel("Pixel / PB interop", 68, py + 168)

; ============================================================================
;  Finish
; ============================================================================
If *decoded : Kroma::DestroyImage(*decoded) : EndIf
If *encoded : Kroma::FreeEncodedMemory(*encoded) : EndIf
Kroma::DestroyImage(*pix)
Kroma::DestroyImage(*photo)
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "05_images.png")
Kroma::Shutdown()
