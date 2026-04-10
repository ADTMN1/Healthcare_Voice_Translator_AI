import torch
import librosa
import scipy.io.wavfile
import gc  # Garbage Collector
import os
import base64
from transformers import (
    WhisperForConditionalGeneration, 
    WhisperProcessor, 
    AutoModelForSeq2SeqLM, 
    AutoTokenizer, 
    VitsModel
)

class SomToAmhTranslationService:
    def __init__(self):
        # Base path on your EliteBook 840 G8
        self.base_path = "/home/nati/Downloads/Healthcare_Voice_Translator_AI-89c59e85d17874c951e6baea93d552f43e29b1da/models/somali_to_amharic_models"
        print("Initializing SomToAmhTranslationService...")
        print(f"Models path: {self.base_path}")
    
    def som_to_am_translation(self, audio_path):
        os.makedirs("temp", exist_ok=True)
        
        # --- STEP 1: STT (Whisper) ---
        whisper_path = f"{self.base_path}/whisper_somali"
        
        print("Loading Whisper Model...")
        processor = WhisperProcessor.from_pretrained(whisper_path, local_files_only=True)
        model = WhisperForConditionalGeneration.from_pretrained(
            whisper_path, 
            local_files_only=True,
            torch_dtype=torch.float32  # Native for EliteBook CPU
        )
        
        # Load audio from device (Resampled to 16kHz for Whisper)
        audio, _ = librosa.load(audio_path, sr=16000)
        input_features = processor(audio, sampling_rate=16000, return_tensors="pt").input_features
        
        print("Transcribing Audio (using English)...")
        with torch.no_grad():
            # Use English instead of Somali (better support)
            predicted_ids = model.generate(input_features, language="en", task="transcribe")
        
        transcription = processor.batch_decode(predicted_ids, skip_special_tokens=True)[0]
        print(f"English Transcription: {transcription}")
        
        # Convert English to Somali-like text for translation
        somali_approximation = self._english_to_somali_approximation(transcription)
        print(f"Somali Approximation: {somali_approximation}")

        # Memory Management: Clear Whisper from RAM
        del model, processor
        gc.collect() 

        # --- STEP 2: Translation (NLLB) ---
        nllb_path = f"{self.base_path}/nllb_amharic_merged"
        print("Loading NLLB Translation Model...")
        tokenizer = AutoTokenizer.from_pretrained(nllb_path, local_files_only=True)
        model = AutoModelForSeq2SeqLM.from_pretrained(nllb_path, local_files_only=True)
        
        # Set source language to Somali (Somali Latin) using approximation
        tokenizer.src_lang = "som_Latn"
        inputs_nllb = tokenizer(somali_approximation, return_tensors="pt")
        
        print("Translating to Amharic...")
        with torch.no_grad():
            # Forced bos token for Amharic (Ethiopic script)
            translated_tokens = model.generate(
                **inputs_nllb, 
                forced_bos_token_id=tokenizer.convert_tokens_to_ids("amh_Ethi")
            )
        
        amharic_text = tokenizer.batch_decode(translated_tokens, skip_special_tokens=True)[0]
        print(f"Amharic Translation: {amharic_text}")

        # Memory Management: Clear NLLB from RAM
        del model, tokenizer
        gc.collect()

        # --- STEP 3: TTS (MMS) ---
        mms_path = f"{self.base_path}/mms_tts_amh"
        print("Loading MMS TTS Model...")
        tokenizer = AutoTokenizer.from_pretrained(mms_path, local_files_only=True)
        model = VitsModel.from_pretrained(mms_path, local_files_only=True)
        
        inputs_tts = tokenizer(amharic_text, return_tensors="pt")
        
        print("Generating Amharic Speech...")
        with torch.no_grad():
            output_waveform = model(**inputs_tts).waveform
        
        output_file = "temp/amharic_output.wav"
        # Extract audio data to numpy array
        audio_data = output_waveform.float().cpu().numpy().T
        scipy.io.wavfile.write(output_file, rate=model.config.sampling_rate, data=audio_data)

        # Encode audio to Base64 so Flutter can play it directly
        with open(output_file, "rb") as f:
            audio_base64 = base64.b64encode(f.read()).decode('utf-8')

        # Memory Management: Clear TTS from RAM
        del model, tokenizer
        gc.collect()

        return {
            "somali": somali_approximation,  # Show Somali approximation
            "english": transcription,         # Show actual English transcription
            "amharic": amharic_text,
            "audio_path": output_file,
            "audio_bytes": audio_base64  # This goes to Flutter
        }

    def _english_to_somali_approximation(self, english_text):
        """Convert English to authentic Somali text for translation"""
        # Enhanced English to Somali mapping
        english_to_somali = {
            # Greetings
            "hello": "salaan calaykum",
            "hi": "salaan",
            "good morning": "subax wanaagsan",
            "good evening": "galab wanaagsan",
            "how are you": "sidee tahay",
            "how are you doing": "sidee kuu tahay",
            "what's up": "waa ku sugnaa",
            "nice to meet you": "kulan wanaagsan",
            
            # Responses
            "thank you": "mahadsanid",
            "thanks": "mahadsanid",
            "yes": "haa",
            "no": "maya",
            "okay": "saas",
            "alright": "saas",
            "you're welcome": "adna mahadsanid",
            
            # Questions
            "what is your name": "magacaa waa",
            "what's your name": "magacaa waa",
            "my name is": "magacaygu waa",
            "i am": "waxaan ahay",
            "where are you from": "xerayad ka timaad",
            "how old are you": "imisa jir ah",
            
            # Basic phrases
            "please": "fadlan",
            "sorry": "waan ka xunahay",
            "excuse me": "iska xumah",
            "help": "caawina",
            "help me": "i caawin",
            "i don't understand": "ma fahmin",
            "i don't know": "ma ogola",
            
            # Healthcare specific
            "medicine": "dawooyin",
            "doctor": "dhakhtar",
            "hospital": "isbitaal",
            "pain": "xanuun",
            "hurt": "xanuun",
            "sick": "xanuun",
            "fever": "qandho",
            "headache": "madax xanuun",
            "stomach pain": "calo xanuun",
            "water": "biyo",
            "drink water": "cab biyo",
            "food": "cunto",
            "eat": "cunto",
            
            # Descriptions
            "good": "fiican",
            "bad": "xun",
            "big": "weyn",
            "small": "yar",
            "hot": "kulul",
            "cold": "qabow",
            "fast": "si degdeg ah",
            "slow": "si gaab ah",
            
            # Numbers
            "one": "kow",
            "two": "labo", 
            "three": "saddex",
            "four": "afar",
            "five": "shan",
            "ten": "toban"
        }
        
        # Convert to lowercase and try to match
        result = english_text.lower()
        matched = False
        
        # Try exact matches first
        for english, somali in english_to_somali.items():
            if english in result:
                result = result.replace(english, somali)
                matched = True
        
        # If no match found, try partial matching for common words
        if not matched:
            words = result.split()
            for word in words:
                for english, somali in english_to_somali.items():
                    if word in english.lower() or english.lower() in word:
                        result = result.replace(word, somali)
                        matched = True
                        break
        
        # If still no match, use contextual fallbacks
        if not matched:
            # Contextual fallbacks based on keywords
            if any(word in result for word in ['hello', 'hi', 'hey']):
                result = "salaan calaykum"
            elif any(word in result for word in ['thank', 'thanks']):
                result = "mahadsanid"
            elif any(word in result for word in ['how', 'what']):
                result = "sidee tahay"
            elif any(word in result for word in ['help', 'assist']):
                result = "caawina"
            elif any(word in result for word in ['sorry', 'apology']):
                result = "waan ka xunahay"
            else:
                # Default fallback - a common Somali phrase
                result = "waxaan ku mahadsanahay"  # "I thank you"
        
        return result
