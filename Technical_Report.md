# Technical Report: Offline Translator Using OCR

## 1. Project Overview
The **Offline Translator using OCR** is a mobile application that allows users to capture images of text, extract the words from those images using Optical Character Recognition (OCR), and translate that text into different languages. 

The biggest advantage of this project is that it runs **completely offline**. It uses advanced AI models stored directly on the device, meaning users do not need an internet connection to translate text. 

## 2. Who is this for?
This app is designed for travelers, students, and professionals who need instant translation of signs, documents, or books in areas where the internet is slow, unavailable, or expensive.

## 3. Technology Stack (Tools Used)
The project is divided into two main parts: the User Interface (Frontend) and the Artificial Intelligence Engine (Backend).

* **Frontend (Mobile App):** Built using **Flutter** and **Dart**. This allows the application to be fast, responsive, and work on both Android and iOS phones with a single codebase.
* **Backend (AI & Processing):** Built using **Python**. It controls the heavy lifting associated with image processing and translations.
* **Computer Vision (Image Processing):** Uses **OpenCV** to enhance images and bounding boxes for text detection.
* **Optical Character Recognition (OCR):** Uses the **CRAFT** (Character Region Awareness for Text extraction) machine learning model to accurately detect where text is located in an image, along with customized models trained for reading specific scripts like Devanagari (Hindi, Marathi, etc.).
* **Translation (NLP):** Uses powerful open-source translation AI models from Hugging Face, specifically:
  * **Facebook NLLB-200 (No Language Left Behind):** A highly advanced model capable of translating hundreds of languages seamlessly.
  * **Helsinki-NLP / Opus-MT:** A fast and efficient model used for high-quality language-to-language translation.

## 4. How the System Works
1. **Input:** The user opens the Flutter mobile app and takes a photo of a document or sign.
2. **Detection (CRAFT Model):** The Python backend processes the image and uses the CRAFT model to draw invisible boxes around all the readable sentences and paragraphs.
3. **Reading (OCR Model):** The system passes these boxes to the text-recognition model (like the Devanagari OCR), which reads the pixels and converts them into digital text.
4. **Translation:** The digital text is handed over to the offline AI translation models (like NLLB-200). The AI translates the text from the original language into the user's preferred language.
5. **Output:** The translated text is sent back to the Flutter app and displayed beautifully on the user's screen.

## 5. Main Challenges & Solutions
**Challenge:** High memory usage. AI translation models and OCR systems are usually very large and require massive server computers.
**Solution:** The project utilizes optimized, "distilled" AI models (like the 600M parameter version of NLLB) and local hardware processing to ensure the models can fit and run properly without crashing the system or needing cloud servers.

## 6. Conclusion
By combining modern mobile app development (Flutter) with cutting-edge open-source Artificial Intelligence (Python, PyTorch, NLLB), this project successfully delivers an impressive, fully offline translation tool. It protects user privacy by keeping all image processing on the device and operates seamlessly without relying on the internet.
