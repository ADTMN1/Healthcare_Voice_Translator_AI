import sys
import os
import time

# Add project root (the parent of 'backend') to Python path
project_root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.append(project_root)

# Now imports will work
# from backend.services.amh_to_som_translation import AmhToSomTranslationService
from ..services.amh_to_som_translation import AmhToSomTranslationService
def test_pipeline():
    # 1. Initialize the service
    print("🕒 Loading Service (This may take a moment on CPU)...")
    service = AmhToSomTranslationService()
    
    # 2. Path to audio file relative to this test file
    audio_test_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sond_test.mp3")    
    if not os.path.exists(audio_test_path):
        print(f"❌ Error: Please put an audio file at {audio_test_path}")
        return

    print(f"🚀 Processing Audio: {audio_test_path}")
    start_time = time.time()

    try:
        # 3. Run the pipeline
        result = service.am_to_so_transilation(audio_test_path)
        
        end_time = time.time()
        duration = end_time - start_time

        # 4. Print results
        print("\n✅ --- TEST COMPLETED ---")
        print(f"⏱️  Time taken: {duration:.2f} seconds")
        print(f"🇪🇹 Amharic Transcription: {result.get('amharic')}")
        print(f"🇸🇴 Somali Translation: {result.get('somali')}")
        print(f"🔊 Output Sound Saved at: {result.get('audio_path')}")

    except Exception as e:
        print(f"💥 Pipeline Failed: {e}")

if __name__ == "__main__":
    test_pipeline()