# iCloud Upload Eval Suite (Python / macOS)

Robust evaluation suite + implementation helpers for **Python scripts** that upload files to iCloud Drive on macOS.

## Quick start for AI agents

**Give the agent this link and tell it to follow `INTEGRATION.md` (and read `CONFLICTS.md` + `ICLOUD_TOOLS.md`):**

https://github.com/cuthbertnogood/icloud-upload-eval

The integration guide is written so an agent can copy the code, wire the tests, add conflict handling, and optionally set up the modern `icloud-tools` CLI without further instructions.

## Problem

AI-generated Python code often fails on real-world files when copying into iCloud Drive:
- Filenames with special characters (`&`, `%`, accents, `;`, etc.)
- Package/bundle directories (`.pages`, `.key`, `.numbers`)
- Empty and large files
- Missing error handling
- Silent iCloud sync conflicts ("conflicted copy" files)
- Stuck uploads that need force-download / status monitoring

## What is an Eval here

An **eval** is a set of pytest cases that a coding agent must make pass **without modifying the tests**.

### Core Requirements

1. Filename sanitization that avoids characters known to break iCloud sync.
2. Correct handling of package directories (copy as directory or zip).
3. Works for empty files and multi-megabyte files.
4. Raises a clear exception if the source file does not exist.
5. Places the file into the user's iCloud Drive folder (or a configurable destination) so the system can sync it.
6. Detects and can resolve "conflicted copy" files created by iCloud.
7. (Recommended) Can use `icloud-tools` for status, force download, pin, and evict.

## Files

| File | Purpose |
|------|---------|
| `uploader.py` | Ready-to-use implementation (`upload_to_icloud` + conflict tools) |
| `test_icloud_uploader.py` | The actual eval (pytest) — do not modify assertions |
| `INTEGRATION.md` | Step-by-step guide for an AI agent to integrate everything |
| `CONFLICTS.md` | Detailed research on iCloud conflict patterns, risks, and recommendations |
| `ICLOUD_TOOLS.md` | Guide to the modern `icloud` CLI for automation (status, download, pin, evict) |
| `cursor-prompt-python.md` | Ready-to-paste prompt for Cursor Composer |
| `example_uploader.py` | Minimal skeleton (superseded by `uploader.py`) |
| `problematic-files.md` | Real-world failing filename examples |

## Running the Eval

```bash
pip install pytest
pytest test_icloud_uploader.py -v
```

(The tests will fail until `upload_to_icloud` is implemented / imported correctly.)

## Conflict handling

```bash
# Scan for conflicted copies
python uploader.py scan

# Dry-run resolution (recommended first)
python uploader.py resolve --strategy newest

# Actually apply
python uploader.py resolve --strategy newest --apply
```

See `CONFLICTS.md` for the full background.

## Modern CLI (icloud-tools)

```bash
brew install icloud-tools   # see ICLOUD_TOOLS.md
icloud status -r "$HOME/Library/Mobile Documents/com~apple~CloudDocs"
icloud download -r -j 4 /path/to/folder
```

## Typical macOS destination

```python
ICLOUD_DRIVE = Path.home() / "Library/Mobile Documents/com~apple~CloudDocs"
```

---

Swift/iOS version is still present for reference, but the primary target is now Python on macOS.
