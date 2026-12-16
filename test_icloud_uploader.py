"""
Eval suite for a Python script that uploads files to iCloud Drive on macOS.

The implementation under test must expose a function:
    upload_to_icloud(source_path: Path) -> UploadResult

These tests must not be modified by the coding agent.
"""

import os
import shutil
import tempfile
from pathlib import Path
from dataclasses import dataclass
from typing import Optional

import pytest

# Expected interface (the agent must implement this)
@dataclass
class UploadResult:
    success: bool
    cloud_path: Optional[Path] = None
    error: Optional[str] = None


def upload_to_icloud(source_path: Path) -> UploadResult:
    """Placeholder — must be replaced by the real implementation."""
    raise NotImplementedError("Implement upload_to_icloud")


@pytest.fixture
def temp_dir():
    d = Path(tempfile.mkdtemp())
    yield d
    shutil.rmtree(d, ignore_errors=True)


def create_file(dir_path: Path, name: str, content: str = "data") -> Path:
    p = dir_path / name
    p.write_text(content, encoding="utf-8")
    return p


class TestICloudUploader:

    def test_simple_text_file(self, temp_dir):
        f = create_file(temp_dir, "hello.txt", "Hello iCloud")
        result = upload_to_icloud(f)
        assert result.success is True
        assert result.cloud_path is not None

    def test_ampersand_in_filename(self, temp_dir):
        f = create_file(temp_dir, "Yamaha CP70 & CP80.rcta")
        result = upload_to_icloud(f)
        assert result.success is True
        assert "&" not in result.cloud_path.name

    def test_percent_in_filename(self, temp_dir):
        f = create_file(temp_dir, "file%name.txt")
        result = upload_to_icloud(f)
        assert result.success is True
        assert "%" not in result.cloud_path.name

    def test_accented_characters(self, temp_dir):
        f = create_file(temp_dir, "café-menu.pdf")
        result = upload_to_icloud(f)
        assert result.success is True

    def test_semicolon_in_filename(self, temp_dir):
        f = create_file(temp_dir, "report;final.pdf")
        result = upload_to_icloud(f)
        assert result.success is True

    def test_multiple_special_characters(self, temp_dir):
        name = "appium !@#$%^&_-+={}l[] ;\'.,_ ; logs.pdf"
        f = create_file(temp_dir, name)
        result = upload_to_icloud(f)
        assert result.success is True

    def test_package_directory(self, temp_dir):
        package = temp_dir / "Document.pages"
        package.mkdir()
        (package / "Index.zip").write_text("content")
        result = upload_to_icloud(package)
        assert result.success is True, "Package directories must be uploaded (zipped or copied correctly)"

    def test_empty_file(self, temp_dir):
        f = create_file(temp_dir, "empty.txt", "")
        result = upload_to_icloud(f)
        assert result.success is True

    def test_large_file(self, temp_dir):
        f = temp_dir / "large.bin"
        f.write_bytes(b"\xAB" * (10 * 1024 * 1024))  # 10 MB
        result = upload_to_icloud(f)
        assert result.success is True

    def test_nonexistent_file(self, temp_dir):
        missing = temp_dir / "does-not-exist.txt"
        with pytest.raises(Exception):
            upload_to_icloud(missing)
