"""
LinguaBridge — Custom Exception Classes
"""


class LinguaBridgeException(Exception):
    """Base exception for all application errors."""

    def __init__(self, message: str = "An unexpected error occurred", status_code: int = 500):
        self.message = message
        self.status_code = status_code
        super().__init__(self.message)


class DocumentNotFoundException(LinguaBridgeException):
    """Raised when a document is not found in the database."""

    def __init__(self, document_id: str):
        super().__init__(
            message=f"Document not found: {document_id}",
            status_code=404,
        )


class OCRException(LinguaBridgeException):
    """Raised when OCR extraction fails."""

    def __init__(self, message: str = "OCR extraction failed"):
        super().__init__(message=message, status_code=422)


class TranslationException(LinguaBridgeException):
    """Raised when translation fails."""

    def __init__(self, message: str = "Translation failed"):
        super().__init__(message=message, status_code=422)


class FileProcessingException(LinguaBridgeException):
    """Raised when file processing (upload, PDF extraction) fails."""

    def __init__(self, message: str = "File processing failed"):
        super().__init__(message=message, status_code=400)


class UnsupportedFileTypeException(LinguaBridgeException):
    """Raised when an unsupported file type is uploaded."""

    def __init__(self, file_type: str):
        super().__init__(
            message=f"Unsupported file type: {file_type}. Only JPG, PNG, WEBP, and PDF files are accepted.",
            status_code=400,
        )


class FileTooLargeException(LinguaBridgeException):
    """Raised when uploaded file exceeds size limit."""

    def __init__(self, size_mb: float, max_mb: int):
        super().__init__(
            message=f"File size ({size_mb:.1f} MB) exceeds maximum allowed ({max_mb} MB)",
            status_code=413,
        )


class ModelNotLoadedException(LinguaBridgeException):
    """Raised when a required ML model is not loaded."""

    def __init__(self, model_name: str):
        super().__init__(
            message=f"ML model not loaded: {model_name}. Server may still be starting.",
            status_code=503,
        )
