#!/usr/bin/env python3
"""
Healthcare Translator Main Application
Entry point for the translation system
"""

from flask import Flask
from translation_engine import TranslationEngine
from speech_recognition import SpeechRecognizer
from speech_synthesis import SpeechSynthesizer
from conversation_manager import ConversationManager
from medical_glossary import MedicalGlossary

app = Flask(__name__)

# Initialize components
translation_engine = TranslationEngine()
speech_recognizer = SpeechRecognizer()
speech_synthesizer = SpeechSynthesizer()
conversation_manager = ConversationManager()
medical_glossary = MedicalGlossary()

@app.route('/')
def home():
    return "Healthcare Translator API"

@app.route('/health')
def health_check():
    return {"status": "healthy"}

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
