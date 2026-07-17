# Technical Report: Offline Image Translator

## 1. What does this app do?
This is a mobile app that lets you take a photo of text (like a signboard or a book), and it translates that text into your language. 

The best part? It works completely **offline**. You do not need to be connected to the internet to use it.

## 2. Who is it for?
It is great for travelers or students who need to read foreign languages in places with bad internet or no Wi-Fi.

## 3. How was it built?
We used two main tools to build this:
* **Flutter:** This is used to make the actual mobile app that the user taps and uses on their phone.
* **Python (AI Models):** This works behind the scenes on the phone to do the heavy lifting of reading images and translating words.

## 4. How does it work?
Here is the step-by-step process when you use the app:
1. **Take a Photo:** You point your phone camera at some text.
2. **Find the Text:** The app analyzes the image and draws boxes around where the words are hiding.
3. **Read the Text (OCR):** The app acts like human eyes to read the printed words in those boxes and turns them into digital text.
4. **Translate:** A smart, offline AI translator takes those digital words and switches them into the language you chose.
5. **Show the Result:** The app pops the translated words back onto your screen!

## 5. Why is this special?
Normally, translating pictures requires powerful cloud servers and a fast internet connection. We managed to compress these smart AI models so they can live right inside your phone. This means your photos never leave your phone, keeping your data totally private and safe.
