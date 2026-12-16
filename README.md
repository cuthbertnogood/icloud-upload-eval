# iCloud Upload Eval Suite (Python / macOS)

Robust evaluation suite for **Python scripts** that upload files to iCloud Drive on macOS.

## Problem

AI-generated Python code often fails on real-world files when copying into iCloud Drive:
- Filenames with special characters (`&`, `%`, accents, `;`, etc.)
- Package/bundle directories (`.pages`, `.key`, `.numbers`)
- Empty and large files
- Missing error handling

## What is an Eval here

An **eval** is a set of pytest cases that a coding agent (Cursor Composer / Claude / Codex) must make pass **without modifying the tests**.

### Core Requirements

1. Filename sanitization that avoids characters known to break iCloud sync.
2. Correct handling of package directories (copy as directory or zip).
3. Works for empty files and multi-megabyte files.
4. Raises a clear exception if the source file does not exist.
5. Places the file into the user's iCloud Drive folder (or a configurable destination) so the system can sync it.

## How to Use in Cursor

1. Put the prompt from `cursor-prompt-python.md` into Composer.
2. Ask it to implement `upload_to_icloud` so that all tests in `test_icloud_uploader.py` pass.
3. Explicitly say: **Do not modify the test file.**

## Files

- `test_icloud_uploader.py` — the actual eval (pytest)
- `cursor-prompt-python.md` — ready-to-paste prompt
- `problematic-files.md` — real-world failing examples
- `example_uploader.py` — skeleton

## Running the Eval

```bash
pip install pytest
pytest test_icloud_uploader.py -v
```

(The tests will fail until you implement `upload_to_icloud`.)

## Typical macOS destination

```python
ICLOUD_DRIVE = Path.home() / "Library/Mobile Documents/com~apple~CloudDocs"
```

You can also use a specific container if your script has one.

---

Swift/iOS version is still present for reference, but the primary target is now Python on macOS.
