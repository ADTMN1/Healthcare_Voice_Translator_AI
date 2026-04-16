# Dictionary-First Somali to Amharic Translation

## Overview
This system uses a **dictionary-first approach** for Somali to Amharic healthcare translation.

## How It Works

### Step 1: Speech Transcription
- **Whisper Somali model** transcribes audio to Somali text
- **Forced Somali language** to prevent English/Arabic output

### Step 2: Dictionary Check (NEW!)
- **First**: Check if speech matches dictionary terms exactly
- **If match found**: Use the dictionary term directly
- **If no match**: Use Whisper transcription with validation

### Step 3: Translation
- **NLLB model** translates Somali text to Amharic
- **Direct Somali to Amharic** (no English intermediate)

### Step 4: Audio Output
- **MMS TTS** generates Amharic speech from translated text

## Dictionary Structure

### Healthcare Terms (97 terms total)

#### Greetings & Basic
- `salaan calaykum` - greeting
- `sidee tahay` - how are you
- `mahadsanid` - thank you

#### Medical Professionals
- `dhakhtar` - doctor
- `nursar` - nurse
- `bukaan` - patient

#### Medical Conditions
- `xanuun` - pain
- `qandho` - fever
- `madax xanuun` - headache
- `sonkorta` - diabetes

#### Body Parts
- `madax` - head
- `dhaban` - chest
- `caloosho` - stomach
- `lug` - leg/foot

#### Emergency
- `naafadaa` - emergency
- `waqtigeey` - urgent
- `dhiig` - blood

## Examples

### Dictionary Match Found
```
Input: "salaan calaykum dhakhtar"
Result: "dhakhtar" (doctor)
```

### Multiple Terms Matched
```
Input: "waan leeyahay xanuun madax"
Result: "leeyahay xanuun madax" (I have pain head)
```

### Partial Match
```
Input: "qandho badan"
Result: "qandho" (fever)
```

### No Match (Fallback)
```
Input: "random somali words"
Result: Uses Whisper transcription with validation
```

## Benefits

1. **Fast Response**: Dictionary lookup is instant
2. **Accurate Terms**: Healthcare terms are precise
3. **Reliable**: No English intermediate confusion
4. **Fallback Safe**: Whisper handles unknown terms
5. **Healthcare Focused**: Only relevant medical terms

## Files

- `utils/somali_healthcare_dictionary.py` - Dictionary terms and functions
- `services/som_to_amh_translation.py` - Main translation service
- `test_dictionary_first.py` - Test script

## Usage

The system automatically:
1. Checks dictionary first for exact matches
2. Falls back to Whisper transcription if no match
3. Translates directly Somali to Amharic
4. Generates Amharic audio output

Perfect for healthcare environments where accuracy and speed are critical!
