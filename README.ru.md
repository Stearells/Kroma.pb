<p align="center">
  <img src="assets/logo.svg" width="112" height="112" alt="Логотип Kroma">
</p>

<h1 align="center">Kroma</h1>

<p align="center">
  <strong>Быстрая и точная 2D-графика для PureBasic — один include, одна поверхность, все выходы.</strong>
</p>

<p align="center">
  <a href="https://stearells.github.io/Kroma.pb/"><img src="assets/docs-button-ru.svg" width="268" height="52" alt="Открыть документацию"></a>
</p>

<p align="center">
  <a href="README.md">English version</a> &nbsp;·&nbsp;
  <a href="docs/ru/getting-started.md">Начало работы</a> &nbsp;·&nbsp;
  <a href="docs/ru/api.md">Справочник API</a> &nbsp;·&nbsp;
  <a href="#лицензия">Лицензия MIT</a>
</p>

---

Kroma — immediate-mode фреймворк 2D-графики, написанный полностью на PureBasic. Он владеет 32-битной RGBA-поверхностью и программным растеризатором, а затем выводит одни и те же пиксели в любую нативную цель рисования PureBasic. Без DLL, состояния GPU и зависимостей сверх стандартной библиотеки PureBasic.

```purebasic
XIncludeFile "Kroma.pbi"

*img = Kroma::NewImage(640, 360, Kroma::#KROMA_WHITE)
*ctx = Kroma::Begin(*img)
Kroma::SetFillColor(Kroma::Color(94, 242, 214))
Kroma::FillRoundRect(40, 40, 300, 160, 24, 24)
*font = Kroma::NewFont("Segoe UI", 22, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*font)
Kroma::SetTextColor(Kroma::#KROMA_WHITE)
Kroma::DrawString("Привет, Kroma!", 40, 230)
Kroma::DestroyFont(*font)
Kroma::Finish(*ctx)

Kroma::SaveImageFile(*img, "hello.png")
Kroma::DestroyImage(*img)
```

## Почему Kroma

- **Одна модель рендеринга.** Примитивы, пути, глифы, градиенты, маски и эффекты растеризуются в один 32-битный RGBA-буфер, поэтому пиксели одинаковы в любом выходе.
- **Полный набор инструментов 2D.** 298 публичных процедур: обработка изображений, построение путей, аффинные трансформации, стилизованный текст, градиенты, текстурные кисти, маски, 28 эффектов, режимы смешивания и практичный SVG.
- **Нативная совместимость с PureBasic.** Импорт, экспорт и блиттинг изображений PB без потерь в обе стороны. Рисование в `WindowOutput()`, `ScreenOutput()`, `SpriteOutput()`, `ImageOutput()`, `PrinterOutput()`, `CanvasOutput()` и `TextureOutput()`.
- **Предсказуемость и проверяемость.** 106 тестов в 12 наборах покрывают публичный API. Каждая объявленная процедура встречается в примерах, которые сохраняют настоящие изображения.
- **Кроссплатформенность по построению.** Только стандартная библиотека PureBasic; платформенный графический бэкенд не требуется.

## Возможности

| Область | Что входит |
| --- | --- |
| Поверхности | RGBA-изображения, подсчёт ссылок, обрезка, быстрая очистка, доступ к пикселям и буферу, зеркала PB |
| Изображения | Загрузка и сохранение PNG, JPEG, BMP и других форматов PB; клонирование, обрезка, отражение, поворот, тайлинг, trim, изменение размера, фильтры nearest/bilinear/bicubic/Lanczos, fit и cover |
| Пиксели | `GetPixel`, `SetPixel`, массовые копии, операции RGB/alpha, сравнение, средний и доминирующий цвет |
| Рисование | Прямоугольники, скруглённые прямоугольники, тени, окружности, эллипсы, кольца, треугольники, полигоны, линии, дуги, секторы, хорды, звёзды, сплайны, стрелки, сетки, шахматные узоры |
| Пути | Move/line/quadratic/cubic/close, прямоугольники, скруглённые прямоугольники, окружности, эллипсы, полигоны, дуги, SVG path data, границы, hit-testing, выборка, длина |
| Краски | Сплошные цвета, линейные/радиальные/круговые/ромбовидные градиенты, до 256 остановок, spread pad/repeat/reflect, текстурные кисти, глобальная альфа |
| Трансформации | Аффинные матрицы, translate/rotate/scale/skew, сохранение и восстановление состояния, матричное разложение и инверсия |
| Текст | Дескрипторы шрифтов, измерение, ascent/descent, выравнивание, повёрнутые строки, текстовые блоки, текст по пути, заливка глифов, сглаживание |
| Маски | 8-битные маски покрытия из прямоугольников, эллипсов, путей, изображений (яркость), альфа-канала и градиентов; размытие, инверсия, комбинирование, выборка |
| Эффекты | Размытие, Gaussian blur, свечение, тень, обводка, резкость, emboss, edge detect, пикселизация, шум, виньетка, цветокоррекция, дуотон, хроматическая аберрация, scanlines, halftone и другие |
| SVG | Документы из строки, файла или памяти; фигуры, группы, трансформации, наследуемые стили, текст, правила заливки и прозрачность |
| Выходы | Изображения Kroma и все семь нативных выходов PB с настройками смещения, альфы и сглаживания |
| Композитинг | 15 режимов смешивания, coverage blending, трансформированный и прямоугольный блиттинг, помощники смешивания цветов |

## Требования

- **PureBasic 6.0 или новее.** Скрипты тестов и бенчмарков по умолчанию используют x64 FASM-компилятор `C:\Program Files\PureBasic\Compilers\pbcompiler.exe`.
- Windows, macOS или Linux. Входящая автоматизация PowerShell рассчитана на Windows; сама библиотека — переносимый код PureBasic.
- Перед использованием экрана, спрайтов или 3D-текстур соответствующая подсистема PureBasic должна быть открыта. Кодеки изображений Kroma включает сама.

## Установка

Скопируйте `Kroma.pbi` и весь каталог `src/` в проект, сохранив их рядом:

```text
MyProject/
  Kroma.pbi
  src/
  main.pb
```

Подключите входной файл один раз:

```purebasic
XIncludeFile "Kroma.pbi"

Kroma::Init()
; рисование
Kroma::Shutdown()
```

`Kroma::Init()` идемпотентна, конструкторы вызывают её автоматически. `Shutdown()` освобождает глобальные шрифты, временные изображения и примитивы синхронизации; после неё можно снова вызвать `Init()`.

Подробнее — в [руководстве по началу работы](docs/ru/getting-started.md): вывод в окно, совместимость с изображениями PB и обработка ошибок.

## Цели вывода

| Цель | Точка входа | Примечания |
| --- | --- | --- |
| Изображение Kroma | `Begin(*img)` | Прямой рендеринг во владеемую поверхность |
| Нативное изображение PB | `BeginImageOutput(image)` | 24- или 32-битное изображение PB |
| Окно | `BeginWindow(window)` | Вывод через `WindowOutput()` |
| Canvas-гаджет | `BeginCanvas(gadget)` | Вывод через `CanvasOutput()` |
| Экран | `BeginScreen(width, height)` | Требует открытого экрана |
| Спрайт | `BeginSprite(sprite)` | Требует подсистемы спрайтов |
| Принтер | `BeginPrinter(width, height)` | Требует задания печати |
| 3D-текстура | `BeginTexture(texture)` | Требует подсистемы 3D |

При `Finish` Kroma синхронизирует данные с 32-битным зеркалом PB и выводит их через `DrawImage`. Недоступный бэкенд завершается предсказуемой ошибкой, а не падением.

## Примеры

Тринадцать самостоятельных программ покрывают каждую объявленную процедуру и сохраняют результат в `examples/out/`:

| # | Пример | Содержание |
| --- | --- | --- |
| 01 | `01_hello.pb` | Минимальный полный рендер |
| 02 | `02_primitives.pb` | Все примитивы рисования |
| 03 | `03_paths.pb` | Пути, кривые, штриховка и правила заливки |
| 04 | `04_paints.pb` | Цвета, градиенты и текстуры |
| 05 | `05_images.pb` | Инструменты обработки изображений |
| 06 | `06_effects.pb` | Все 28 эффектов и эффекты с маской |
| 07 | `07_text.pb` | Типографика, выравнивание и текст по пути |
| 08 | `08_masks.pb` | Маски, комбинирование и обрезка |
| 09 | `09_svg.pb` | SVG из файлов, строк и трансформации |
| 10 | `10_blend.pb` | Все режимы смешивания и варианты блиттинга |
| 11 | `11_outputs.pb` | Нативные цели вывода PB |
| 12 | `12_dashboard.pb` | Полноценная панель в стиле GUI |
| 99 | `99_api_tour.pb` | Весь публичный API на одной поверхности |

<p align="center">
  <img src="docs/web/assets/shots/12_dashboard.png" alt="Панель, отрисованная Kroma" width="720">
</p>

## Документация

Документация репозитория написана в Markdown и читается прямо на GitHub:

- [Содержание документации](docs/README.md)
- [Русская документация](docs/ru/README.md)
  - [Начало работы](docs/ru/getting-started.md)
  - [Руководство по архитектуре](docs/ru/guide.md)
  - [Справочник API](docs/ru/api.md)
- [English documentation](docs/en/README.md)
  - [Getting started](docs/en/getting-started.md)
  - [Architecture guide](docs/en/guide.md)
  - [API reference](docs/en/api.md)

Веб документация:

**🌐 <https://stearells.github.io/Kroma.pb/>**

Индекс API для сайта и оба Markdown-справочника генерируются из `src/kroma_declare.pbi`, поэтому не могут разойтись с объявлениями:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build_docs.ps1
```

## Тесты и бенчмарки

Все наборы используют `Libs/Testing.pb-main/Testing.pbi` и печатают `RESULT: OK` при успехе. Бенчмарки используют общий harness `bench/bench_common.pbi`.

```powershell
powershell -ExecutionPolicy Bypass -File tests/run.ps1
powershell -ExecutionPolicy Bypass -File bench/run.ps1
```

Если установлен [Task](https://taskfile.dev/), те же задачи доступны через `task`:

```powershell
task test       # собрать и запустить 12 наборов тестов
task build      # собрать все 13 примеров
task examples   # собрать, запустить и обновить скриншоты документации
task bench      # запустить четыре бенчмарка
task docs       # пересобрать web- и Markdown-справочники API
task verify     # тесты + сборка + бенчмарки
```

## Структура проекта

```text
Kroma.pbi              публичный входной include
src/                   объявления и реализация
tests/                 12 наборов, 106 тестов, PowerShell-раннер
examples/              13 полных примеров
bench/                 harness и 4 бенчмарка
assets/                SVG-логотип, кнопки и контент
docs/                  Markdown-документация (en/ru) и HTML-сайт docs/web
scripts/               сборка документации, примеров и ассетов
Taskfile.yml           test / build / examples / bench / docs / verify
```

## Лицензия

Kroma распространяется по [лицензии MIT](LICENSE). Copyright (c) 2026 Kroma contributors.
