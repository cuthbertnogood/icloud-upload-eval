# icloud-tools: Automation Guide for iCloud Drive on macOS

**Modern CLI replacement for `brctl download` / `evict` (removed in Sonoma 14+).**

Tool: https://github.com/icanhasjonas/icloud-tools

Use this when simple `cp` into iCloud Drive is not enough (stuck uploads, need to force download, pin important files, free space, or automate status checks).

## Installation

```bash
# Homebrew (recommended)
brew tap icanhasjonas/tap
brew install icloud-tools

# If icloudpd is installed (name conflict):
brew unlink icloudpd
brew install icloud-tools
```

Verify:
```bash
icloud --help
icloud status
```

Requires macOS 14+.

## Key Commands for Automation

| Task | Command |
|------|---------|
| Status (recursive) | `icloud status -r ~/Library/Mobile\ Documents/com~apple~CloudDocs` |
| Only cloud-only files | `icloud status --cloud -r PATH` |
| Force download | `icloud download -r -j 5 PATH` |
| Make cloud-only (free space) | `icloud evict -r PATH` |
| Pin ("Keep Downloaded") | `icloud pin -r PATH` |
| Unpin | `icloud unpin -r PATH` |
| Copy with download-first | `icloud cp -r -j 5 SRC DEST` |
| Move with download-first | `icloud mv SRC DEST` |

Useful flags:
- `--json` — NDJSON for scripting
- `--dry-run` / `-d` — preview
- `-v` — verbose
- `-j N` — concurrent downloads (default 3)
- `-t SEC` — timeout floor (default 120s, scales with file size)

## Example Scripts

### Download everything before backup / offline
```bash
#!/bin/zsh
set -euo pipefail
ICLOUD="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
icloud download -r -j 8 -v "$ICLOUD"
```

### Free space (evict old folder)
```bash
icloud evict --dry-run -r "$HOME/Library/Mobile Documents/com~apple~CloudDocs/OldProjects"
icloud evict -r "$HOME/Library/Mobile Documents/com~apple~CloudDocs/OldProjects"
```

### Pin important files
```bash
icloud pin -r "$HOME/Library/Mobile Documents/com~apple~CloudDocs/Important"
# or by Finder tag
icloud pin --from-tag Green -r "$HOME/Library/Mobile Documents/com~apple~CloudDocs"
```

### JSON status for further processing
```bash
icloud status --json -r "$ICLOUD" | jq 'select(.status == "cloud-only")'
```

## Launchd Example (daily download)

`~/Library/LaunchAgents/com.user.icloud-download.plist`:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.user.icloud-download</string>
    <key>ProgramArguments</key>
    <array>
        <string>/opt/homebrew/bin/icloud</string>
        <string>download</string>
        <string>-r</string>
        <string>-j</string>
        <string>4</string>
        <string>/Users/YOU/Library/Mobile Documents/com~apple~CloudDocs/Backups</string>
    </array>
    <key>StartCalendarInterval</key>
    <dict>
        <key>Hour</key>
        <integer>8</integer>
        <key>Minute</key>
        <integer>0</integer>
    </dict>
    <key>StandardOutPath</key>
    <string>/tmp/icloud-download.log</string>
    <key>StandardErrorPath</key>
    <string>/tmp/icloud-download.err</string>
</dict>
</plist>
```

Load:
```bash
launchctl load ~/Library/LaunchAgents/com.user.icloud-download.plist
```

## Limitations

- Works only under `~/Library/Mobile Documents/` (Desktop & Documents if synced).
- No per-byte progress (APFS atomic extent swap).
- Pinned files are skipped by `evict`.
- For very large trees, batch by folder and monitor timeouts.

## Relation to this repo

This tool complements the Python `uploader.py`:
- Use `uploader.py` for reliable **copy into** iCloud Drive (sanitization, packages, conflicts).
- Use `icloud` CLI for **status, force download, pin, evict** after the copy, or for ongoing maintenance.

See `INTEGRATION.md` for how an agent should wire both together.
