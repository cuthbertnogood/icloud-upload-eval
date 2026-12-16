# Integration Guide (for AI Coding Agents)

**Give your agent this repository link and ask it to follow this file.**

Repository: https://github.com/cuthbertnogood/icloud-upload-eval

---

## Instructions for the AI Agent

You are integrating a reliable iCloud Drive upload helper into an existing Python project that runs on macOS.

### Goal

1. Make file uploads to iCloud Drive robust (special characters, packages, errors).
2. Add detection and safe resolution of iCloud sync conflicts ("conflicted copy" files).
3. Keep the existing pytest eval (`test_icloud_uploader.py`) as the acceptance criterion. **Do not modify the test file.**

### Step-by-step

1. **Copy the core module**

   Place `uploader.py` into the project (or a suitable package directory).

   It already contains:
   - `upload_to_icloud()`
   - `sanitize_filename()`
   - `find_conflicts()`, `resolve_conflict()`, `resolve_all_conflicts()`

2. **Wire the tests**

   - Put `test_icloud_uploader.py` into `tests/` (or keep it at the root).
   - Edit the test file **only** to change the import line from the placeholder to:

     ```python
     from uploader import upload_to_icloud, UploadResult
     ```

   - Delete the local placeholder definition of `upload_to_icloud` and `UploadResult` inside the test file.
   - **Do not change any assertions.**

3. **Verify the eval**

   ```bash
   pip install pytest
   pytest tests/test_icloud_uploader.py -v
   ```

   All tests must pass. If they fail, fix only the implementation in `uploader.py`.

4. **Add conflict handling to the real upload path**

   After a successful `upload_to_icloud()` call (or on a schedule), run:

   ```python
   from uploader import resolve_all_conflicts

   # Dry-run first
   resolve_all_conflicts(strategy="newest", dry_run=True)

   # When confident
   resolve_all_conflicts(strategy="newest", dry_run=False)
   ```

   Recommended default strategy: `"newest"` (keep the file with the later modification time).

5. **Destination path**

   Default is:

   ```python
   Path.home() / "Library/Mobile Documents/com~apple~CloudDocs"
   ```

   If the project uses a specific iCloud container or subdirectory, pass it as `destination_dir=`.

6. **Package files**

   Directories ending in `.pages`, `.key`, `.numbers`, etc. are treated as packages and copied with `shutil.copytree`. This is already handled.

7. **Optional: CLI for manual cleanup**

   ```bash
   python uploader.py scan --dir "$HOME/Library/Mobile Documents/com~apple~CloudDocs"
   python uploader.py resolve --strategy newest          # dry-run
   python uploader.py resolve --strategy newest --apply  # actually delete losers
   ```

### Acceptance criteria

- `pytest` on the eval suite passes.
- Uploading a file with `&` or `%` in the name produces a sanitized destination name.
- Package directories are uploaded correctly.
- Non-existent sources raise `FileNotFoundError`.
- Conflict scanning finds files containing "conflicted copy".

### What not to do

- Do not modify `test_icloud_uploader.py` assertions.
- Do not silently delete user data. Always support dry-run first.
- Do not assume PyObjC is available; the filesystem approach is sufficient for most scripts.

---

## Research notes (iCloud conflicts on macOS)

- Official Apple behavior: when document versions conflict, a dialog appears in supporting apps. Multiple kept versions get numbered names (`filename 2`, `filename 3`).
- At the filesystem level (scripts, non-document apps), iCloud commonly creates files named like:
  `original (conflicted copy from DeviceName on YYYY-MM-DD HH.MM.SS).ext`
- Some conflicts are resolved silently by iCloud; this can lead to data loss if not monitored.
- Recommended practice for automation: scan for conflict markers, compare mtime, keep the newer file, and log everything.

Sources:
- Apple Support: "If document versions conflict in iCloud Drive on Mac"
- Observations from real macOS systems (Sonoma / Sequoia / later)

---

## After integration

Tell the user:
- Where you placed `uploader.py`
- How to run the tests
- How to enable automatic conflict resolution (or that it is dry-run by default)
- Any project-specific destination path you configured
