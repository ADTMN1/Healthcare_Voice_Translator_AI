"""
Speech Controller
Handles speech-related logic
"""
from backend.services.amh_to_som_translation import AmhToSomTranslationService
from backend.services.som_to_amh_translation import SomToAmhTranslationService

class SpeechController:
    def __init__(self):
        # Don't initialize the service here - do it lazily
        self.amh_to_som_service = None
        self.som_to_amh_service = None

    def _get_amh_to_som_service(self):
        if self.amh_to_som_service is None:
            self.amh_to_som_service = AmhToSomTranslationService()
        return self.amh_to_som_service

    def _get_som_to_amh_service(self):
        if self.som_to_amh_service is None:
            self.som_to_amh_service = SomToAmhTranslationService()
        return self.som_to_amh_service

    def am_to_so_transilation(self, audio_path):
        # Amharic to Somali translation
        service = self._get_amh_to_som_service()
        return service.am_to_so_transilation(audio_path)

    def som_to_amh_translation(self, audio_path):
        # Somali to Amharic translation
        service = self._get_som_to_amh_service()
        return service.som_to_amh_translation(audio_path)