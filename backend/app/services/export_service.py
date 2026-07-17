"""
Export Service — Generate TXT and PDF exports from translation results.
"""
import os
import uuid
from pathlib import Path
from datetime import datetime, timezone

from loguru import logger
from app.config import settings


class ExportService:
    """Generate downloadable exports from translation results."""

    def export_as_txt(
        self,
        history_id: str,
        title: str,
        pages: list[dict],
    ) -> dict:
        """Export translation result as a plain text file."""
        export_dir = Path(settings.EXPORT_DIR) / history_id
        export_dir.mkdir(parents=True, exist_ok=True)

        filename = "result.txt"
        file_path = export_dir / filename

        lines = [
            f"LinguaBridge Translation Export",
            f"Title: {title}",
            f"Exported: {datetime.now(timezone.utc).isoformat()}",
            "=" * 60,
            "",
        ]

        for page in pages:
            page_num = page.get("page_number", 1)
            original = page.get("original_text", "")
            translated = page.get("translated_text", "")

            lines.append(f"--- Page {page_num} ---")
            lines.append("")
            lines.append("ORIGINAL TEXT:")
            lines.append(original)
            lines.append("")
            lines.append("ENGLISH TRANSLATION:")
            lines.append(translated)
            lines.append("")
            lines.append("-" * 40)
            lines.append("")

        content = "\n".join(lines)
        file_path.write_text(content, encoding="utf-8")

        file_size = file_path.stat().st_size
        download_url = f"/exports/{history_id}/{filename}"

        logger.info(f"Exported TXT: {download_url} ({file_size} bytes)")
        return {
            "download_url": download_url,
            "format": "txt",
            "file_size_bytes": file_size,
        }

    def export_as_pdf(
        self,
        history_id: str,
        title: str,
        pages: list[dict],
    ) -> dict:
        """Export translation result as a PDF file using PyMuPDF."""
        import fitz  # PyMuPDF

        export_dir = Path(settings.EXPORT_DIR) / history_id
        export_dir.mkdir(parents=True, exist_ok=True)

        filename = "result.pdf"
        file_path = export_dir / filename

        doc = fitz.open()

        # Title page
        page = doc.new_page(width=595, height=842)  # A4
        page.insert_text(
            (50, 80),
            "LinguaBridge Translation Export",
            fontsize=20,
            fontname="helv",
            color=(0, 0.3, 0.6),
        )
        page.insert_text(
            (50, 120),
            f"Title: {title}",
            fontsize=14,
            fontname="helv",
        )
        page.insert_text(
            (50, 150),
            f"Exported: {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M UTC')}",
            fontsize=10,
            fontname="helv",
            color=(0.5, 0.5, 0.5),
        )

        # Content pages
        for page_data in pages:
            page_num = page_data.get("page_number", 1)
            original = page_data.get("original_text", "N/A")
            translated = page_data.get("translated_text", "N/A")

            pdf_page = doc.new_page(width=595, height=842)

            y = 50
            pdf_page.insert_text(
                (50, y),
                f"Page {page_num}",
                fontsize=16,
                fontname="helv",
                color=(0, 0.3, 0.6),
            )
            y += 30

            pdf_page.insert_text(
                (50, y),
                "Original Text:",
                fontsize=12,
                fontname="helv",
                color=(0.3, 0.3, 0.3),
            )
            y += 20

            # Wrap and insert original text
            for line in self._wrap_text(original, max_chars=80):
                if y > 780:
                    pdf_page = doc.new_page(width=595, height=842)
                    y = 50
                pdf_page.insert_text((50, y), line, fontsize=10, fontname="helv")
                y += 14

            y += 20
            pdf_page.insert_text(
                (50, y),
                "English Translation:",
                fontsize=12,
                fontname="helv",
                color=(0, 0.5, 0.2),
            )
            y += 20

            # Wrap and insert translated text
            for line in self._wrap_text(translated, max_chars=80):
                if y > 780:
                    pdf_page = doc.new_page(width=595, height=842)
                    y = 50
                pdf_page.insert_text((50, y), line, fontsize=10, fontname="helv")
                y += 14

        doc.save(str(file_path))
        doc.close()

        file_size = file_path.stat().st_size
        download_url = f"/exports/{history_id}/{filename}"

        logger.info(f"Exported PDF: {download_url} ({file_size} bytes)")
        return {
            "download_url": download_url,
            "format": "pdf",
            "file_size_bytes": file_size,
        }

    def _wrap_text(self, text: str, max_chars: int = 80) -> list[str]:
        """Wrap text into lines of max_chars width."""
        if not text:
            return ["(empty)"]

        words = text.replace("\n", " ").split()
        lines = []
        current = ""

        for word in words:
            if len(current) + len(word) + 1 > max_chars:
                if current:
                    lines.append(current)
                current = word
            else:
                current = f"{current} {word}" if current else word

        if current:
            lines.append(current)

        return lines if lines else ["(empty)"]
