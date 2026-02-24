#!/usr/bin/env python3
"""
Test suite for Speech Recognition and Synthesis
"""

import unittest
import sys
import os

# Add the backend directory to the path
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'backend'))

from speech_recognition import SpeechRecognizer
from speech_synthesis import SpeechSynthesizer

class TestSpeechRecognition(unittest.TestCase):
    def setUp(self):
        self.speech_recognizer = SpeechRecognizer()
    
    def test_initialization(self):
        """Test that speech recognizer initializes correctly"""
        self.assertIsNotNone(self.speech_recognizer.recognizer)
        self.assertIsNotNone(self.speech_recognizer.microphone)
    
    def test_detect_language_from_speech(self):
        """Test language detection from speech"""
        # Mock test since we don't have actual audio files
        result = self.speech_recognizer.detect_language_from_speech('dummy_path.wav')
        self.assertEqual(result, 'en')
    
    def test_recognize_from_nonexistent_file(self):
        """Test speech recognition with non-existent file"""
        result = self.speech_recognizer.recognize_from_file('nonexistent.wav')
        self.assertIn('Error', result)

class TestSpeechSynthesis(unittest.TestCase):
    def setUp(self):
        self.speech_synthesizer = SpeechSynthesizer()
    
    def test_initialization(self):
        """Test that speech synthesizer initializes correctly"""
        self.assertIsNotNone(self.speech_synthesizer.engine)
    
    def test_text_to_speech_basic(self):
        """Test basic text-to-speech functionality"""
        result = self.speech_synthesizer.text_to_speech('Hello world', 'en')
        self.assertIsInstance(result, str)
        self.assertTrue(result.endswith('.mp3'))
    
    def test_text_to_speech_different_languages(self):
        """Test text-to-speech with different languages"""
        languages = ['en', 'am', 'so']
        for lang in languages:
            result = self.speech_synthesizer.text_to_speech('Test', lang)
            self.assertIsInstance(result, str)
    
    def test_get_available_voices(self):
        """Test getting available voices"""
        voices = self.speech_synthesizer.get_available_voices()
        self.assertIsInstance(voices, list)
        if voices:  # If voices are available
            self.assertEqual(len(voices[0]), 3)  # (id, name, languages)

if __name__ == '__main__':
    unittest.main()
