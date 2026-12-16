# Real-World Problematic Filenames for iCloud

These names have caused failures in production apps.

## Confirmed problematic

- `Yamaha CP70 & CP80.rcta` — ampersand causes backup dialogs
- `report%202024.pdf` — percent leads to duplication
- `café-menu.pdf` — accented characters → zero-byte upload on some paths
- `appium !@#$%^&_-+={}l[] ;\'.,_ ; logs.pdf` — mixed specials crash or fail
- `Document.pages` (package) — treated as directory, not regular file
- `Keynote Presentation.key`
- Files larger than ~50 MB without proper chunking

## Characters to sanitize or encode

```
& % # ? + / : * " < > | ; ' ` ~ ! @ $ ^ = { } [ ] \
```

Plus non-ASCII letters in some code paths.

## Recommended sanitization strategy

1. Replace dangerous characters with a safe substitute (e.g. `_` or percent-encoding that you later reverse).
2. Keep the original name in CloudKit record metadata or a hidden sidecar file.
3. Limit total path length (iCloud has practical limits around 255 characters per component).

Use this list when extending the eval suite.
