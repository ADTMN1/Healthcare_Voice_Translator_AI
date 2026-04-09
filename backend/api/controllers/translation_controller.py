"""
Translation Controller
Handles translation-related API requests
"""

from fastapi import HTTPException
from pydantic import BaseModel
from backend.translation_engine import TranslationEngine
from backend.medical_glossary import MedicalGlossary
from backend.conversation_manager import ConversationManager

class TranslationRequest(BaseModel):
    text: str
    source_lang: str = 'auto'
    target_lang: str = 'en'

class TranslationController:
    def __init__(self):
        self.translation_engine = TranslationEngine()
        self.medical_glossary = MedicalGlossary()
        self.conversation_manager = ConversationManager()
    
    def translate(self, request: TranslationRequest):
        text = request.text
        source_lang = request.source_lang
        target_lang = request.target_lang
        
        if not text:
            raise HTTPException(status_code=400, detail="Text is required")
        
        if source_lang == 'auto':
            source_lang = self.translation_engine.detect_language(text)
        
        translated_text = self.translation_engine.translate(text, source_lang, target_lang)
        enhanced_text = self.medical_glossary.enhance_medical_terms(translated_text, target_lang)
        
        return {
            'translated_text': enhanced_text,
            'source_language': source_lang,
            'target_language': target_lang
        }