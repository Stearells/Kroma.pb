; ============================================================================
;  Kroma example 99 - the API tour
;
;  A single surface that drives the parts of the public API the focused
;  examples do not need to show: context state and clip stacks, every matrix
;  helper, geometry predicates, low-level image filters, premultiplication,
;  retained images, off-screen outputs, masks and the output preparation
;  switches.  The composition is built while those calls run, so the saved
;  picture is also a smoke test for the whole call graph.
; ============================================================================

XIncludeFile "../Kroma.pbi"
XIncludeFile "example_common.pbi"

EnableExplicit
OpenConsole()

#W = 1200
#H = 920

; ----------------------------------------------------------------------------
;  Small drawing helpers
; ----------------------------------------------------------------------------
Procedure Tag(text.s, x.d, y.d, color.l, *font.Kroma::KFont, *ctx.Kroma::KContext)
  Kroma::SetFont(*font, *ctx)
  Kroma::SetTextColor(color, *ctx)
  Kroma::DrawString(text, x, y, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

Procedure Card(x.d, y.d, w.d, h.d, *ctx.Kroma::KContext)
  Kroma::SetFillColor(Kroma::Color(3, 5, 12, 120), *ctx)
  Kroma::FillRoundRect(x + 2, y + 4, w, h, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFillColor(Kroma::Color(19, 24, 41), *ctx)
  Kroma::FillRoundRect(x, y, w, h, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 24), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRoundRect(x, y, w, h, 18, 18, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

Procedure Chip(text.s, x.d, y.d, w.d, color.l, *font.Kroma::KFont, *ctx.Kroma::KContext)
  Kroma::SetFillColor(Kroma::ColorWithAlpha(color, 32), *ctx)
  Kroma::FillRoundRect(x, y, w, 22, 11, 11, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::ColorWithAlpha(color, 110), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRoundRect(x, y, w, 22, 11, 11, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetFont(*font, *ctx)
  Kroma::SetTextColor(color, *ctx)
  Kroma::DrawString(text, x + 9, y + 3, Kroma::#KROMA_CURRENT, *ctx)
EndProcedure

; ----------------------------------------------------------------------------
;  Error channel and timing
; ----------------------------------------------------------------------------
Kroma::Init()
Define started.q = Kroma::NowMicroseconds()

; A deliberate failure proves the error channel round-trips.
Define *badLoad = Kroma::LoadImageFile("")
Define lastErr.i = Kroma::LastError()
Define errText.s = Kroma::LastErrorText()
Kroma::ClearError()

; ----------------------------------------------------------------------------
;  Geometry and matrix suite
; ----------------------------------------------------------------------------
Define pA.Kroma::KPoint
Define pB.Kroma::KPoint
Define pC.Kroma::KPoint
Kroma::MakePoint(12.5, 8.25, @pA)
Kroma::MakePoint(74.0, 96.0, @pB)
Kroma::MakePoint(40.0, 30.0, @pC)
Define sizeA.Kroma::KSize
Kroma::MakeSize(320.0, 180.0, @sizeA)

Define rectA.Kroma::KRect
Define rectB.Kroma::KRect
Define rectC.Kroma::KRect
Define rectD.Kroma::KRect
Kroma::MakeRect(10.0, 12.0, 120.0, 80.0, @rectA)
Kroma::MakeRectFromPoints(150.0, 128.0, 40.0, 20.0, @rectB)
Kroma::RectNormalize(@rectB)
Kroma::RectOffset(@rectB, 6.0, -4.0)
Kroma::RectInflate(@rectB, 2.0, 2.0)
Define rectContains.i = Kroma::RectContains(@rectB, 80.0, 60.0)
Define rectEmpty.i = Kroma::RectIsEmpty(@rectA)
Kroma::RectIntersect(@rectA, @rectB, @rectC)
Kroma::RectUnion(@rectA, @rectB, @rectD)
Kroma::RectClamp(@rectB, @rectA, @rectC)
Define pointIn.i = Kroma::PointInRect(@pC, @rectA)
Define dist.d = Kroma::PointDistance(pA\x, pA\y, pB\x, pB\y)
Define distSq.d = Kroma::PointDistanceSquared(pA\x, pA\y, pB\x, pB\y)

Define mId.Kroma::KMatrix
Define mBase.Kroma::KMatrix
Define mRot.Kroma::KMatrix
Define mMul.Kroma::KMatrix
Define mInv.Kroma::KMatrix
Define mCopy.Kroma::KMatrix
Define mSet.Kroma::KMatrix
Define mOut.Kroma::KMatrix
Define tPoint.Kroma::KPoint
Define tScale.Kroma::KPoint
Define tAngle.Kroma::KDoubleRef
Define tRect.Kroma::KRect
Define tRect2.Kroma::KRect
Define isIdent.i

Kroma::MatrixIdentity(@mId)
Kroma::MatrixIdentity(@mBase)
Kroma::MatrixTranslate(@mBase, 40.0, 24.0)
Kroma::MatrixRotateDeg(@mBase, 12.0)
Kroma::MatrixScale(@mBase, 1.5, 1.5)
Kroma::MatrixSkew(@mBase, 0.1, 0.0)
Kroma::MatrixRotate(@mRot, 0.4)
Kroma::MatrixCopy(@mBase, @mCopy)
Define copyIsId.i = Kroma::MatrixIsIdentity(@mCopy)
isIdent = Kroma::MatrixIsIdentity(@mId)
Kroma::MatrixMultiply(@mBase, @mRot, @mMul)
Kroma::MatrixInvert(@mMul, @mInv)
Kroma::MatrixDecompose(@mBase, @tPoint, @tScale, @tAngle)
Kroma::MatrixTransformPoint(@mMul, 12.0, 8.0, @pC)
Kroma::MakeRect(0.0, 0.0, 64.0, 40.0, @tRect)
Kroma::MatrixTransformRect(@mMul, @tRect, @tRect2)
Kroma::MatrixIdentity(@mSet)
Kroma::MatrixIdentity(@mSet)

; ----------------------------------------------------------------------------
;  Image load, retained handles, copies and filter tiles
; ----------------------------------------------------------------------------
Define *photo = Kroma::LoadImageFile(KromaAsset("photo.png"))
Define *base = 0
If *photo
  *base = Kroma::CloneImage(*photo)
  Kroma::DestroyImage(*photo)
Else
  *base = Kroma::NewImage(480, 300, Kroma::Color(30, 70, 120))
  Define *fallbackCtx = Kroma::Begin(*base)
  Kroma::SetFillColor(Kroma::Color(90, 168, 255), *fallbackCtx)
  Kroma::FillCircle(240, 150, 110, Kroma::#KROMA_CURRENT, *fallbackCtx)
  Kroma::Finish(*fallbackCtx)
EndIf
Kroma::ScaleImage(*base, 480, 300, Kroma::#KROMA_FILTER_BILINEAR)

Define *retained = Kroma::RetainImage(*base)
Define imgDepth.i = Kroma::GetImageDepth(*base)
Define samplePixel.l = Kroma::GetPixel(*base, 240, 150)

Define *copyTile = Kroma::NewImage(112, 84, Kroma::#KROMA_BLACK)
Kroma::CopyImageTo(*copyTile, *base, 0, 0)

Define *scratch = Kroma::NewImage(64, 64, Kroma::Color(10, 14, 26))
Kroma::ClearImage(*scratch, Kroma::Color(40, 80, 140, 255))
Kroma::PremultiplyImage(*scratch)
Kroma::UnpremultiplyImage(*scratch)
Kroma::RotateImage180(*scratch)
Define scratchPixel.l = Kroma::GetPixel(*scratch, 32, 32)

Dim tiles.i(7)
Define ti.i
For ti = 0 To 7
  tiles(ti) = Kroma::CloneImage(*base)
  Kroma::ScaleImage(tiles(ti), 112, 84, Kroma::#KROMA_FILTER_BILINEAR)
Next
Kroma::AdjustBrightness(tiles(0), 0.14)
Kroma::AdjustContrast(tiles(1), 1.25)
Kroma::AdjustSaturation(tiles(2), 1.55)
Kroma::AdjustTemperature(tiles(3), 22.0)
Kroma::GammaCorrection(tiles(4), 1.9)
Kroma::Levels(tiles(5), 20.0, 235.0, 1.1, 0.0, 255.0)
Kroma::AddNoise(tiles(6), 0.07, 7)
Kroma::ChromaticAberration(tiles(7), 2)

; ----------------------------------------------------------------------------
;  Mask suite
; ----------------------------------------------------------------------------
Define *mask = Kroma::NewMask(192, 128, 0)
Kroma::MaskFill(*mask, 0)
Kroma::MaskFillRect(*mask, 10, 10, 80, 108, 180)
Kroma::MaskFillEllipse(*mask, 118, 64, 52, 52, 255)
Define *maskPath = Kroma::NewPath()
Kroma::PathAddRoundRect(*maskPath, 150, 20, 32, 88, 10, 10)
Kroma::MaskFillPath(*mask, *maskPath, 255)
Define maskBits.i = Kroma::MaskBits(*mask)
Define maskW.i = Kroma::MaskWidth(*mask)
Define maskH.i = Kroma::MaskHeight(*mask)

; ----------------------------------------------------------------------------
;  Off-screen output context
; ----------------------------------------------------------------------------
Define *outCtx = Kroma::BeginOutput(0, 320, 200, Kroma::#KROMA_OUTPUT_IMAGE)
Define *outTile = 0
If *outCtx
  Kroma::Clear(Kroma::Color(14, 20, 36), *outCtx)
  Kroma::SetOutputOffset(0.0, 0.0, *outCtx)
  Kroma::SetOutputAlpha(1, *outCtx)
  Kroma::SetOutputSmoothing(1, *outCtx)
  Kroma::SetFillColorAuto(Kroma::Color(94, 242, 214), *outCtx)
  Kroma::FillRect(0, 0, 320, 56, Kroma::#KROMA_CURRENT, *outCtx)
  Kroma::SetFillColor(Kroma::Color(9, 12, 23), *outCtx)
  Kroma::FillCircle(160, 118, 54, Kroma::#KROMA_CURRENT, *outCtx)
  Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *outCtx)
  Kroma::SetStrokeWidth(5.0, *outCtx)
  Kroma::SetLineCap(Kroma::#KROMA_CAP_ROUND, *outCtx)
  Kroma::DrawArc(160, 118, 78, 78, -2.6, 4.4, Kroma::#KROMA_CURRENT, 5.0, *outCtx)
  Kroma::SetLineCap(Kroma::#KROMA_CAP_BUTT, *outCtx)
  Define *outFont = Kroma::GetFont(*outCtx)
  Kroma::SetFont(*outFont, *outCtx)
  Kroma::SetTextColor(Kroma::Color(9, 12, 23), *outCtx)
  Kroma::DrawString("BeginOutput", 18, 17, Kroma::#KROMA_CURRENT, *outCtx)
  Kroma::Flush(*outCtx)
  *outTile = Kroma::CloneImage(Kroma::ContextImage(*outCtx))
  Kroma::Finish(*outCtx)
EndIf

; ----------------------------------------------------------------------------
;  Main surface
; ----------------------------------------------------------------------------
Define *img = Kroma::NewImage(#W, #H, Kroma::Color(8, 11, 22))
Define *ctx = Kroma::Begin(*img)

Define *title = Kroma::NewFont("Georgia", 31, Kroma::#KROMA_TEXT_BOLD)
Define *h1 = Kroma::NewFont("Segoe UI", 15, Kroma::#KROMA_TEXT_BOLD)
Define *body = Kroma::NewFont("Segoe UI", 10, Kroma::#KROMA_TEXT_NONE)
Define *small = Kroma::NewFont("Segoe UI", 9, Kroma::#KROMA_TEXT_NONE)
Define *mono = Kroma::NewFont("Consolas", 9, Kroma::#KROMA_TEXT_NONE)
Define *num = Kroma::NewFont("Segoe UI", 22, Kroma::#KROMA_TEXT_BOLD)

; Copy the current font and keep the clone as the working body font.
Define *bodyClone = Kroma::CloneFont(*body)
Define *currentFont = Kroma::GetFont(*ctx)
Define fontInfo.Kroma::KFontInfo
Kroma::FontInfo(*bodyClone, @fontInfo)
Define fontAscent.d = Kroma::TextAscent(*bodyClone)
Define fontDescent.d = Kroma::TextDescent(*bodyClone)

; Background.
Kroma::SetFillColor(Kroma::Color(8, 11, 22), *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)
Define *bg = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*bg, 0.0, Kroma::Color(14, 19, 36))
Kroma::GradientAddStop(*bg, 0.55, Kroma::Color(10, 13, 26))
Kroma::GradientAddStop(*bg, 1.0, Kroma::Color(15, 12, 31))
Kroma::GradientSetLinear(*bg, 0, 0, #W, #H)
Kroma::SetFillGradient(*bg, *ctx)
Kroma::FillRect(0, 0, #W, #H, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*bg)

; Header.
Tag("Kroma API Tour", 40, 28, Kroma::#KROMA_WHITE, *title, *ctx)
Tag("Every public subsystem on one surface, driven by a single 1200 x 920 image.", 42, 76, Kroma::Color(130, 146, 180), *body, *ctx)
Chip("v" + Kroma::Version(), 1004, 34, 72, Kroma::Color(94, 242, 214), *small, *ctx)
Chip("298 procedures", 1088, 34, 84, Kroma::Color(90, 168, 255), *small, *ctx)

; Dividers.
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 16), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::DrawLine(40, 104, #W - 40, 104, Kroma::#KROMA_CURRENT, 1.0, *ctx)

; ============================================================================
;  Card 1 - image filter lab
; ============================================================================
Define c1x.d = 40
Define c1y.d = 120
Define c1w.d = 560
Define c1h.d = 366
Card(c1x, c1y, c1w, c1h, *ctx)

Tag("Image filter lab", c1x + 22, c1y + 18, Kroma::#KROMA_WHITE, *h1, *ctx)
Tag("Load, copy, retain, filter, premultiply and inspect - " + Str(imgDepth) + " bpp", c1x + 22, c1y + 42, Kroma::Color(120, 136, 172), *small, *ctx)
Chip("GetPixel " + RSet(Hex(samplePixel & $FFFFFF), 6, "0"), c1x + c1w - 132, c1y + 19, 110, Kroma::Color(255, 179, 92), *mono, *ctx)

Dim tileNames.s(7)
tileNames(0) = "brightness"
tileNames(1) = "contrast"
tileNames(2) = "saturation"
tileNames(3) = "temperature"
tileNames(4) = "gamma"
tileNames(5) = "levels"
tileNames(6) = "noise"
tileNames(7) = "chromatic"

Define col.i, row.i
For ti = 0 To 7
  col = ti & 3
  row = ti / 4
  Define tx.d = c1x + 22 + col * 130
  Define ty.d = c1y + 70 + row * 116
  Kroma::BlitImage(tiles(ti), tx, ty, 112, 84, 1.0, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 26), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeRect(tx, ty, 112, 84, Kroma::#KROMA_CURRENT, *ctx)
  Tag(tileNames(ti), tx, ty + 91, Kroma::Color(140, 156, 190), *small, *ctx)
Next

; Retained and copied handles feed the three preview tiles at the bottom.
Kroma::BlitImage(*retained, c1x + 22, c1y + 292, 72, 44, 1.0, *ctx)
Tag("RetainImage", c1x + 22, c1y + 342, Kroma::Color(94, 242, 214), *small, *ctx)
Kroma::BlitImage(*copyTile, c1x + 112, c1y + 292, 72, 44, 1.0, *ctx)
Tag("CopyImageTo", c1x + 112, c1y + 342, Kroma::Color(94, 242, 214), *small, *ctx)
If *outTile
  Kroma::BlitImage(*outTile, c1x + 202, c1y + 292, 72, 44, 1.0, *ctx)
EndIf
Tag("BeginOutput", c1x + 202, c1y + 342, Kroma::Color(94, 242, 214), *small, *ctx)
Tag("premultiplied " + RSet(Hex(scratchPixel & $FFFFFF), 6, "0"), c1x + 292, c1y + 302, Kroma::Color(110, 126, 160), *small, *ctx)
Tag("32-bit RGBA surface", c1x + 292, c1y + 322, Kroma::Color(100, 116, 150), *small, *ctx)
Tag("tile filters feed the grid above", c1x + 292, c1y + 342, Kroma::Color(100, 116, 150), *small, *ctx)

; ============================================================================
;  Card 2 - shape, path and off-screen composition
; ============================================================================
Define c2x.d = 620
Define c2y.d = 120
Define c2w.d = 540
Define c2h.d = 336
Card(c2x, c2y, c2w, c2h, *ctx)
Tag("Paths, masks and composition", c2x + 22, c2y + 18, Kroma::#KROMA_WHITE, *h1, *ctx)
Tag("Mask " + Str(maskW) + " x " + Str(maskH) + " - bits " + Str(Bool(maskBits <> 0)), c2x + 22, c2y + 42, Kroma::Color(120, 136, 172), *small, *ctx)

Define *star = Kroma::NewPath()
Kroma::PathAddCircle(*star, c2x + 96, c2y + 148, 54)
Kroma::PathAddPolygon(*star, 0, 0, 0)
Kroma::FreePath(*star)

; A hand-built star path.
Define *shape = Kroma::NewPath()
Define ang.d
Define rad.d
Define cx.d = c2x + 98
Define cy.d = c2y + 152
For ti = 0 To 9
  ang = -Kroma::#KROMA_PI / 2.0 + ti * Kroma::#KROMA_PI / 5.0
  If ti & 1
    rad = 26
  Else
    rad = 56
  EndIf
  If ti = 0
    Kroma::PathMoveTo(*shape, cx + Cos(ang) * rad, cy + Sin(ang) * rad)
  Else
    Kroma::PathLineTo(*shape, cx + Cos(ang) * rad, cy + Sin(ang) * rad)
  EndIf
Next
Kroma::PathClose(*shape)
Kroma::SetFillColor(Kroma::Color(255, 179, 92, 70), *ctx)
Kroma::FillShape(*shape, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetMiterLimit(6.0, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 179, 92), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::StrokeShape(*shape, Kroma::#KROMA_CURRENT, 2.0, *ctx)
Tag("SetMiterLimit", c2x + 66, c2y + 220, Kroma::Color(150, 166, 198), *small, *ctx)

; Mask visual: checker card plus a masked tint of the photo.
Kroma::SetFillColor(Kroma::Color(255, 255, 255, 10), *ctx)
Kroma::FillRoundRect(c2x + 190, c2y + 76, 146, 110, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
Define *maskImg = Kroma::CloneImage(*base)
Kroma::ScaleImage(*maskImg, 192, 128, Kroma::#KROMA_FILTER_BILINEAR)
Kroma::Tint(*maskImg, Kroma::Color(94, 242, 214), 1.0, *mask, 0)
Kroma::BlitImage(*maskImg, c2x + 206, c2y + 88, 128, 86, 0.92, *ctx)
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214, 80), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::StrokeRoundRect(c2x + 190, c2y + 76, 146, 110, 12, 12, Kroma::#KROMA_CURRENT, *ctx)
Tag("MaskFillRect/Ellipse/Path", c2x + 206, c2y + 196, Kroma::Color(94, 242, 214), *small, *ctx)

; Off-screen output preview.
If *outTile
  Kroma::BlitImage(*outTile, c2x + 360, c2y + 76, 156, 98, 1.0, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 179, 92, 100), *ctx)
  Kroma::StrokeRect(c2x + 360, c2y + 76, 156, 98, Kroma::#KROMA_CURRENT, *ctx)
  Tag("BeginOutput + Flush", c2x + 360, c2y + 182, Kroma::Color(255, 179, 92), *small, *ctx)
EndIf

; Path facts.
Define bounds.Kroma::KRect
Kroma::PathBounds(*shape, @bounds)
Define contains.i = Kroma::PathContains(*shape, cx, cy)
Define pathLen.d = Kroma::PathTotalLength(*shape)
Tag("bounds " + StrD(bounds\width, 0) + " x " + StrD(bounds\height, 0), c2x + 22, c2y + 264, Kroma::Color(120, 136, 172), *mono, *ctx)
Tag("length " + StrD(pathLen, 1) + " px  contains=" + Str(contains), c2x + 22, c2y + 282, Kroma::Color(120, 136, 172), *mono, *ctx)
Tag("PathAddPolygon, PathAddCircle, PathBounds," , c2x + 22, c2y + 304, Kroma::Color(100, 116, 150), *small, *ctx)
Tag("PathContains, PathTotalLength", c2x + 22, c2y + 318, Kroma::Color(100, 116, 150), *small, *ctx)

; ============================================================================
;  Card 3 - state, transforms and clip stacks
; ============================================================================
Define c3x.d = 40
Define c3y.d = 502
Define c3w.d = 560
Define c3h.d = 336
Card(c3x, c3y, c3w, c3h, *ctx)
Tag("State, transforms and clip stacks", c3x + 22, c3y + 18, Kroma::#KROMA_WHITE, *h1, *ctx)
Tag("SaveState / RestoreState, four context transforms, PushClipRect and PushClipPath", c3x + 22, c3y + 42, Kroma::Color(120, 136, 172), *small, *ctx)
Define *clipPreview = Kroma::CloneImage(*base)
Kroma::ScaleImage(*clipPreview, 260, 150, Kroma::#KROMA_FILTER_BILINEAR)

Kroma::SaveState(*ctx)
Kroma::SetStrokeWidth(3.0, *ctx)
Define strokeNow.d = Kroma::GetStrokeWidth(*ctx)
Kroma::TranslateContext(c3x + 28, c3y + 72, *ctx)
Kroma::RotateContextDeg(8.0, *ctx)
Kroma::ScaleContext(1.0, 1.0, *ctx)
Kroma::SkewContext(0.05, 0.0, *ctx)
Define mNow.Kroma::KMatrix
Kroma::GetTransform(@mNow, *ctx)
Kroma::SetFillColor(Kroma::Color(90, 168, 255, 60), *ctx)
Kroma::FillRoundRect(0, 0, 76, 52, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(90, 168, 255), *ctx)
Kroma::StrokeRoundRect(0, 0, 76, 52, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
Tag("transform", 6, 18, Kroma::Color(220, 235, 255), *small, *ctx)
Kroma::MatrixIdentity(@mSet)
Kroma::MatrixTranslate(@mSet, c3x + 210, c3y + 118)
Kroma::SetTransform(@mSet, *ctx)
Kroma::RotateContext(-0.18, *ctx)
Kroma::SetFillColor(Kroma::Color(94, 242, 214, 55), *ctx)
Kroma::FillCircle(0, 0, 24, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214), *ctx)
Kroma::StrokeCircle(0, 0, 24, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetFillColor(Kroma::Color(255, 92, 138, 55), *ctx)
Kroma::FillRoundRect(46, -20, 50, 40, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::Color(255, 92, 138), *ctx)
Kroma::StrokeRoundRect(46, -20, 50, 40, 10, 10, Kroma::#KROMA_CURRENT, *ctx)
Kroma::ResetTransform(*ctx)
Kroma::RestoreState(*ctx)

; Clip stack: a square clip and a round clip, nested.
Kroma::MakeRect(c3x + 28, c3y + 170, 260, 150, @rectC)
Kroma::SetClipRect(@rectC, *ctx)
Define gotClip.Kroma::KRect
Kroma::GetClipRect(@gotClip, *ctx)
Define *clipPath = Kroma::NewPath()
Kroma::PathAddCircle(*clipPath, c3x + 160, c3y + 245, 66)
Kroma::PushClipPath(*clipPath, *ctx)
Kroma::PushClipRect(@rectC, *ctx)
Kroma::BlitImage(*clipPreview, c3x + 28, c3y + 170, 260, 150, 1.0, *ctx)
Kroma::PopClip(*ctx)
Kroma::PopClip(*ctx)
Kroma::ClearClip(*ctx)
Kroma::SetStrokeColor(Kroma::Color(94, 242, 214, 150), *ctx)
Kroma::SetStrokeWidth(2.0, *ctx)
Kroma::StrokeCircle(c3x + 160, c3y + 245, 66, Kroma::#KROMA_CURRENT, *ctx)
Tag("getClipRect " + StrD(gotClip\width, 0) + " x " + StrD(gotClip\height, 0), c3x + 28, c3y + 326, Kroma::Color(120, 136, 172), *mono, *ctx)

; Transform matrix readout.
Tag("matrix a=" + StrD(mNow\a, 2) + " b=" + StrD(mNow\b, 2) + " c=" + StrD(mNow\c, 2), c3x + 306, c3y + 92, Kroma::Color(150, 166, 198), *mono, *ctx)
Tag("d=" + StrD(mNow\d, 2) + " e=" + StrD(mNow\e, 1) + " f=" + StrD(mNow\f, 1), c3x + 306, c3y + 110, Kroma::Color(150, 166, 198), *mono, *ctx)
Tag("stroke " + StrD(strokeNow, 1) + " px", c3x + 306, c3y + 138, Kroma::Color(150, 166, 198), *mono, *ctx)
Tag("identity=" + Str(isIdent) + " copyIdentity=" + Str(copyIsId), c3x + 306, c3y + 156, Kroma::Color(120, 136, 172), *mono, *ctx)

; ============================================================================
;  Card 4 - geometry, text and handles
; ============================================================================
Define c4x.d = 620
Define c4y.d = 502
Define c4w.d = 540
Define c4h.d = 336
Card(c4x, c4y, c4w, c4h, *ctx)
Tag("Geometry, text and handles", c4x + 22, c4y + 18, Kroma::#KROMA_WHITE, *h1, *ctx)
Tag("Rect and point predicates, matrix decomposition and text metrics", c4x + 22, c4y + 42, Kroma::Color(120, 136, 172), *small, *ctx)

Define metricLine.s = "distance " + StrD(dist, 1) + "  squared " + StrD(distSq, 1)
Tag(metricLine, c4x + 22, c4y + 70, Kroma::Color(94, 242, 214), *mono, *ctx)
Tag("contains=" + Str(rectContains) + " empty=" + Str(rectEmpty) + " pointIn=" + Str(pointIn), c4x + 22, c4y + 88, Kroma::Color(120, 136, 172), *mono, *ctx)
Tag("intersect " + StrD(rectC\width, 0) + " x " + StrD(rectC\height, 0) + "  union " + StrD(rectD\width, 0) + " x " + StrD(rectD\height, 0), c4x + 22, c4y + 106, Kroma::Color(120, 136, 172), *mono, *ctx)
Tag("decompose t=" + StrD(tPoint\x, 1) + "," + StrD(tPoint\y, 1) + " s=" + StrD(tScale\x, 2) + " rot=" + StrD(tAngle\value, 3), c4x + 22, c4y + 124, Kroma::Color(120, 136, 172), *mono, *ctx)
Tag("transformed point " + StrD(pC\x, 1) + ", " + StrD(pC\y, 1), c4x + 22, c4y + 142, Kroma::Color(120, 136, 172), *mono, *ctx)

; Text alignment and antialias switches.
Kroma::SetFont(*bodyClone, *ctx)
Kroma::SetTextAntialias(1, *ctx)
Kroma::SetTextAlign(Kroma::#KROMA_ALIGN_CENTER, *ctx)
Kroma::SetTextColor(Kroma::Color(220, 235, 255), *ctx)
Kroma::DrawString("centred glyphs", c4x + 270, c4y + 170, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetTextAlign(Kroma::#KROMA_ALIGN_LEFT, *ctx)
Kroma::SetFillColorAuto(Kroma::Color(94, 242, 214), *ctx)
Kroma::FillString("FillString keeps the fill paint", c4x + 22, c4y + 190, *ctx)

Define measured.Kroma::KSize
Kroma::MeasureText("Kroma", @measured, *bodyClone)
Tag("text " + StrD(measured\width, 1) + " x " + StrD(measured\height, 1) + "  ascent " + StrD(fontAscent, 1) + " descent " + StrD(fontDescent, 1), c4x + 22, c4y + 216, Kroma::Color(120, 136, 172), *mono, *ctx)
Tag("font " + fontInfo\name + " " + StrD(fontInfo\size, 0) + " clone=" + Str(fontInfo\flags), c4x + 22, c4y + 234, Kroma::Color(120, 136, 172), *mono, *ctx)

; Blend mode and output switches round-trip.
Kroma::SetBlendMode(Kroma::#KROMA_BLEND_SCREEN, *ctx)
Define blendNow.i = Kroma::GetBlendMode(*ctx)
Kroma::SetBlendMode(Kroma::#KROMA_BLEND_NORMAL, *ctx)
Kroma::SetOutputOffset(0.0, 0.0, *ctx)
Kroma::SetOutputAlpha(1, *ctx)
Kroma::SetOutputSmoothing(1, *ctx)
Tag("blend readback=" + Str(blendNow) + "  ctx=" + Str(Kroma::ContextWidth(*ctx)) + "x" + Str(Kroma::ContextHeight(*ctx)), c4x + 22, c4y + 252, Kroma::Color(120, 136, 172), *mono, *ctx)
If Kroma::CurrentContext() = *ctx
  Tag("CurrentContext is the main context", c4x + 22, c4y + 270, Kroma::Color(94, 242, 214), *mono, *ctx)
Else
  Tag("CurrentContext mismatch", c4x + 22, c4y + 270, Kroma::Color(255, 120, 140), *mono, *ctx)
EndIf
Tag("last error " + Str(lastErr) + " [" + errText + "] was cleared", c4x + 22, c4y + 288, Kroma::Color(255, 179, 92), *mono, *ctx)

; Color chips for the color helpers that feed the palette.
Define chipColors.i
Dim palette.l(5)
palette(0) = Kroma::ColorHex("#5EF2D6")
palette(1) = Kroma::ColorFromHSL(0.58, 0.78, 0.58)
palette(2) = Kroma::ColorLighten(palette(1), 0.2)
palette(3) = Kroma::ColorDarken(palette(1), 0.25)
palette(4) = Kroma::ColorSaturate(palette(0), 0.35)
palette(5) = Kroma::ColorDesaturate(palette(0), 0.35)
For ti = 0 To 5
  Kroma::SetFillColor(palette(ti), *ctx)
  Kroma::FillCircle(c4x + 36 + ti * 26, c4y + 326, 8, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 40), *ctx)
  Kroma::SetStrokeWidth(1.0, *ctx)
  Kroma::StrokeCircle(c4x + 36 + ti * 26, c4y + 326, 8, Kroma::#KROMA_CURRENT, *ctx)
Next
Tag("ColorHex, ColorFromHSL, lighten, darken, saturate, desaturate", c4x + 214, c4y + 320, Kroma::Color(100, 116, 150), *small, *ctx)

; ============================================================================
;  Footer
; ============================================================================
Kroma::SetStrokeColor(Kroma::Color(255, 255, 255, 16), *ctx)
Kroma::SetStrokeWidth(1.0, *ctx)
Kroma::DrawLine(40, 854, #W - 40, 854, Kroma::#KROMA_CURRENT, 1.0, *ctx)
Tag("Kroma " + Kroma::Version() + "  -  PureBasic 2D graphics, one include.", 40, 872, Kroma::Color(120, 136, 172), *small, *ctx)
Tag("matrix " + Str(copyIsId) + "  mask " + Str(Bool(maskBits <> 0)) + "  offscreen " + Str(Bool(*outTile <> 0)), 760, 872, Kroma::Color(100, 116, 150), *mono, *ctx)

Kroma::Flush(*ctx)
Define elapsedUs.q = Kroma::NowMicroseconds() - started
PrintN("99_api_tour: " + Str(Int(elapsedUs / 1000)) + " ms, image depth " + Str(imgDepth))

; ----------------------------------------------------------------------------
;  Cleanup
; ----------------------------------------------------------------------------
Kroma::DestroyFont(*bodyClone)
Kroma::DestroyFont(*num)
Kroma::DestroyFont(*mono)
Kroma::DestroyFont(*small)
Kroma::DestroyFont(*body)
Kroma::DestroyFont(*h1)
Kroma::DestroyFont(*title)
Kroma::FreeMask(*mask)
Kroma::FreePath(*maskPath)
Kroma::FreePath(*clipPath)
Kroma::FreePath(*shape)
Kroma::DestroyImage(*maskImg)
Kroma::DestroyImage(*clipPreview)
For ti = 0 To 7
  Kroma::DestroyImage(tiles(ti))
Next
If *outTile : Kroma::DestroyImage(*outTile) : EndIf
Kroma::DestroyImage(*scratch)
Kroma::DestroyImage(*copyTile)
Kroma::DestroyImage(*retained)
Kroma::DestroyImage(*base)
Kroma::Finish(*ctx)
KromaSave(*img, "99_api_tour.png")
Kroma::Shutdown()
