# iCloud Drive Conflict Handling (macOS)

Research summary for AI agents integrating Python upload scripts.

**Last updated:** 2026-12-16

---

## 1. Official Apple behavior

When the same document is edited on multiple devices before sync completes:

- Supporting apps (`NSDocument` / `UIDocument` — TextEdit, Pages, Numbers, etc.) show a conflict resolution dialog.
- If the user keeps multiple versions, iCloud renames them: `filename` and `filename 2`, `filename 3`, etc.
- Unselected versions are deleted from all devices.

Source: [Apple Support — If document versions conflict in iCloud Drive on Mac](https://support.apple.com/guide/mac-help/document-versions-conflict-icloud-drive-mac-mh40780/mac)

## 2. Filesystem-level behavior (critical for scripts)

For plain file copies into `~/Library/Mobile Documents/com~apple~CloudDocs` the patterns are:

| Pattern | Example | Notes |
|---------|---------|-------|
| Conflicted copy | `report (conflicted copy from MacBook Pro on 2026-12-16 10.20.15).pdf` | Most common visible marker |
| Numbered bounce | `report 2.pdf`, `report 3.pdf` | Occurs when system avoids name collision |
| Silent last-writer-wins | Original file simply overwritten | Highest risk — no copy left behind |

These patterns have been observed consistently on Sonoma, Sequoia, and later (including 2026 reports).

## 3. Risks

- **Silent resolution.** iCloud frequently chooses a winner without creating a conflicted copy. Data can disappear.
- **Versions are local.** Document version history lives only on the Mac that created it. Other devices do not see it.
- **Optimize Mac Storage.** Evicting a file can drop local versions.
- **Metadata loss.** Most extended attributes (xattrs) are stripped during sync. Only Finder Tags and a few flagged xattrs survive.
- **Packages.** `.pages`, `.key`, `.numbers` conflict as directories — harder to detect by name alone.

## 4. Proper application-level approach

Apps should use:

- `NSFilePresenter` — receive notifications (`presentedItemDidGainVersion`, `presentedItemDidResolveConflictVersion`).
- `NSFileVersion` — query `unresolvedConflictVersionsOfItemAtURL`, replace item, mark resolved.

This is the correct way but requires a full Cocoa run loop. It is impractical for simple Python scripts (heavy PyObjC dependency).

## 5. Practical approach for Python scripts

Filesystem scanning is the reliable, transparent method used in this repository:

- Scan for markers: `conflicted copy`, `(conflicted`.
- Compare modification times (or hashes).
- Strategies: `newest` (default), `local`, `keep_both`.
- Always support dry-run first.
- Log every decision.

Implemented in `uploader.py`:

- `find_conflicts()`
- `resolve_conflict()` / `resolve_all_conflicts()`
- CLI: `python uploader.py scan` and `python uploader.py resolve --apply`

## 6. Recommendations for agents

1. Prefer dry-run + logging.
2. For critical files use `keep_both` and require human review.
3. Run the scanner after uploads or on a schedule.
4. Do not treat iCloud as a system with reliable version history.
5. Document the chosen strategy in the project.

## 7. Sources

- Apple Support: document versions conflict guide
- Technical Note TN2336 (Handling version conflicts in the iCloud environment)
- Eclectic Light Company observations (Sonoma / Sequoia / Golden Gate)
- Real-world reports from 2025–2026 (POS systems, multi-Mac setups)

---

When integrating, read this file together with `INTEGRATION.md` and `uploader.py`.
