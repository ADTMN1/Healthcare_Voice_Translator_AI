#!/usr/bin/env python3
"""
Healthcare Translator Main Application
Entry point for the translation system
"""
#!/usr/bin/env python3
"""
Healthcare Translator Main Application
"""

from fastapi import FastAPI
from fastapi import FastAPI
from backend.api import routes
app = FastAPI(
    title="Healthcare Translator API",
    version="1.0.0"
)

app.include_router(routes.router)

# from translation_engine import TranslationEngine
# from speech_recognition import SpeechRecognizer
# from speech_synthesis import SpeechSynthesizer
# from conversation_manager import ConversationManager
# from medical_glossary import MedicalGlossary

# app = FastAPI()
# # Initialize components
# translation_engine = TranslationEngine()
# speech_recognizer = SpeechRecognizer()
# speech_synthesizer = SpeechSynthesizer()
# conversation_manager = ConversationManager()
# medical_glossary = MedicalGlossary()
