#!/usr/bin/env python3
"""
Healthcare Translator Main Application
Entry point for the translation system
"""
import sys
import os
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from api import routes

app = FastAPI(
    title="Healthcare Translator API",
    version="1.0.0"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://127.0.0.1:3000"],
    allow_credentials=True,
    allow_methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"],
    allow_headers=["*"],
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
