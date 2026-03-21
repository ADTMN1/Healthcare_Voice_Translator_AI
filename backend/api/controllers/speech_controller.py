"""
Speech Controller
Handles speech-related logic
"""
from services.amh_to_som_translation import AmhToSomTranslationService

class SpeechController:
    def __init__(self):
        # Initialize the service once to keep it ready
        self.translation_service = AmhToSomTranslationService()

    def am_to_so_transilation(self, audio_path):
        # Pass the path received from the FastAPI route to the AI brain
        return self.translation_service.am_to_so_transilation(audio_path)