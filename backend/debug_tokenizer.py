from transformers import AutoTokenizer
import os

MODELS_DIR = r"d:\MiniProject\offlinetranslator\backend\models_cache"
model_name = "facebook/nllb-200-distilled-600M"

try:
    tokenizer = AutoTokenizer.from_pretrained(model_name, cache_dir=MODELS_DIR)
    print(f"Tokenizer type: {type(tokenizer)}")
    
    if hasattr(tokenizer, 'lang_code_to_id'):
        print("lang_code_to_id exists")
        print(f"Sample: {list(tokenizer.lang_code_to_id.items())[:5]}")
    else:
        print("lang_code_to_id does NOT exist")
        # Try finding it elsewhere
        for attr in ['additional_special_tokens', 'vocab']:
            if hasattr(tokenizer, attr):
                print(f"{attr} exists")
    
    # Check for eng_Latn
    try:
        id = tokenizer.convert_tokens_to_ids("eng_Latn")
        print(f"eng_Latn ID via convert_tokens_to_ids: {id}")
    except Exception as e:
        print(f"convert_tokens_to_ids failed: {e}")

except Exception as e:
    print(f"Error: {e}")
