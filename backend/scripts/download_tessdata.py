import os
import urllib.request
from pathlib import Path

def download_tessdata():
    base_dir = Path(__file__).resolve().parent.parent
    tessdata_dir = base_dir / "models_cache" / "tessdata_best"
    tessdata_dir.mkdir(parents=True, exist_ok=True)

    # URLs for the 'tessdata_best' models
    models = {
        "nep.traineddata": "https://github.com/tesseract-ocr/tessdata_best/raw/main/nep.traineddata",
        "sin.traineddata": "https://github.com/tesseract-ocr/tessdata_best/raw/main/sin.traineddata",
        "eng.traineddata": "https://github.com/tesseract-ocr/tessdata_best/raw/main/eng.traineddata"
    }

    print(f"Downloading high-accuracy OCR models to: {tessdata_dir}")
    
    for filename, url in models.items():
        filepath = tessdata_dir / filename
        if not filepath.exists():
            print(f"Downloading {filename}...")
            urllib.request.urlretrieve(url, filepath)
            print(f"  > Saved {filename}")
        else:
            print(f"  > {filename} already exists, skipping.")

    print("\nAll OCR models are ready.")

if __name__ == "__main__":
    download_tessdata()
