#!/usr/bin/env python3
"""
Test suite for Translation Engine
"""

import unittest
import sys
import os

# Add the backend directory to the path
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'backend'))

from translation_engine import TranslationEngine

class TestTranslationEngine(unittest.TestCase):
    def setUp(self):
        self.translation_engine = TranslationEngine()
    
    def test_supported_languages(self):
        """Test that supported languages are correctly identified"""
        self.assertTrue(self.translation_engine.is_supported('en'))
        self.assertTrue(self.translation_engine.is_supported('am'))
        self.assertTrue(self.translation_engine.is_supported('so'))
        self.assertFalse(self.translation_engine.is_supported('fr'))
    
    def test_translate_basic(self):
        """Test basic translation functionality"""
        result = self.translation_engine.translate('Hello', 'en', 'am')
        self.assertIsInstance(result, str)
        self.assertIn('Translated', result)
    
    def test_detect_language(self):
        """Test language detection"""
        result = self.translation_engine.detect_language('Hello world')
        self.assertEqual(result, 'en')
    
    def test_translate_empty_text(self):
        """Test translation with empty text"""
        result = self.translation_engine.translate('', 'en', 'am')
        self.assertIsInstance(result, str)
    
    def test_translate_same_language(self):
        """Test translation when source and target are same"""
        result = self.translation_engine.translate('Hello', 'en', 'en')
        self.assertIsInstance(result, str)

if __name__ == '__main__':
    unittest.main()
