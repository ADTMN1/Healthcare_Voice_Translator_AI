import torch
import librosa
import scipy.io.wavfile
import gc  # Garbage Collector
import os
from transformers import (
    WhisperForConditionalGeneration, 
    WhisperProcessor, 
    AutoModelForSeq2SeqLM, 
    AutoTokenizer, 
    VitsModel
)

class AmhToSomTranslationService:
    def __init__(self):
        self.base_path = "/home/inku/Desktop/LanguageTransleter/Healthcare_Voice_Translator_AI/models/amharic_to_somali_models"
        print("Initializing AmhToSomTranslationService...")
        print(f"Models path: {self.base_path}")
    
    def am_to_so_transilation(self, audio_path):
        os.makedirs("temp", exist_ok=True)
        
        # --- STEP 1: STT (Whisper) ---
        # Fixed: consistently use local variable 'whisper_path'
        whisper_path = f"{self.base_path}/whisper_amharic"
        
        print("Loading Whisper Model...")
        processor = WhisperProcessor.from_pretrained(whisper_path, local_files_only=True)
        model = WhisperForConditionalGeneration.from_pretrained(
            whisper_path, 
            local_files_only=True,
            torch_dtype=torch.float32  # Native for CPU
        )
        
        audio, _ = librosa.load(audio_path, sr=16000)
        input_features = processor(audio, sampling_rate=16000, return_tensors="pt").input_features
        input_features = input_features.to(torch.float32)
        
        print("Transcribing Amharic Audio...")
        with torch.no_grad():
            # Fixed: Changed 'inputs' to 'input_features'
            ids = model.generate(input_features, language="am", task="transcribe")
        
        transcription = processor.batch_decode(ids, skip_special_tokens=True)[0]
        print(f"Amharic Transcription: {transcription}")
        # CLEAR RAM IMMEDIATELY
        del model, processor
        gc.collect() 

        # --- STEP 2: Translation (NLLB) ---
        nllb_path = f"{self.base_path}/nllb_somali_merged"
        print("Loading NLLB Translation Model...")
        tokenizer = AutoTokenizer.from_pretrained(nllb_path, local_files_only=True)
        model = AutoModelForSeq2SeqLM.from_pretrained(nllb_path, local_files_only=True)
        
        tokenizer.src_lang = "amh_Ethi"
        inputs_nllb = tokenizer(transcription, return_tensors="pt")
        
        print("Translating to Somali...")
        translated_tokens = model.generate(
            **inputs_nllb, 
            forced_bos_token_id=tokenizer.convert_tokens_to_ids("som_Latn")
        )
        somali_text = tokenizer.batch_decode(translated_tokens, skip_special_tokens=True)[0]

        del model, tokenizer
        gc.collect()

        # --- STEP 3: TTS (MMS) ---
        mms_path = f"{self.base_path}/mms_tts_som"
        print("Loading MMS TTS Model...")
        tokenizer = AutoTokenizer.from_pretrained(mms_path, local_files_only=True)
        model = VitsModel.from_pretrained(mms_path, local_files_only=True)
        
        inputs_tts = tokenizer(somali_text, return_tensors="pt")
        
        print("Generating Somali Speech...")
        with torch.no_grad():
            output_waveform = model(**inputs_tts).waveform
        
        output_file = "temp/somali_output.wav"
        scipy.io.wavfile.write(output_file, rate=model.config.sampling_rate, data=output_waveform.float().numpy().T)

        del model, tokenizer
        gc.collect()

        return {
            "amharic": transcription,
            "somali": somali_text,
            "audio_path": output_file
        }