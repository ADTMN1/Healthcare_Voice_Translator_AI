"""
Speech Synthesis Module
Converts text to speech
"""

import pyttsx3
import os

class SpeechSynthesizer:
    def __init__(self):
        self.engine = pyttsx3.init()
        self.output_dir = '../temp/audio/'
        
        # Create output directory if it doesn't exist
        os.makedirs(self.output_dir, exist_ok=True)
        
    def text_to_speech(self, text, language='en', output_file=None):
        """
        Convert text to speech
        
        Args:
            text (str): Text to convert
            language (str): Target language code
            output_file (str): Output file path (optional)
            
        Returns:
            str: Path to generated audio file
        """
        if output_file is None:
            output_file = os.path.join(self.output_dir, 'output.mp3')
        
        # Set voice properties based on language
        self._set_voice_for_language(language)
        
        # Save speech to file
        self.engine.save_to_file(text, output_file)
        self.engine.runAndWait()
        
        return output_file
    
    def _set_voice_for_language(self, language):
        """
        Set appropriate voice for the given language
        
        Args:
            language (str): Language code
        """
        voices = self.engine.getProperty('voices')
        
        # Select voice based on language
        if language == 'am':
            # Try to find Amharic voice
            for voice in voices:
                if 'amharic' in voice.name.lower() or 'ethiopian' in voice.name.lower():
                    self.engine.setProperty('voice', voice.id)
                    break
        elif language == 'om':
            # Try to find Oromo voice
            for voice in voices:
                if 'oromo' in voice.name.lower():
                    self.engine.setProperty('voice', voice.id)
                    break
        else:
            # Default to English
            for voice in voices:
                if 'english' in voice.name.lower():
                    self.engine.setProperty('voice', voice.id)
                    break
    
    def get_available_voices(self):
        """
        Get list of available voices
        
        Returns:
            list: Available voice information
        """
        voices = self.engine.getProperty('voices')
        return [(voice.id, voice.name, voice.languages) for voice in voices]
