; ============================================================================
;  Kroma example 08 - masks and clipping
;
;  Builds 8-bit masks from primitives, paths, gradients, images and alpha,
;  combines them with every mode, then uses clips to reveal parts of a photo.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1200
#H = 1080

Procedure MLabel(text.s, x.d, y.d, color.l = $FF96A4C6)
  Kroma::SetTextColor(color)
  Kroma::SetFillColor(color)
  Kroma::DrawString(text, x, y)
EndProcedure

Procedure MaskPreview(*mask.Kroma::KMask, x.d, y.d, w.d, h.d, caption.s, *font.Kroma::KFont, *ctx.Kroma::KContext)
  Define mw.i = Kroma::MaskWidth(*mask)
  Define mh.i = Kroma::MaskHeight(*mask)
  Define *preview = Kroma::NewImage(mw, mh, Kroma::#KROMA_BLACK)
  Define px.i, py.i, v.i
  For py = 0 To mh - 1
    For px = 0 To mw - 1
      v = Kroma::MaskGet(*mask, px, py)
      If v < 0 : v = 0 : EndIf
      If v > 255 : v = 255 : EndIf
      Kroma::SetPixel(*preview, px, py, Kroma::Color(v, v, v))
    Next
  Next
  Kroma::SetFillColor(Kroma::Color(255, 255, 255, 12), *ctx)
  Kroma::FillRect(x - 6, y - 6, w + 12, h + 12, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::BlitImage(*preview, x, y, w, h, 1.0, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 34), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRect(x, y, w, h, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::DestroyImage(*preview)
  Kroma::SetFont(*font, *ctx)
  Kroma::SetTextColor(Kroma::Color(150, 164, 198), *ctx)
  Kroma::DrawString(caption, x, y + h + 18, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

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
MLabel("Masks and clipping", 46, 46, Kroma::#KROMA_WHITE)
Kroma::SetFont(*labelFont, *ctx)
MLabel("8-bit coverage masks from shapes, paths, gradients and images - plus true vector clipping.", 48, 96)

; ============================================================================
;  Mask preview grid
; ============================================================================
Define cellW.d = 264
Define cellH.d = 190
Define ox.d = 52
Define oy.d = 134
Define imgW.d = 232
Define imgH.d = 126

; 1 - base mask from primitives.
Define *m1 = Kroma::NewMask(imgW, imgH, 0)
Kroma::MaskFillRect(*m1, 0, 0, imgW, imgH, 40)
Kroma::MaskFillRect(*m1, 18, 18, 92, 90, 255)
Kroma::MaskFillEllipse(*m1, 156, 52, 58, 42, 255)
Kroma::MaskSet(*m1, 225, 12, 255)
MaskPreview(*m1, ox, oy, imgW, imgH, "MaskFillRect / FillEllipse / Set", *smallFont, *ctx)

; 2 - invert and clone.
Define *m2 = Kroma::CloneMask(*m1)
Kroma::MaskInvert(*m2)
MaskPreview(*m2, ox + cellW, oy, imgW, imgH, "CloneMask / MaskInvert", *smallFont, *ctx)

; 3 - blur.
Kroma::MaskBlur(*m2, 12.0)
MaskPreview(*m2, ox + cellW * 2, oy, imgW, imgH, "MaskBlur 12 px (soft edges)", *smallFont, *ctx)

; 4 - gradient.
Define *grad = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*grad, 0.0, Kroma::Color(0, 0, 0, 0))
Kroma::GradientAddStop(*grad, 1.0, Kroma::Color(255, 255, 255, 255))
Kroma::GradientSetLinear(*grad, 0, 0, imgW, 0)
Define *m4 = Kroma::NewMask(imgW, imgH, 0)
Kroma::MaskGradient(*m4, *grad)
MaskPreview(*m4, ox + cellW * 3, oy, imgW, imgH, "MaskGradient (linear)", *smallFont, *ctx)

; 5 - from alpha.
Define *logo = KromaLoadAsset("logo.png")
Define *m5 = 0
If *logo
  *m5 = Kroma::MaskFromAlpha(*logo)
  MaskPreview(*m5, ox, oy + cellH, imgW, imgH, "MaskFromAlpha(logo.png)", *smallFont, *ctx)
EndIf

; 6 - from image luminance.
Define *m6 = 0
If *logo
  *m6 = Kroma::MaskFromImage(*logo)
  MaskPreview(*m6, ox + cellW, oy + cellH, imgW, imgH, "MaskFromImage (luminance)", *smallFont, *ctx)
EndIf

; 7 - path.
Define *star = Kroma::NewPath()
Kroma::PathAddCircle(*star, 116, 63, 58)
Kroma::PathAddArc(*star, 116, 63, 20, 20, 0.0, -Kroma::#KROMA_TAU)
Define *m7 = Kroma::NewMask(imgW, imgH, 0)
Kroma::MaskFillPath(*m7, *star, 255)
MaskPreview(*m7, ox + cellW * 2, oy + cellH, imgW, imgH, "MaskFillPath (nonzero ring)", *smallFont, *ctx)

; 8 - replace combine.
Define *left = Kroma::NewMask(imgW, imgH, 0)
Kroma::MaskFillRect(*left, 0, 0, imgW / 2, imgH, 255)
Define *circle = Kroma::NewMask(imgW, imgH, 0)
Kroma::MaskFillEllipse(*circle, 150, 63, 62, 50, 255)

Define *m8 = Kroma::CloneMask(*left)
Kroma::MaskCombine(*m8, *circle, Kroma::#KROMA_MASK_REPLACE, 0.9)
MaskPreview(*m8, ox + cellW * 3, oy + cellH, imgW, imgH, "MaskCombine REPLACE", *smallFont, *ctx)

; 9-12 - the remaining combine modes.
Define *m9 = Kroma::CloneMask(*left)
Kroma::MaskCombine(*m9, *circle, Kroma::#KROMA_MASK_ADD, 1.0)
MaskPreview(*m9, ox, oy + cellH * 2, imgW, imgH, "MaskCombine ADD", *smallFont, *ctx)

Define *m10 = Kroma::CloneMask(*left)
Kroma::MaskCombine(*m10, *circle, Kroma::#KROMA_MASK_SUBTRACT, 1.0)
MaskPreview(*m10, ox + cellW, oy + cellH * 2, imgW, imgH, "MaskCombine SUBTRACT", *smallFont, *ctx)

Define *m11 = Kroma::CloneMask(*left)
Kroma::MaskCombine(*m11, *circle, Kroma::#KROMA_MASK_MULTIPLY, 1.0)
MaskPreview(*m11, ox + cellW * 2, oy + cellH * 2, imgW, imgH, "MaskCombine MULTIPLY", *smallFont, *ctx)

Define *m12 = Kroma::CloneMask(*left)
Kroma::MaskCombine(*m12, *circle, Kroma::#KROMA_MASK_SCREEN, 1.0)
MaskPreview(*m12, ox + cellW * 3, oy + cellH * 2, imgW, imgH, "MaskCombine SCREEN", *smallFont, *ctx)

; ============================================================================
;  Mask -> effect pipeline
; ============================================================================
Define py.d = 752
Kroma::SetFillColor(Kroma::Color(18, 23, 40), *ctx)
Kroma::FillRoundRect(46, py, 1108, 284, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
Kroma::StrokeRoundRect(46, py, 1108, 284, 18, 18, Kroma::#KROMA_CURRENT, *ctx)

Define *photo = KromaLoadAsset("photo.png")
If *photo
  ; Masked saturation and blur using the mask as an effect selector.
  Define *pimg = Kroma::CloneImage(*photo)
  Kroma::ScaleImageCover(*pimg, 470, 210, Kroma::#KROMA_FILTER_BILINEAR)
  Define *pmask = Kroma::NewMask(470, 210, 0)
  Kroma::MaskFillEllipse(*pmask, 170, 105, 130, 82, 255)
  Kroma::MaskBlur(*pmask, 16.0)
  Kroma::ApplyEffect(*pimg, Kroma::#KROMA_EFFECT_GRAYSCALE, 1.0, 0.0, 0, *pmask, 0)
  Kroma::BlitImage(*pimg, 68, py + 34, 470, 210, 1.0, *ctx)
  Kroma::DestroyImage(*pimg)
  Kroma::FreeMask(*pmask)

  ; Path clip reveal.
  Define *clipImg = Kroma::CloneImage(*photo)
  Kroma::ScaleImageCover(*clipImg, 470, 210, Kroma::#KROMA_FILTER_BICUBIC)
  Define *clipPath = Kroma::NewPath()
  Kroma::PathAddRoundRect(*clipPath, 600, py + 34, 470, 210, 26, 26)
  Kroma::PathAddArc(*clipPath, 780, py + 139, 48, 48, 0.0, -Kroma::#KROMA_TAU)
  Kroma::SetClipPath(*clipPath, *ctx)
  Kroma::BlitImage(*clipImg, 600, py + 34, 470, 210, 1.0, *ctx)
  Kroma::ClearClip(*ctx)
  Kroma::SetStrokeColor(Kroma::Color(94, 242, 214), *ctx)
  Kroma::SetStrokeWidth(2.0, *ctx)
  Kroma::StrokeShape(*clipPath, Kroma::#KROMA_CURRENT, 2.0, *ctx)
  Kroma::FreePath(*clipPath)
  Kroma::DestroyImage(*clipImg)
EndIf

Kroma::SetFont(*labelFont, *ctx)
Kroma::SetTextColor(Kroma::Color(196, 208, 236), *ctx)
Kroma::DrawString("Masked grayscale: only the ellipse is desaturated (ApplyEffect + mask).", 68, py + 254, Kroma::#KROMA_CURRENT, *ctx)
Kroma::DrawString("SetClipPath: a rounded rectangle plus a circular hole reveals the photo.", 600, py + 254, Kroma::#KROMA_CURRENT, *ctx)

Kroma::FreeMask(*m12)
Kroma::FreeMask(*m11)
Kroma::FreeMask(*m10)
Kroma::FreeMask(*m9)
Kroma::FreeMask(*m8)
Kroma::FreeMask(*circle)
Kroma::FreeMask(*left)
Kroma::FreeMask(*m7)
Kroma::FreePath(*star)
If *m6 : Kroma::FreeMask(*m6) : EndIf
If *m5 : Kroma::FreeMask(*m5) : EndIf
If *logo : Kroma::DestroyImage(*logo) : EndIf
Kroma::FreeMask(*m4)
Kroma::FreeGradient(*grad)
Kroma::FreeMask(*m2)
Kroma::FreeMask(*m1)
If *photo : Kroma::DestroyImage(*photo) : EndIf
Kroma::FreeGradient(*bg)
Kroma::DestroyFont(*smallFont)
Kroma::DestroyFont(*labelFont)
Kroma::DestroyFont(*titleFont)
Kroma::Finish(*ctx)
KromaSave(*img, "08_masks.png")
Kroma::Shutdown()
