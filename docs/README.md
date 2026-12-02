# Kroma documentation

Kroma is a fast, modular 2D graphics framework for PureBasic. This directory contains two forms of the same documentation:

- **Markdown documentation** — intended for reading directly in the GitHub repository.
- **HTML documentation** — a standalone static site in [`docs/web/`](web/README.md), ready to publish to GitHub Pages.

## Languages

| Language | Overview | Getting started | Architecture guide | API reference |
| --- | --- | --- | --- | --- |
| English | [Overview](en/README.md) | [Getting started](en/getting-started.md) | [Guide](en/guide.md) | [API](en/api.md) |
| Русский | [Обзор](ru/README.md) | [Начало работы](ru/getting-started.md) | [Руководство](ru/guide.md) | [API](ru/api.md) |

## Online documentation

The HTML version is published on GitHub Pages:

**<https://stearells.github.io/Kroma.pb/>**

The site is complete in [`docs/web/`](web/).

## HTML site

```text
docs/web/
  index.html        language chooser
  en/               English pages
  ru/               Russian pages
  assets/           styles, scripts, API index, logo, screenshots
```

To preview it locally from the repository root:

```powershell
python -m http.server 8765 --directory docs/web
```

Then open <http://127.0.0.1:8765/>.

## Regenerating references

The web search index and both Markdown API references are generated from `src/kroma_declare.pbi`:

```powershell
task docs
```

Or directly:

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build_docs.ps1
```
