"""
Speech Recognition Module
Converts speech to text
"""

import speech_recognition as sr

class SpeechRecognizer:
    def __init__(self):
        self.recognizer = sr.Recognizer()
        self.microphone = sr.Microphone()
        
    def recognize_from_file(self, audio_file_path):
        """
        Recognize speech from audio file
        
        Args:
            audio_file_path (str): Path to audio file
            
        Returns:
            str: Recognized text
        """
        try:
            with sr.AudioFile(audio_file_path) as source:
                audio = self.recognizer.record(source)
                text = self.recognizer.recognize_google(audio)
                return text
        except sr.UnknownValueError:
            return "Could not understand audio"
        except sr.RequestError as e:
            return f"Error with speech recognition: {e}"
    
    def recognize_from_microphone(self):
        """
        Recognize speech from microphone input
        
        Returns:
            str: Recognized text
        """
        try:
            with self.microphone as source:
                self.recognizer.adjust_for_ambient_noise(source)
                audio = self.recognizer.listen(source)
                text = self.recognizer.recognize_google(audio)
                return text
        except sr.UnknownValueError:
            return "Could not understand audio"
        except sr.RequestError as e:
            return f"Error with speech recognition: {e}"
    
    def detect_language_from_speech(self, audio_file_path):
        """
        Detect language from speech audio
        
        Args:
            audio_file_path (str): Path to audio file
            
        Returns:
            str: Detected language code
        """
        # Placeholder for language detection from speech
        return 'en'  # Default to English for now
