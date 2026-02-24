"""
Speech Controller
Handles speech-related API requests
"""

from flask import jsonify, request
from ..backend.speech_recognition import SpeechRecognizer
from ..backend.speech_synthesis import SpeechSynthesizer

class SpeechController:
    def __init__(self):
        self.speech_recognizer = SpeechRecognizer()
        self.speech_synthesizer = SpeechSynthesizer()
    
    def speech_to_text(self, request):
        if 'audio' not in request.files:
            return jsonify({'error': 'No audio file provided'}), 400
        
        audio_file = request.files['audio']
        if audio_file.filename == '':
            return jsonify({'error': 'No audio file selected'}), 400
        
        # Save temporary audio file
        temp_path = '/tmp/temp_audio.wav'
        audio_file.save(temp_path)
        
        # Recognize speech
        recognized_text = self.speech_recognizer.recognize_from_file(temp_path)
        detected_language = self.speech_recognizer.detect_language_from_speech(temp_path)
        
        return jsonify({
            'recognized_text': recognized_text,
            'detected_language': detected_language
        })
    
    def text_to_speech(self, data):
        text = data.get('text', '')
        language = data.get('language', 'en')
        
        if not text:
            return jsonify({'error': 'No text provided'}), 400
        
        # Generate speech
        audio_file_path = self.speech_synthesizer.text_to_speech(text, language)
        
        return jsonify({
            'audio_file_path': audio_file_path,
            'text': text,
            'language': language
        })
