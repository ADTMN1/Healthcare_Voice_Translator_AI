"""
Speech Controller
Handles speech-related logic
"""

from services.amh_to_som_translation import AmhToSomTranslationService


class SpeechController:

    def __init__(self):
        self.translation_service = AmhToSomTranslationService()

    def am_to_so_transilation(self):
        return self.translation_service.am_to_som_translate_brain()