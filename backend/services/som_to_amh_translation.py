import torch
import librosa
import scipy.io.wavfile
import gc  # Garbage Collector
import os
import base64
import sys
sys.path.append(os.path.dirname(os.path.dirname(os.path.dirname(__file__))))
from backend.medical_glossary import MedicalGlossary
from transformers import (
    WhisperForConditionalGeneration, 
    WhisperProcessor, 
    AutoModelForSeq2SeqLM, 
    AutoTokenizer, 
    VitsModel
)

class SomToAmhTranslationService:
    def __init__(self):
        # Base path for models
        self.base_path = os.getenv('MODEL_PATH_SOM', './models/somali_to_amharic_models')
        # Initialize medical glossary for enhanced translations
        self.medical_glossary = MedicalGlossary()
        print("Initializing SomToAmhTranslationService...")
        print(f"Models path: {self.base_path}")
        print("Medical glossary loaded for enhanced translations")
    
    def som_to_amh_translation(self, audio_path):
        os.makedirs("temp", exist_ok=True)
        
        # --- STEP 1: STT (Whisper) - Somali Speech Recognition ---
        whisper_path = f"{self.base_path}/whisper_somali"
        
        print("Loading Whisper Model for Somali...")
        processor = WhisperProcessor.from_pretrained(whisper_path, local_files_only=True)
        model = WhisperForConditionalGeneration.from_pretrained(
            whisper_path, 
            local_files_only=True,
            torch_dtype=torch.float32  # Native for EliteBook CPU
        )
        
        # Load audio from phone (Resampled to 16kHz for Whisper)
        audio, _ = librosa.load(audio_path, sr=16000)
        input_features = processor(audio, sampling_rate=16000, return_tensors="pt").input_features
        
        print("Transcribing Somali Audio...")
        with torch.no_grad():
            # Set language to Somali - should default to Latin script
            predicted_ids = model.generate(
                input_features, 
                language="so", 
                task="transcribe"
            )
        
        transcription = processor.batch_decode(predicted_ids, skip_special_tokens=True)[0]
        print(f"Somali Transcription: {transcription}")

        # Memory Management: Clear Whisper from RAM
        del model, processor
        gc.collect() 

        # --- STEP 2: Translation (NLLB) - Somali to Amharic ---
        nllb_path = f"{self.base_path}/nllb_amharic_merged"
        print("Loading NLLB Translation Model...")
        tokenizer = AutoTokenizer.from_pretrained(nllb_path, local_files_only=True)
        model = AutoModelForSeq2SeqLM.from_pretrained(nllb_path, local_files_only=True)
        
        # Set source language to Somali (Latin script)
        tokenizer.src_lang = "som_Latn"
        inputs_nllb = tokenizer(transcription, return_tensors="pt")
        
        print("Translating to Amharic...")
        with torch.no_grad():
            # Forced bos token for Amharic (Ethiopic script)
            translated_tokens = model.generate(
                **inputs_nllb, 
                forced_bos_token_id=tokenizer.convert_tokens_to_ids("amh_Ethi")
            )
        
        amharic_text = tokenizer.batch_decode(translated_tokens, skip_special_tokens=True)[0]
        print(f"Amharic Translation (before enhancement): {amharic_text}")
        
        # --- STEP 2.5: Medical Glossary Enhancement ---
        enhanced_amharic_text = self.medical_glossary.enhance_medical_terms(amharic_text, 'am')
        if enhanced_amharic_text != amharic_text:
            print(f"Amharic Translation (enhanced): {enhanced_amharic_text}")
            print("Medical terms were enhanced!")
        else:
            print("No medical terms found for enhancement")
        
        # Use enhanced text for TTS
        final_amharic_text = enhanced_amharic_text

        # Memory Management: Clear NLLB from RAM
        del model, tokenizer
        gc.collect()

        # --- STEP 3: TTS (MMS) - Amharic Text-to-Speech ---
        mms_path = f"{self.base_path}/mms_tts_amh"
        print("Loading MMS TTS Model for Amharic...")
        tokenizer = AutoTokenizer.from_pretrained(mms_path, local_files_only=True)
        model = VitsModel.from_pretrained(mms_path, local_files_only=True)
        
        inputs_tts = tokenizer(final_amharic_text, return_tensors="pt")
        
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
            "somali": transcription,
            "amharic": amharic_text,
            "amharic_enhanced": final_amharic_text,
            "medical_enhanced": enhanced_amharic_text != amharic_text,
            "audio_path": output_file,
            "audio_bytes": audio_base64  # This goes to Flutter
        }
