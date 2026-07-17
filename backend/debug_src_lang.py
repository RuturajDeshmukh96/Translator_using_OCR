from transformers import AutoTokenizer
import os

MODELS_DIR = r"d:\MiniProject\offlinetranslator\backend\models_cache"
model_name = "facebook/nllb-200-distilled-600M"

try:
    tokenizer = AutoTokenizer.from_pretrained(model_name, cache_dir=MODELS_DIR)
    print(f"Initial src_lang: {getattr(tokenizer, 'src_lang', 'Not found')}")
    
    tokenizer.src_lang = "npi_Deva"
    print(f"Updated src_lang: {tokenizer.src_lang}")

except Exception as e:
    print(f"Error: {e}")
