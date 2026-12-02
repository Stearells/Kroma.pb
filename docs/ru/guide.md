# Руководство по архитектуре

[Содержание документации](README.md) · [English version](../en/guide.md) · [Начало работы](getting-started.md) · [Справочник API](api.md)

Kroma намеренно проста на уровне API и явна внутри: одна поверхность, один контекст, один растеризатор и небольшой набор непрозрачных дескрипторов.

> 🌐 **Онлайн-документация:** <https://stearells.github.io/Kroma.pb/>

## Модель

Всё начинается с `KImage`: 32-битного RGBA-буфера с шириной, высотой, шагом строки и счётчиком ссылок. `KContext` привязывает состояние рисования к изображению и хранит пути, краски, обрезки и трансформации. Команды растеризуются сразу; нет ни отложенного графа сцены, ни списка команд GPU.

```text
KImage -> KContext -> растеризатор -> поверхность -> бэкенд
                              ^
                        путь / краска / клип
```

Текст, градиенты, маски и эффекты используют ту же поверхность. Маска — это буфер по байту на пиксель, а не второй путь рендеринга. Градиент выбирается по пикселю через текущую трансформацию. Эффект — обычная операция над изображением с необязательной маской и прямоугольником.

## Поверхность и пиксели

Нативный формат Kroma — `$AABBGGRR`, тот же, что у 32-битных изображений PureBasic и функции `RGBA()`. Младший байт — красный, старший — альфа. `Red()`, `Green()`, `Blue()` и `Alpha()` работают с цветами Kroma напрямую.

```purebasic
c = Kroma::Color(20, 140, 220, 200)   ; почти непрозрачный синий
Debug Red(c)                          ; 20
Debug Green(c)                        ; 140
Debug Blue(c)                         ; 220
Debug Alpha(c)                        ; 200
```

Для отдельных пикселей используйте `GetPixel` и `SetPixel`, для прямого доступа — `ImagePixels` и `ImageStride`, для массовых операций — `ClearImage`, `CopyImageTo`, `CopyImageRect` и `GrabImageRect`. Запись пикселей защищена блокировкой изображения, поэтому изображения можно совместно использовать в контекстах разных потоков, если один контекст не используется одновременно.

## Контексты

`Begin` и функции вывода `Begin*` создают контекст и делают его текущим. `Finish` освобождает его и для бэкенда выводит результат. Всегда закрывайте контекст:

```purebasic
*ctx = Kroma::Begin(*img)
Kroma::Clear(Kroma::Color(12, 16, 30), *ctx)
Kroma::FillCircle(320, 180, 120, Kroma::Color(94, 242, 214), *ctx)
Kroma::Finish(*ctx)
```

Большинство процедур принимают необязательный `*ctx`. Если его опустить, используется текущий контекст. Внутри вспомогательных процедур лучше передавать контекст явно: это сохраняет активный контекст стабильным, когда для отдельной плитки вызывается другой `Begin`.

> **Композиция вне экрана.** `BeginOutput` создаёт отдельную поверхность и контекст. Рисуйте, вызовите `Flush` или `Finish`, а если пиксели нужны после завершения — клонируйте `ContextImage` до `Finish`.

Полезные функции жизненного цикла: `CurrentContext`, `ContextImage`, `ContextWidth`, `ContextHeight`, `Flush` и `Present`.

## Координаты и трансформации

Координаты задаются в пикселях, начало — в левом верхнем углу, Y растёт вниз. Матрица контекста аффинная и включает перенос, поворот, масштаб и наклон. Трансформации компонуются с текущей матрицей:

```purebasic
Kroma::SaveState(*ctx)
Kroma::TranslateContext(400, 300)
Kroma::RotateContextDeg(18)
Kroma::ScaleContext(1.2, 0.8)
Kroma::FillRoundRect(-90, -50, 180, 100, 18, 18, Kroma::Color(90, 168, 255), *ctx)
Kroma::RestoreState(*ctx)
```

`GetTransform` читает текущую матрицу, `SetTransform` устанавливает её, `ResetTransform` возвращает единичную. Помощники матриц — чистые операции над значениями: `MatrixIdentity`, `MatrixTranslate`, `MatrixRotate`, `MatrixRotateDeg`, `MatrixScale`, `MatrixSkew`, `MatrixMultiply`, `MatrixInvert`, `MatrixDecompose` и `MatrixTransformPoint`.

При трансформации пути толщина обводки тоже трансформируется. Пути обрезки растеризуются в пространстве устройства, поэтому область обрезки остаётся стабильной при изменении матрицы.

## Состояние и обрезка

Контекст хранит краску заливки, краску обводки, цвет текста, шрифт, режим смешивания, глобальную альфу, толщину линии, окончания, соединения, предел митры, штриховку, правило заливки, стек обрезки, параметры вывода и трансформацию. `SaveState` / `RestoreState` сохраняют и восстанавливают это состояние.

```purebasic
Kroma::SaveState(*ctx)
Kroma::SetBlendMode(Kroma::#KROMA_BLEND_SCREEN, *ctx)
Kroma::SetGlobalAlpha(0.6, *ctx)
Kroma::BlitImage(*texture, 0, 0, 800, 600, 1.0, *ctx)
Kroma::RestoreState(*ctx)
```

Обрезка бывает двух видов. Прямоугольная дешевле и задаётся `SetClipRect`; стек — `PushClipRect` и `PopClip`. Обрезка путём строит маску покрытия и задаётся `SetClipPath` или `PushClipPath`. `ClearClip` снимает всю обрезку.

Параметры линий независимы от геометрии: `SetLineCap`, `SetLineJoin`, `SetMiterLimit`, `SetDash`, `SetDashPattern` и `ClearDash`.

## Пути

`KPath` — центральный тип геометрии. Он хранит команды move, line, quadratic, cubic и close; базовые фигуры добавляются как сегменты пути.

```purebasic
*p = Kroma::NewPath()
Kroma::PathMoveTo(*p, 40, 40)
Kroma::PathLineTo(*p, 300, 40)
Kroma::PathCubicTo(*p, 360, 40, 360, 220, 300, 220)
Kroma::PathLineTo(*p, 40, 220)
Kroma::PathClose(*p)

Kroma::SetFillColor(Kroma::Color(94, 242, 214, 180), *ctx)
Kroma::FillShape(*p, Kroma::#KROMA_CURRENT, *ctx)
Kroma::SetStrokeColor(Kroma::#KROMA_WHITE, *ctx)
Kroma::SetStrokeWidth(3.0, *ctx)
Kroma::StrokeShape(*p, Kroma::#KROMA_CURRENT, 3.0, *ctx)
Kroma::FreePath(*p)
```

Помощники фигур: `PathAddRect`, `PathAddRoundRect`, `PathAddCircle`, `PathAddEllipse`, `PathAddPolygon`, `PathAddArc`, `PathArcTo` и `PathAddPath`. Информация о пути доступна через `PathBounds`, `PathContains`, `PathPointAt`, `PathTotalLength`, `PathIsEmpty` и `PathTransform`. `PathFromSVG` разбирает строку path data SVG.

По умолчанию заливка использует правило non-zero. Переключение — `SetFillRule(#KROMA_FILL_EVENODD)`. Геометрия обводки строится как объединение замкнутых полигонов и заливается по non-zero, что даёт стабильные соединения и окончания при любой толщине.

## Краски и градиенты

Заливка и обводка могут быть сплошным цветом, градиентом или текстурой. Градиент настраивается один раз и устанавливается через `SetFillGradient` или `SetStrokeGradient`:

```purebasic
*g = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
Kroma::GradientAddStop(*g, 0.00, Kroma::Color(94, 242, 214))
Kroma::GradientAddStop(*g, 0.55, Kroma::Color(90, 168, 255))
Kroma::GradientAddStop(*g, 1.00, Kroma::Color(176, 107, 255))
Kroma::GradientSetLinear(*g, 0, 0, 800, 600)
Kroma::GradientSetSpread(*g, Kroma::#KROMA_SPREAD_REFLECT)
Kroma::SetFillGradient(*g, *ctx)
Kroma::FillRoundRect(40, 40, 720, 520, 28, 28, Kroma::#KROMA_CURRENT, *ctx)
Kroma::FreeGradient(*g)
```

Четыре типа градиента: линейный, радиальный, круговой (sweep) и ромбовидный. `GradientSetOpacity` умножает прозрачность остановок, `GradientSetSpread` выбирает pad, repeat или reflect, а `GradientClearStops` / `GradientStopCount` управляют списком остановок.

Текстуры — обычные изображения Kroma, выбираемые через текущую трансформацию; их устанавливают `SetFillTexture` и `SetStrokeTexture`. Координаты текстуры заворачиваются по размеру исходного изображения, что даёт тайловую кисть без отдельного режима.

## Примитивы

Слой рисования покрывает больше, чем команды 2D Drawing и VectorDrawing PureBasic. Кроме прямоугольников, скруглённых прямоугольников, окружностей, эллипсов, треугольников, полигонов, линий, дуг, секторов, хорд и колец есть звёзды, сетки, шахматные узоры, сплайны, стрелки, прямоугольники с тенью и фигуры на путях.

| Семейство | Примеры |
| --- | --- |
| Прямоугольники | `FillRect`, `StrokeRect`, `FillRoundRect`, `StrokeRoundRect`, `FillShadowRect` |
| Круглые | `FillCircle`, `StrokeCircle`, `FillEllipse`, `StrokeEllipse`, `FillRing`, `StrokeRing` |
| Угловые | `DrawArc`, `FillPie`, `FillChord`, `FillStar`, `StrokeStar` |
| Полигоны | `FillTriangle`, `StrokeTriangle`, `FillPolygon`, `StrokePolygon`, `DrawPolyline` |
| Кривые | `DrawCubic`, `DrawQuadratic`, `DrawSpline`, `DrawArrow` |
| Узоры | `FillGrid`, `FillCheckerboard`, `FillShape`, `StrokeShape`, `DrawShape` |

Все примитивы учитывают текущую краску заливки и обводки, трансформацию, обрезку, режим смешивания, глобальную альфу, штриховку и параметры линий.

## Текст

Шрифты создаются через `NewFont(name, size, flags)`; пустое имя означает семейство по умолчанию. Шрифт — дескриптор: установите его через `SetFont` и освободите через `DestroyFont`. `CloneFont`, `GetFont` и `FontInfo` помогают с общими и инспектируемыми шрифтами.

```purebasic
*title = Kroma::NewFont("Georgia", 34, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*title, *ctx)
Kroma::SetTextColor(Kroma::Color(240, 248, 255), *ctx)
Kroma::DrawString("Rendered by Kroma", 40, 40, Kroma::#KROMA_CURRENT, *ctx)

Debug Kroma::MeasureTextWidth("Rendered by Kroma", *title)
Debug Kroma::MeasureTextHeight("Rendered by Kroma", *title)
```

Размещение текста: `DrawStringRotated`, `DrawStringBox` с горизонтальным и вертикальным выравниванием, `DrawStringOnPath` и `FillString`, который заливает глифы текущей краской вместо сплошного цвета. Для тонкой настройки есть `SetTextAlign`, `SetTextAntialias`, `TextAscent` и `TextDescent`.

Покрытие глифов кэшируется в контексте. Нативный текстовый движок PB возвращает непрозрачный прямоугольник с альфой 255, поэтому Kroma вычисляет покрытие по яркости каналов RGB, а не по альфе.

## Изображения и эффекты

Изображения можно масштабировать, обрезать, отражать, поворачивать, тайлить, обрезать поля и компоновать. Масштабирование поддерживает nearest, bilinear, bicubic и Lanczos через `#KROMA_FILTER_*`. `ScaleImageFit` и `ScaleImageCover` реализуют две типовые политики компоновки.

```purebasic
*thumb = Kroma::CloneImage(*photo)
Kroma::ScaleImageCover(*thumb, 320, 200, Kroma::#KROMA_FILTER_BICUBIC)
*clip = Kroma::NewPath()
Kroma::PathAddRoundRect(*clip, 0, 0, 320, 200, 18, 18)
Kroma::SetClipPath(*clip, *ctx)
Kroma::BlitImage(*thumb, 0, 0, 320, 200, 1.0, *ctx)
Kroma::ClearClip(*ctx)
Kroma::FreePath(*clip)
Kroma::DestroyImage(*thumb)
```

Эффекты — операции над изображением на месте с необязательной маской и прямоугольником. Основные функции: `Blur`, `GaussianBlur`, `Grayscale`, `Sepia`, `Invert`, `AdjustBrightness`, `AdjustContrast`, `AdjustSaturation`, `HueRotate`, `AdjustTemperature`, `Tint`, `Threshold`, `Posterize`, `GammaCorrection`, `Levels`, `Sharpen`, `Emboss`, `EdgeDetect`, `Pixelate`, `AddNoise`, `Vignette`, `Colorize`, `Duotone`, `Glow`, `DropShadow`, `Outline`, `ChromaticAberration`, `Scanlines` и `Halftone`.

`ApplyEffect` открывает тот же каталог через числовую константу `#KROMA_EFFECT_*` — удобно для браузеров эффектов и стека отмены. `ImageDiff`, `ImageDiffRect`, `ImageAverageColor`, `ImageDominantColor` и `ImageCountOpaque` помогают сравнивать и анализировать изображения.

## Маски

`KMask` — 8-битный буфер покрытия. Его можно заполнять прямоугольниками, эллипсами и путями, строить по яркости или альфе изображения, размывать, инвертировать, комбинировать с другой маской и читать по пикселям.

```purebasic
*mask = Kroma::NewMask(512, 512, 0)
Kroma::MaskFillEllipse(*mask, 256, 256, 220, 220, 255)
Kroma::MaskBlur(*mask, 12.0)
Kroma::MaskCombine(*mask, *other, Kroma::#KROMA_MASK_MULTIPLY)

Kroma::Grayscale(*image, 1.0, *mask, 0)
Kroma::FreeMask(*mask)
```

`MaskFromImage` использует перцептивную яркость (299/587/114), а `MaskFromAlpha` читает только альфа-канал. `MaskGradient` штампует градиент, `MaskBits` отдаёт буфер, `MaskWidth` / `MaskHeight` сообщают размер.

## SVG

Kroma разбирает SVG из строки, файла или памяти и рисует его в любое изображение. `GetSVGSize` читает размеры документа; `RenderSVG` рисует в заданной позиции, размере и прозрачности.

```purebasic
svg$ = "<svg xmlns='http://www.w3.org/2000/svg' width='240' height='120'>" +
       "<rect x='8' y='8' width='224' height='104' rx='24' fill='#5ef2d6'/>" +
       "<text x='120' y='68' text-anchor='middle' font-size='24' fill='#09101e'>Kroma</text>" +
       "</svg>"
Kroma::RenderSVG(*img, svg$, 0, 0, 240, 120)
```

Рендерер поддерживает контейнеры (`svg`, `g`, `a`, `symbol`), `rect`, `circle`, `ellipse`, `line`, `polyline`, `polygon`, `path` и `text`, а также трансформации translate, scale, rotate, skew и matrix. Заливка, обводка, толщина, прозрачность, opacity заливки/обводки и правила заливки наследуются по дереву. Текст учитывает `text-anchor`, `font-family`, `font-weight` и `font-style`.

`RenderSVG` всегда рисует в переданное изображение. Она открывает собственный контекст, рисует и восстанавливает контекст вызывающего кода, поэтому её безопасно вызывать при активном другом контексте.

## Выходы и совместимость

Бэкенды используют одну и ту же поверхность. При `Finish` Kroma синхронизирует буфер с 32-битным зеркалом PureBasic и вызывает соответствующий `DrawImage`:

| Функция | Вызов бэкенда |
| --- | --- |
| `BeginWindow(window)` | `WindowOutput()` |
| `BeginCanvas(gadget)` | `CanvasOutput()` |
| `BeginScreen(width, height)` | передний план экрана |
| `BeginSprite(sprite)` | `SpriteOutput()` |
| `BeginImageOutput(pbImage)` | `ImageOutput()` |
| `BeginPrinter(width, height)` | векторный вывод принтера |
| `BeginTexture(texture)` | поверхность 3D-текстуры |

`SetOutputOffset`, `SetOutputAlpha` и `SetOutputSmoothing` настраивают вывод. Недоступный бэкенд (например, принтер без задания печати или текстура без 3D-движка) предсказуемо завершается ошибкой и сообщает её через `LastError`.

## Производительность и потоки

Растеризатор использует четыре вертикальных подвыборки на пиксель и аналитическое горизонтальное покрытие. Заливки и обводки обрезаются по границам поверхности до работы с пикселями. Пути уплощаются адаптивно по длине контрольного полигона, глифы кэшируются в контексте.

- Повторно используйте контексты при перерисовке одной цели и изображения вместо создания каждый кадр.
- Для сплошных прямоугольников предпочитайте `FillRect`: у него есть быстрый путь без генерации покрытия.
- Кэшируйте градиенты, пути и шрифты. Создавать их каждый кадр можно, но не нужно.
- Независимые контексты можно запускать в разных потоках; один контекст между потоками делить нельзя.
- Блокировки уровня изображения защищают пиксели и счётчики ссылок. Нативные вызовы PureBasic сериализуются внутри.

> **Бенчмарки.** Программы в `bench/` измеряют цветовую математику, матрицы, измерение путей, маски, заливки, обводки, градиенты, фильтры, кодирование и композитинг. Запускайте их на одной машине для относительных чисел.

## Ограничения и гарантии

- Не более `#KROMA_MAX_STOPS` (256) остановок градиента и `#KROMA_MAX_DASHES` (32) элементов штриховки на контекст.
- Публичные ошибки возвращают `0` и устанавливают код; исключения не используются.
- Каждую обёртку нужно уничтожить ровно один раз. `RetainImage` создаёт вторую обёртку вокруг тех же пикселей; каждой нужен свой `DestroyImage`.
- Отдельный контекст не потокобезопасен. Изображения используют счётчик ссылок и блокировки.
- Поддержка SVG — практичное подмножество, а не полноценный браузерный движок: без встроенного CSS, скриптов, фильтров и внешних ресурсов.

Все сигнатуры — в [справочнике API](api.md). Чтобы прогнать весь публичный API одной картинкой, запустите `examples/99_api_tour.pb`.
