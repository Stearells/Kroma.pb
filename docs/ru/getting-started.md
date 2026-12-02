# Начало работы

[Содержание документации](README.md) · [English version](../en/getting-started.md) · [Руководство по архитектуре](guide.md) · [Справочник API](api.md)

Kroma — это один include-файл и модуль. Ничего не нужно устанавливать, копировать DLL и настраивать графический драйвер.

> 🌐 **Онлайн-документация:** <https://stearells.github.io/Kroma.pb/>

## Требования

- **PureBasic 6.0 или новее.** Входящие скрипты по умолчанию используют x64 FASM-компилятор `C:\Program Files\PureBasic\Compilers\pbcompiler.exe`.
- Windows, macOS или Linux. Статическая документация и автоматизация PowerShell разработаны на Windows; сама библиотека — переносимый код PureBasic.
- Перед использованием экрана, спрайтов или 3D-текстур соответствующая подсистема PureBasic должна быть открыта.
- Кодеки изображений, которые вы используете, Kroma включает автоматически.

Kroma использует только стандартную библиотеку PureBasic. Она не оборачивает NanoVG, Cairo, Skia или нативный toolkit; растеризатор, сглаживание путей, покрытие текста, выборка масок и фильтры реализованы на PureBasic.

## Подключение Kroma

Скопируйте `Kroma.pbi` и весь каталог `src/` в проект, сохранив их рядом:

```text
MyProject/
  Kroma.pbi
  src/
    kroma_declare.pbi
    kroma_module.pbi
    ...
  main.pb
```

Подключите входной файл один раз в начале программы:

```purebasic
XIncludeFile "Kroma.pbi"

Kroma::Init()
; ... рисование ...
Kroma::Shutdown()
```

`Kroma::Init()` идемпотентна, конструкторы вызывают её автоматически. `Shutdown()` освобождает глобальный шрифт, временные изображения и примитивы синхронизации; после неё библиотеку можно снова инициализировать.

## Первое изображение

`KImage` — непрозрачная обёртка над 32-битной RGBA-поверхностью. Создайте изображение, откройте контекст, нарисуйте, завершите, сохраните и уничтожьте:

```purebasic
XIncludeFile "Kroma.pbi"

Kroma::Init()

*img = Kroma::NewImage(640, 360, Kroma::Color(12, 16, 30))
If *img = 0
  Debug "create failed: " + Kroma::LastErrorText()
  End
EndIf

*ctx = Kroma::Begin(*img)
Kroma::SetFillColor(Kroma::Color(94, 242, 214))
Kroma::FillRoundRect(40, 40, 260, 140, 22, 22)
Kroma::SetStrokeColor(Kroma::Color(90, 168, 255))
Kroma::SetStrokeWidth(3.0)
Kroma::StrokeRoundRect(40, 40, 260, 140, 22, 22)

*font = Kroma::NewFont("Segoe UI", 20, Kroma::#KROMA_TEXT_BOLD)
Kroma::SetFont(*font)
Kroma::SetTextColor(Kroma::#KROMA_WHITE)
Kroma::DrawString("Привет, Kroma!", 62, 100)
Kroma::DestroyFont(*font)

Kroma::Finish(*ctx)

Kroma::SaveImageFile(*img, "hello.png")
Kroma::DestroyImage(*img)
Kroma::Shutdown()
```

`Finish` возвращает `1` при успехе. Для контекста изображения она освобождает контекст; для окна или другого бэкенда ещё и выводит поверхность.

> **Текущий цвет.** Процедуры рисования принимают `#KROMA_CURRENT`, чтобы использовать уже установленный цвет или краску. Поэтому `DrawString(text, x, y)` работает без явной передачи цвета.

## Рисование в окно

У каждого нативного выхода PureBasic есть точка входа `Begin*`. Размеры по умолчанию берутся из текущего размера цели:

```purebasic
If OpenWindow(0, 0, 0, 900, 600, "Kroma window", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
  *ctx = Kroma::BeginWindow(0)
  Kroma::Clear(Kroma::Color(10, 13, 24), *ctx)

  *g = Kroma::NewGradient(Kroma::#KROMA_GRADIENT_LINEAR)
  Kroma::GradientAddStop(*g, 0.0, Kroma::Color(94, 242, 214))
  Kroma::GradientAddStop(*g, 1.0, Kroma::Color(90, 168, 255))
  Kroma::GradientSetLinear(*g, 40, 40, 860, 560)
  Kroma::SetFillGradient(*g, *ctx)
  Kroma::FillRoundRect(40, 40, 820, 520, 32, 32, Kroma::#KROMA_CURRENT, *ctx)
  Kroma::FreeGradient(*g)

  Kroma::Finish(*ctx)     ; выводит поверхность через WindowOutput()
  Repeat : Until WaitWindowEvent() = #PB_Event_CloseWindow
EndIf
```

Для нового кадра снова вызовите `BeginWindow`. Контексты лёгкие, но хранят буферы покрытия и кэш глифов; повторное использование дешевле создания.

## Нативные изображения PB

Kroma и изображения PureBasic используют одинаковый 32-битный формат цвета. Конвертация без потерь работает в обе стороны:

```purebasic
; PB -> Kroma
pb = LoadImage(#PB_Any, "photo.png")
*kroma = Kroma::NewImageFromPB(pb)

; Kroma -> PB (новое изображение)
pbOut = Kroma::CopyToPBImage(*kroma)

; Kroma -> PB (существующее изображение)
pbTarget = CreateImage(#PB_Any, 640, 360, 32)
Kroma::CopyToPBImage(*kroma, pbTarget)
```

Можно также рисовать Kroma-изображение в любую активную цель PureBasic через `BlitImage`, когда контекст привязан к этой цели. Мост дополняют `GetPixel`, `SetPixel`, `CopyFromPBImage` и `CopyToPBImage`.

## Ошибки и состояние

Публичные функции возвращают `0` при ошибке и устанавливают потокобезопасный код ошибки. `LastError()` возвращает код, `LastErrorText()` — стабильное описание, `ClearError()` сбрасывает канал.

```purebasic
*path = Kroma::PathFromSVG("M 0 0 L")
If *path = 0
  Select Kroma::LastError()
    Case Kroma::#KROMA_ERROR_SVG
      Debug "Не удалось разобрать path data."
    Default
      Debug Kroma::LastErrorText()
  EndSelect
  Kroma::ClearError()
EndIf
```

| Код | Значение |
| --- | --- |
| `#KROMA_OK` | Ошибки нет. |
| `#KROMA_ERROR_INVALID_ARGUMENT` | Параметр вне допустимого диапазона. |
| `#KROMA_ERROR_INVALID_HANDLE` | Обёртка пуста, уничтожена или не является дескриптором Kroma. |
| `#KROMA_ERROR_STATE` | Нет активного контекста или цель в неверном состоянии. |
| `#KROMA_ERROR_IO` | Файл не удалось прочитать или записать. |
| `#KROMA_ERROR_DECODE` | Изображение или SVG не удалось декодировать. |
| `#KROMA_ERROR_UNSUPPORTED` | Запрошенный бэкенд или формат недоступен. |

## Сборка, тесты, бенчмарки

В репозитории есть PowerShell-скрипты, которые вызывает Taskfile. В Windows:

```powershell
task test       # собрать и запустить все 12 тестовых наборов
task build      # собрать все примеры
task examples   # собрать и запустить примеры, сохранить PNG
task bench      # запустить четыре бенчмарка
task docs       # пересобрать web- и Markdown-справочники API
task verify     # тесты + сборка + бенчмарки
```

Без `task` скрипты запускаются напрямую:

```powershell
powershell -ExecutionPolicy Bypass -File tests/run.ps1
powershell -ExecutionPolicy Bypass -File scripts/build_examples.ps1
powershell -ExecutionPolicy Bypass -File bench/run.ps1
```

Сборка одного примера x64 FASM-компилятором:

```powershell
& "C:\Program Files\PureBasic\Compilers\pbcompiler.exe" examples\01_hello.pb /OUTPUT examples\01_hello.exe /CONSOLE
.\examples\01_hello.exe
```

## Что дальше

- [Руководство по архитектуре](guide.md) — контексты, пути, краски, маски, эффекты, SVG и конвейер вывода подробно.
- [Справочник API](api.md) — все 298 процедур с сигнатурами по подсистемам.
- [README репозитория](../../README.ru.md) — установка, примеры и лицензия.
