# iCloud Upload Eval Suite

Robust evaluation suite for code that uploads files to iCloud (CloudKit / iCloud Drive / ubiquity container).

## Problem

AI-generated code often fails on real-world files:
- Filenames with special characters (`&`, `%`, `#`, `?`, accents, `;`, etc.)
- Package/bundle files (`.pages`, `.key`, `.numbers`, `.app`)
- Very large files (>50 MB, approaching 50 GB CKAsset limit)
- Files with zero length or unusual permissions
- Concurrent uploads
- Quota / network error recovery

## What is an Eval here

An **eval** is a set of concrete test cases + acceptance criteria that a coding agent (or Cursor Composer) must satisfy. The goal is to force the generated code to handle all edge cases correctly, not just the happy path.

### Core Requirements for Passing Code

1. **Filename sanitization** that preserves meaning but avoids known iCloud-breaking characters.
2. Proper handling of package files (zip or use UIDocument/NSDocument serialization when needed).
3. Chunked / resumable upload for large files where possible.
4. Explicit error handling for `CKError`, quota, network, and file coordinator conflicts.
5. Unit tests that cover the cases below and cannot be cheated by simply rewriting the tests.

## Problematic Characters (confirmed)

| Character | Issue |
|-----------|-------|
| `&` | Sync failures, "couldn't be backed up" |
| `%` | Duplication / loss of original |
| Accents (`é`, `ö`, `ñ`...) | Zero-byte uploads on some paths |
| `;` | Crashes or invalid URL construction |
| `# ? + / : * " < > \|` | URL / FileProvider issues |

## How to Use in Cursor

1. Put `.cursorrules` (or the prompt in `cursor-prompt.md`) into your project.
2. Ask Composer / Agent:

   > Implement a reliable `ICloudUploader` that passes all tests in `ICloudUploaderTests.swift`.
   > Do not modify the tests. Handle every case listed in the test file.
   > Use CloudKit CKAsset or FileManager ubiquity as appropriate.

3. The tests act as the unbreakable eval — if the model rewrites tests to make them pass, you reject the solution.

## Files in this repo

- `ICloudUploaderTests.swift` — the actual eval (XCTest cases)
- `cursor-prompt.md` — ready-to-paste prompt for Cursor
- `problematic-files.md` — list of real-world failing examples
- `example-uploader.swift` — skeleton with TODOs

## Running the Eval

```bash
# In an Xcode project that includes the tests
xcodebuild test -scheme YourApp -destination 'platform=iOS Simulator,name=iPhone 16'
```

Or copy the test cases into your existing test target.

## Extending

Add new cases for:
- Specific error recovery
- Progress reporting
- Conflict resolution (NSFileCoordinator)
- Background upload sessions

---

Created as an example of building a high-quality eval for agentic coding tasks (inspired by the "senior engineers reviewing agent output" market).
