#!/usr/bin/env python3
"""
Test suite for API endpoints
"""

import unittest
import json
import sys
import os

# Add the api directory to the path
sys.path.append(os.path.join(os.path.dirname(__file__), '..', 'api'))

try:
    from routes import app
except ImportError:
    # If routes.py has import issues, create a mock app
    from flask import Flask
    app = Flask(__name__)

class TestAPI(unittest.TestCase):
    def setUp(self):
        self.app = app.test_client()
        self.app.testing = True
    
    def test_health_endpoint(self):
        """Test the health check endpoint"""
        response = self.app.get('/api/health')
        self.assertEqual(response.status_code, 200)
        data = json.loads(response.data)
        self.assertIn('status', data)
    
    def test_translate_endpoint(self):
        """Test the translation endpoint"""
        data = {
            'text': 'Hello',
            'source_lang': 'en',
            'target_lang': 'am'
        }
        response = self.app.post('/api/translate',
                                 data=json.dumps(data),
                                 content_type='application/json')
        self.assertEqual(response.status_code, 200)
        response_data = json.loads(response.data)
        self.assertIn('translated_text', response_data)
    
    def test_translate_missing_data(self):
        """Test translation endpoint with missing data"""
        data = {'text': 'Hello'}  # Missing target_lang
        response = self.app.post('/api/translate',
                                 data=json.dumps(data),
                                 content_type='application/json')
        # Should handle missing data gracefully
        self.assertIn(response.status_code, [200, 400])
    
    def test_detect_language_endpoint(self):
        """Test language detection endpoint"""
        data = {'text': 'Hello world'}
        response = self.app.post('/api/detect-language',
                                 data=json.dumps(data),
                                 content_type='application/json')
        self.assertEqual(response.status_code, 200)
        response_data = json.loads(response.data)
        self.assertIn('detected_language', response_data)
    
    def test_medical_glossary_endpoint(self):
        """Test medical glossary endpoint"""
        response = self.app.get('/api/medical-glossary')
        self.assertEqual(response.status_code, 200)
        response_data = json.loads(response.data)
        self.assertIsInstance(response_data, (dict, list))
    
    def test_conversation_start_endpoint(self):
        """Test conversation start endpoint"""
        data = {
            'patient_language': 'am',
            'provider_language': 'en'
        }
        response = self.app.post('/api/conversation/start',
                                 data=json.dumps(data),
                                 content_type='application/json')
        self.assertEqual(response.status_code, 200)
        response_data = json.loads(response.data)
        self.assertIn('session_id', response_data)
    
    def test_invalid_endpoint(self):
        """Test invalid endpoint returns 404"""
        response = self.app.get('/api/invalid-endpoint')
        self.assertEqual(response.status_code, 404)

if __name__ == '__main__':
    unittest.main()
