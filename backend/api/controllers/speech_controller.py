"""
Speech Controller
Handles speech-related logic
"""
import sys
import os
sys.path.append(os.path.join(os.path.dirname(__file__), '..', '..'))
from services.amh_to_som_translation import AmhToSomTranslationService
from services.som_to_amh_translation import SomToAmhTranslationService

class SpeechController:
    def __init__(self):
        # Initialize both services to keep them ready
        self.amh_to_som_service = AmhToSomTranslationService()
        self.som_to_amh_service = SomToAmhTranslationService()

    def am_to_so_transilation(self, audio_path):
        # Pass the path received from the FastAPI route to the AI brain
        return self.amh_to_som_service.am_to_so_transilation(audio_path)
    
    def som_to_am_translation(self, audio_path):
        # Pass the path received from the FastAPI route to the AI brain
        return self.som_to_amh_service.som_to_am_translation(audio_path)