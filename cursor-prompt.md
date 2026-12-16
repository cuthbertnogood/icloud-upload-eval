# Cursor / Composer Prompt for iCloud Uploader

Copy everything below the line into Cursor Composer (or Claude / Codex agent) together with the test file.

---

You are implementing a production-grade iCloud file uploader.

## Requirements

Create a class `ICloudUploader` that conforms to the protocol shown in `ICloudUploaderTests.swift`.

The implementation MUST:

1. Successfully upload every file that the tests in `ICloudUploaderTests.swift` exercise.
2. **Never** modify the test file. The tests are the ground truth.
3. Handle the following known iCloud pitfalls:
   - Filenames containing `&`, `%`, `#`, `?`, `;`, accents, spaces, and other special characters.
   - Package/bundle files (`.pages`, `.key`, `.numbers`, directories that are packages).
   - Empty files and multi-megabyte files.
   - Proper error propagation when the source file does not exist.

## Implementation guidance

- Prefer CloudKit `CKAsset` or the ubiquity container via `FileManager` + `NSFileCoordinator`.
- Sanitize filenames before writing to iCloud while keeping a human-readable original name (e.g. store original name in metadata or a sidecar).
- For package files, either:
  - Zip the package into a single file, or
  - Use `UIDocument`/`NSDocument` serialized representation.
- Always use file coordination when touching ubiquity files.
- Surface clear errors (`CKError`, quota exceeded, network, etc.).

## Acceptance criteria

All tests in `ICloudUploaderTests.swift` pass when run on an iOS Simulator with iCloud signed in.

If you are unsure about any edge case, write additional defensive code rather than assuming the happy path.

Start by reading the test file carefully, then implement the uploader.
