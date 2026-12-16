from pathlib import Path
from dataclasses import dataclass
from typing import Optional
import shutil

@dataclass
class UploadResult:
    success: bool
    cloud_path: Optional[Path] = None
    error: Optional[str] = None


def upload_to_icloud(source_path: Path) -> UploadResult:
    """
    Upload a file or directory to iCloud Drive on macOS.
    Must pass all tests in test_icloud_uploader.py.
    """
    # TODO:
    # 1. Validate source exists
    # 2. Sanitize filename if needed
    # 3. Determine destination under iCloud Drive
    # 4. Copy (file or tree)
    # 5. Return UploadResult

    raise NotImplementedError("Implement me so the pytest suite passes")


# Suggested helper
def sanitize_filename(name: str) -> str:
    bad = set("&%#?+/:;\"'<>|*\\")
    return "".join(c if c not in bad else "_" for c in name)
