#!/usr/bin/env python3
"""
Test Somali Speech-to-Text with different approaches
"""
import sys
import os
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from services.som_to_amh_translation import SomToAmhTranslationService
import torch
import librosa
from transformers import WhisperProcessor, WhisperForConditionalGeneration

def test_whisper_directly():
    """Test Whisper with different language settings"""
    print("=== Testing Whisper Directly ===")
    
    # Load the model
    whisper_path = "/home/nati/Downloads/Healthcare_Voice_Translator_AI-89c59e85d17874c951e6baea93d552f43e29b1da/models/somali_to_amharic_models/whisper_somali"
    
    processor = WhisperProcessor.from_pretrained(whisper_path, local_files_only=True)
    model = WhisperForConditionalGeneration.from_pretrained(whisper_path, local_files_only=True)
    
    # Test with dummy audio (1 second of silence)
    sample_rate = 16000
    duration = 1.0
    audio = torch.zeros(int(sample_rate * duration))
    
    input_features = processor(audio, sampling_rate=16000, return_tensors="pt").input_features
    
    print("\n1. Testing with forced Somali (so):")
    try:
        with torch.no_grad():
            predicted_ids = model.generate(input_features, language="so", task="transcribe")
        transcription = processor.batch_decode(predicted_ids, skip_special_tokens=True)[0]
        print(f"   Result: '{transcription}'")
    except Exception as e:
        print(f"   Error: {e}")
    
    print("\n2. Testing with no forced language:")
    try:
        with torch.no_grad():
            predicted_ids = model.generate(input_features, task="transcribe")
        transcription = processor.batch_decode(predicted_ids, skip_special_tokens=True)[0]
        print(f"   Result: '{transcription}'")
    except Exception as e:
        print(f"   Error: {e}")
    
    print("\n3. Testing with English (en):")
    try:
        with torch.no_grad():
            predicted_ids = model.generate(input_features, language="en", task="transcribe")
        transcription = processor.batch_decode(predicted_ids, skip_special_tokens=True)[0]
        print(f"   Result: '{transcription}'")
    except Exception as e:
        print(f"   Error: {e}")

def test_translation_service():
    """Test the full service with a dummy audio file"""
    print("\n=== Testing Full Translation Service ===")
    
    # Create a dummy audio file
    import scipy.io.wavfile
    import numpy as np
    
    sample_rate = 16000
    duration = 2.0
    frequency = 440  # A4 note
    
    t = np.linspace(0, duration, int(sample_rate * duration), False)
    audio = np.sin(frequency * t * 2 * np.pi) * 0.3  # Sine wave
    
    # Save as WAV file
    dummy_file = "temp/test_somali.wav"
    os.makedirs("temp", exist_ok=True)
    scipy.io.wavfile.write(dummy_file, sample_rate, (audio * 32767).astype(np.int16))
    
    print(f"Created dummy audio file: {dummy_file}")
    
    # Test the service
    try:
        service = SomToAmhTranslationService()
        result = service.som_to_am_translation(dummy_file)
        
        print("\nTranslation Results:")
        print(f"  Somali: {result.get('somali', 'N/A')}")
        print(f"  Amharic: {result.get('amharic', 'N/A')}")
        print(f"  Audio file: {result.get('audio_path', 'N/A')}")
        
    except Exception as e:
        print(f"Service Error: {e}")
        import traceback
        traceback.print_exc()

if __name__ == "__main__":
    print("Testing Somali Translation System...")
    print("=" * 50)
    
    test_whisper_directly()
    test_translation_service()
    
    print("\n" + "=" * 50)
    print("Test completed!")
