"""
API Routes for Healthcare Translator
Defines all REST API endpoints
"""

from flask import Flask, request, jsonify
from controllers.translation_controller import TranslationController
from controllers.speech_controller import SpeechController

app = Flask(__name__)

# Initialize controllers
translation_controller = TranslationController()
speech_controller = SpeechController()

@app.route('/api/translate', methods=['POST'])
def translate_text():
    """
    Translate text between languages
    """
    data = request.get_json()
    return translation_controller.translate(data)

@app.route('/api/detect-language', methods=['POST'])
def detect_language():
    """
    Detect language of input text
    """
    data = request.get_json()
    return translation_controller.detect_language(data)

@app.route('/api/speech-to-text', methods=['POST'])
def speech_to_text():
    """
    Convert speech to text
    """
    return speech_controller.speech_to_text(request)

@app.route('/api/text-to-speech', methods=['POST'])
def text_to_speech():
    """
    Convert text to speech
    """
    data = request.get_json()
    return speech_controller.text_to_speech(data)

@app.route('/api/conversation/start', methods=['POST'])
def start_conversation():
    """
    Start a new conversation session
    """
    data = request.get_json()
    return translation_controller.start_conversation(data)

@app.route('/api/conversation/<session_id>/message', methods=['POST'])
def add_message(session_id):
    """
    Add message to conversation
    """
    data = request.get_json()
    return translation_controller.add_message(session_id, data)

@app.route('/api/conversation/<session_id>/history', methods=['GET'])
def get_conversation_history(session_id):
    """
    Get conversation history
    """
    return translation_controller.get_conversation_history(session_id)

@app.route('/api/medical-glossary', methods=['GET'])
def get_medical_glossary():
    """
    Get medical glossary
    """
    return translation_controller.get_medical_glossary()

@app.route('/api/health', methods=['GET'])
def health_check():
    """
    Health check endpoint
    """
    return jsonify({"status": "healthy", "service": "healthcare-translator-api"})

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
