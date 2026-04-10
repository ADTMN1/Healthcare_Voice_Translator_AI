#!/usr/bin/env python3
"""
Integration tests for the Healthcare Translator system
"""

import unittest
import sys
import os

# Add the backend directory to the path
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'backend'))

from translation_engine import TranslationEngine
from medical_glossary import MedicalGlossary
from conversation_manager import ConversationManager

class TestIntegration(unittest.TestCase):
    def setUp(self):
        self.translation_engine = TranslationEngine()
        self.medical_glossary = MedicalGlossary()
        self.conversation_manager = ConversationManager()
    
    def test_translation_with_medical_terms(self):
        """Test translation enhanced with medical terminology"""
        text = "The patient has high blood pressure"
        translated = self.translation_engine.translate(text, 'en', 'am')
        enhanced = self.medical_glossary.enhance_medical_terms(translated, 'am')
        
        self.assertIsInstance(enhanced, str)
        self.assertNotEqual(enhanced, translated)
    
    def test_conversation_flow(self):
        """Test complete conversation flow"""
        # Start conversation
        session = self.conversation_manager.start_conversation(
            'test_session',
            {'patient': 'am', 'provider': 'en'}
        )
        
        self.assertIsNotNone(session)
        self.assertEqual(session['session_id'], 'test_session')
        
        # Add messages
        message1 = self.conversation_manager.add_message(
            'patient', 'ስሜት አለህ', 'am', 'How are you feeling?'
        )
        
        message2 = self.conversation_manager.add_message(
            'provider', 'I have a headache', 'en', 'ራሴ ይዛል'
        )
        
        # Get conversation history
        history = self.conversation_manager.get_conversation_history()
        
        self.assertEqual(len(history), 2)
        self.assertEqual(history[0]['sender'], 'patient')
        self.assertEqual(history[1]['sender'], 'provider')
        
        # End conversation
        summary = self.conversation_manager.end_conversation()
        
        self.assertIsNotNone(summary)
        self.assertEqual(summary['total_messages'], 2)
    
    def test_medical_term_detection(self):
        """Test medical term detection and enhancement"""
        medical_terms = ['blood pressure', 'diabetes', 'fever', 'medicine']
        
        for term in medical_terms:
            self.assertTrue(self.medical_glossary.is_medical_term(term))
            
            # Test translation enhancement
            enhanced = self.medical_glossary.enhance_medical_terms(
                f"Patient has {term}", 'am'
            )
            self.assertIsInstance(enhanced, str)
    
    def test_language_support_consistency(self):
        """Test that all components support the same languages"""
        supported_languages = ['en', 'am', 'so']
        
        # Check translation engine
        for lang in supported_languages:
            self.assertTrue(self.translation_engine.is_supported(lang))
        
        # Test medical glossary with different languages
        test_term = 'medicine'
        for lang in supported_languages:
            result = self.medical_glossary.get_medical_term(test_term, lang)
            self.assertIsInstance(result, str)
    
    def test_end_to_end_workflow(self):
        """Test complete end-to-end workflow"""
        # 1. Start conversation
        session = self.conversation_manager.start_conversation(
            'integration_test',
            {'patient': 'am', 'provider': 'en'}
        )
        
        # 2. Patient speaks (simulated)
        patient_message = "ራሴ ይዛል"
        translated_to_en = self.translation_engine.translate(
            patient_message, 'am', 'en'
        )
        enhanced_medical = self.medical_glossary.enhance_medical_terms(
            translated_to_en, 'en'
        )
        
        # 3. Add to conversation
        self.conversation_manager.add_message(
            'patient', patient_message, 'am', enhanced_medical
        )
        
        # 4. Provider responds
        provider_response = "Take this medicine for your headache"
        translated_to_am = self.translation_engine.translate(
            provider_response, 'en', 'am'
        )
        enhanced_am = self.medical_glossary.enhance_medical_terms(
            translated_to_am, 'am'
        )
        
        # 5. Add to conversation
        self.conversation_manager.add_message(
            'provider', provider_response, 'en', enhanced_am
        )
        
        # 6. Verify complete conversation
        history = self.conversation_manager.get_conversation_history()
        self.assertEqual(len(history), 2)
        
        # Verify both directions of translation
        self.assertEqual(history[0]['sender'], 'patient')
        self.assertEqual(history[1]['sender'], 'provider')
        
        # Verify medical enhancement occurred
        self.assertIsInstance(history[0]['translated_message'], str)
        self.assertIsInstance(history[1]['translated_message'], str)

if __name__ == '__main__':
    unittest.main()
