"""
LinguaBridge — Image Utility Functions
"""
from PIL import Image
import io


def get_image_dimensions(image_bytes: bytes) -> tuple[int, int]:
    """Return (width, height) of an image from bytes."""
    img = Image.open(io.BytesIO(image_bytes))
    return img.size


def get_image_format(image_bytes: bytes) -> str:
    """Return the format of an image from bytes."""
    img = Image.open(io.BytesIO(image_bytes))
    return img.format or "UNKNOWN"


def convert_to_png(image_bytes: bytes) -> bytes:
    """Convert any image format to PNG bytes."""
    img = Image.open(io.BytesIO(image_bytes))
    buf = io.BytesIO()
    img.save(buf, format="PNG")
    return buf.getvalue()


def resize_image(image_bytes: bytes, max_width: int = 2000) -> bytes:
    """Resize image if wider than max_width, preserving aspect ratio."""
    img = Image.open(io.BytesIO(image_bytes))
    w, h = img.size
    if w > max_width:
        ratio = max_width / w
        new_size = (max_width, int(h * ratio))
        img = img.resize(new_size, Image.Resampling.LANCZOS)

    buf = io.BytesIO()
    img.save(buf, format="PNG")
    return buf.getvalue()
