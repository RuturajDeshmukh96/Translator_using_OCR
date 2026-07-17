"""
PDF Service — Extract page images from PDFs using PyMuPDF.
"""
import fitz  # PyMuPDF
from loguru import logger


class PDFService:
    """Extract images and metadata from PDF documents."""

    def get_page_count(self, pdf_path: str) -> int:
        """Return the number of pages in a PDF."""
        with fitz.open(pdf_path) as doc:
            return len(doc)

    def extract_page_as_image(
        self,
        pdf_path: str,
        page_number: int = 0,
        dpi: int = 400,
    ) -> bytes:
        """Extract a single PDF page as high-resolution PNG bytes."""
        with fitz.open(pdf_path) as doc:
            if page_number >= len(doc):
                raise ValueError(
                    f"Page {page_number} out of range (total: {len(doc)})"
                )

            page = doc[page_number]
            mat = fitz.Matrix(dpi / 72, dpi / 72)  # Scale for DPI
            pix = page.get_pixmap(matrix=mat, colorspace=fitz.csRGB)
            return pix.tobytes("png")

    def extract_all_pages(self, pdf_path: str, dpi: int = 400) -> list[bytes]:
        """Extract all pages as PNG image bytes."""
        with fitz.open(pdf_path) as doc:
            pages = []
            total = len(doc)
            for i, page in enumerate(doc):
                mat = fitz.Matrix(dpi / 72, dpi / 72)
                pix = page.get_pixmap(matrix=mat, colorspace=fitz.csRGB)
                pages.append(pix.tobytes("png"))
                logger.debug(f"Extracted PDF page {i + 1}/{total}")
            return pages

    def get_selectable_text(self, pdf_path: str, page_number: int) -> str:
        """Extract selectable text from a PDF page if available."""
        with fitz.open(pdf_path) as doc:
            page = doc[page_number]
            text = page.get_text().strip()
            return text

    def get_metadata(self, pdf_path: str) -> dict:
        """Extract PDF metadata."""
        with fitz.open(pdf_path) as doc:
            return {
                "page_count": len(doc),
                "title": doc.metadata.get("title", ""),
                "author": doc.metadata.get("author", ""),
                "creator": doc.metadata.get("creator", ""),
            }
