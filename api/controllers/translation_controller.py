"""
Translation Controller
Handles translation-related API requests
"""

from flask import jsonify, request
from ..backend.translation_engine import TranslationEngine
from ..backend.medical_glossary import MedicalGlossary
from ..backend.conversation_manager import ConversationManager

class TranslationController:
    def __init__(self):
        self.translation_engine = TranslationEngine()
        self.medical_glossary = MedicalGlossary()
        self.conversation_manager = ConversationManager()
    
    def translate(self, data):
        text = data.get('text', '')
        source_lang = data.get('source_lang', 'auto')
        target_lang = data.get('target_lang', 'en')
        
        if source_lang == 'auto':
            source_lang = self.translation_engine.detect_language(text)
        
        translated_text = self.translation_engine.translate(text, source_lang, target_lang)
        enhanced_text = self.medical_glossary.enhance_medical_terms(translated_text, target_lang)
        
        return jsonify({
            'translated_text': enhanced_text,
            'source_language': source_lang,
            'target_language': target_lang
        })
