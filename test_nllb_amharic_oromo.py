from transformers import AutoModelForSeq2SeqLM, NllbTokenizerFast
import torch

model_name = "facebook/nllb-200-distilled-600M"

print("Loading model...")

# Load tokenizer and model
tokenizer = NllbTokenizerFast.from_pretrained(model_name)
model = AutoModelForSeq2SeqLM.from_pretrained(model_name)

# Optional: use GPU if available
device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
model.to(device)


def translate(text, source_lang, target_lang):
    tokenizer.src_lang = source_lang

    encoded = tokenizer(text, return_tensors="pt").to(device)

    # Version-safe way to get language token id
    target_lang_id = tokenizer.convert_tokens_to_ids(target_lang)

    generated = model.generate(
        **encoded,
        forced_bos_token_id=target_lang_id,
        max_length=200
    )

    return tokenizer.batch_decode(generated, skip_special_tokens=True)[0]


# ===== USER INPUT =====

user_text = input("Enter text: ")

print("\nChoose source language:")
print("1 = Amharic")
print("2 = Oromo")

choice = input("Enter 1 or 2: ")

if choice == "1":
    source = "amh_Ethi"
elif choice == "2":
    source = "gaz_Latn"   # Oromo (correct NLLB code)
else:
    print("Invalid choice")
    exit()

print("\nChoose target language:")
print("1 = English")
print("2 = Amharic")
print("3 = Oromo")

target_choice = input("Enter number: ")

if target_choice == "1":
    target = "eng_Latn"
elif target_choice == "2":
    target = "amh_Ethi"
elif target_choice == "3":
    target = "gaz_Latn"
else:
    print("Invalid choice")
    exit()

result = translate(user_text, source, target)

print("\nTranslation:")
print(result)