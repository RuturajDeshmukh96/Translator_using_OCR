import pytesseract
from pathlib import Path
import os
from app.config import settings

print(f"Checking Tesseract at: {settings.TESSERACT_CMD}")

try:
    pytesseract.pytesseract.tesseract_cmd = settings.TESSERACT_CMD
    version = pytesseract.get_tesseract_version()
    print(f"SUCCESS: Tesseract version {version} found!")
except Exception as e:
    print(f"FAILED: Tesseract not found or error occurred: {e}")

# Check if file exists
if Path(settings.TESSERACT_CMD).exists():
    print(f"File exists at {settings.TESSERACT_CMD}")
else:
    print(f"File does NOT exist at {settings.TESSERACT_CMD}")

# List C:\Program Files\Tesseract-OCR if it exists
path = r"C:\Program Files\Tesseract-OCR"
if os.path.exists(path):
    print(f"Folder {path} exists. Contents:")
    print(os.listdir(path))
else:
    print(f"Folder {path} does NOT exist.")
