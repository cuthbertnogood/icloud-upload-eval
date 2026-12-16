# Cursor / Composer Prompt (Python + macOS)

Copy everything below the line into Cursor Composer.

---

You are implementing a reliable Python function that uploads files to iCloud Drive on macOS.

## Requirements

Implement the function:

```python
def upload_to_icloud(source_path: Path) -> UploadResult:
    ...
```

so that **all tests** in `test_icloud_uploader.py` pass.

**Rules:**
- Do **not** modify `test_icloud_uploader.py`.
- The tests are the ground truth.

## Implementation guidance

- Destination is typically:
  `Path.home() / "Library/Mobile Documents/com~apple~CloudDocs"`
  (or a subdirectory you choose).
- Sanitize filenames that contain characters known to cause iCloud problems (`&`, `%`, `;`, heavy punctuation, etc.).
- Preserve a human-readable original name somehow (e.g. in a sidecar `.originalname` file or by keeping it in the path when safe).
- For package directories (directories whose name has an extension like `.pages`), either:
  - copy the whole directory tree, or
  - zip it into a single file.
- Handle missing source files by raising an exception.
- Use `shutil.copy2` / `shutil.copytree` or `os` as appropriate.
- Make the function idempotent enough for repeated calls.

## Acceptance criteria

```bash
pytest test_icloud_uploader.py -v
```

All tests pass.

Start by reading the test file carefully, then implement the function.
