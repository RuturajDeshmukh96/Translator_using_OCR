"""
Image preprocessing pipeline for OCR quality improvement.
Steps: grayscale → denoise → deskew → binarize → resize
"""
import cv2
import numpy as np
from PIL import Image
import io
from loguru import logger


class PreprocessingService:
    """OpenCV-based image preprocessing for optimal OCR accuracy."""

    def preprocess_for_ocr(self, image_bytes: bytes) -> bytes:
        """Full preprocessing pipeline. Returns improved image bytes."""
        logger.debug("Starting image preprocessing pipeline...")
        img = self._bytes_to_cv2(image_bytes)
        img = self._to_grayscale(img)
        img = self._denoise(img)
        img = self._deskew(img)
        img = self._binarize(img)
        img = self._resize_if_small(img)
        logger.debug("Image preprocessing complete.")
        return self._cv2_to_bytes(img)

    def _bytes_to_cv2(self, image_bytes: bytes) -> np.ndarray:
        """Convert raw bytes to OpenCV image array."""
        nparr = np.frombuffer(image_bytes, np.uint8)
        img = cv2.imdecode(nparr, cv2.IMREAD_COLOR)
        if img is None:
            raise ValueError("Failed to decode image bytes")
        return img

    def _to_grayscale(self, img: np.ndarray) -> np.ndarray:
        """Convert to grayscale for OCR processing."""
        return cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)

    def _denoise(self, img: np.ndarray) -> np.ndarray:
        """Remove noise using Non-local Means Denoising."""
        return cv2.fastNlMeansDenoising(img, h=10)

    def _deskew(self, img: np.ndarray) -> np.ndarray:
        """Correct skew angle using Hough transform."""
        edges = cv2.Canny(img, 50, 150, apertureSize=3)
        lines = cv2.HoughLines(edges, 1, np.pi / 180, 200)
        if lines is None:
            return img

        angles = [line[0][1] for line in lines]
        median_angle = np.median(angles)
        skew_angle = (median_angle - np.pi / 2) * (180 / np.pi)

        if abs(skew_angle) < 0.5:
            return img

        logger.debug(f"Correcting skew angle: {skew_angle:.2f}°")
        h, w = img.shape[:2]
        center = (w // 2, h // 2)
        M = cv2.getRotationMatrix2D(center, skew_angle, 1.0)
        return cv2.warpAffine(
            img, M, (w, h),
            flags=cv2.INTER_CUBIC,
            borderMode=cv2.BORDER_REPLICATE,
        )

    def _binarize(self, img: np.ndarray) -> np.ndarray:
        """Adaptive thresholding for variable lighting conditions."""
        return cv2.adaptiveThreshold(
            img, 255,
            cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
            cv2.THRESH_BINARY, 31, 2,
        )

    def _resize_if_small(self, img: np.ndarray, min_width: int = 1000) -> np.ndarray:
        """Upscale small images for better OCR accuracy."""
        h, w = img.shape[:2]
        if w < min_width:
            scale = min_width / w
            logger.debug(f"Upscaling image from {w}px to {int(w * scale)}px width")
            return cv2.resize(
                img, None, fx=scale, fy=scale,
                interpolation=cv2.INTER_CUBIC,
            )
        return img

    def _cv2_to_bytes(self, img: np.ndarray) -> bytes:
        """Convert OpenCV image array back to PNG bytes."""
        success, buffer = cv2.imencode(".png", img)
        if not success:
            raise RuntimeError("Failed to encode processed image to PNG")
        return buffer.tobytes()
