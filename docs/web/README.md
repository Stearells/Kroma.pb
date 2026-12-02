# Kroma — HTML documentation

This folder is the standalone static documentation site. Keep its internal structure intact:

```text
web/
  index.html
  en/
  ru/
  assets/
```

## Preview locally

From the repository root:

```powershell
python -m http.server 8765 --directory docs/web
```

Open <http://127.0.0.1:8765/>.
