# Healthcare Translator 🏥

A multilingual healthcare translation system that enables seamless communication between healthcare providers and patients who speak different languages, with support for English, Amharic, and Afan Oromo.

## Features

- **Multi-language Translation**: Support for English, Amharic, and Afan Oromo languages
- **Speech Recognition**: Convert speech to text in real-time
- **Text-to-Speech**: Generate natural-sounding speech from translated text
- **Medical Terminology**: Enhanced translation with accurate medical terminology
- **Two-way Conversation**: Support for continuous dialogue between patients and providers
- **Mobile Application**: Flutter-based cross-platform mobile app
- **Web Dashboard**: Admin interface for monitoring and analytics
- **REST API**: Comprehensive API for integration with other systems

## Quick Start

### Prerequisites

- Python 3.8 or higher
- pip (Python package manager)
- Flutter (for mobile app development)
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd healthcare-translator
   ```

2. **Set up the environment**
   ```bash
   chmod +x scripts/setup_environment.sh
   ./scripts/setup_environment.sh
   ```

3. **Activate the virtual environment**
   ```bash
   source venv/bin/activate
   ```

4. **Download language models**
   ```bash
   chmod +x scripts/download_models.sh
   ./scripts/download_models.sh
   ```

5. **Start the system**
   ```bash
   chmod +x scripts/run_project.sh
   ./scripts/run_project.sh
   ```

### Access Points

- **Backend API**: http://localhost:5000
- **Web Dashboard**: http://localhost:8080
- **Health Check**: http://localhost:5000/api/health

## Project Structure

```
healthcare-translator/
├── 📁 docs/                         # Project documents
│     ├── requirements.md
│     ├── system_design.md
│     └── user_manual.md
│
├── 📁 data/                         # Language & medical datasets
│     ├── raw/                       # Original data files
│     └── processed/                 # Cleaned datasets
│
├── 📁 models/                       # AI models
│     ├── translation_model/
│     ├── speech_to_text_model/
│     └── text_to_speech_model/
│
├── 📁 backend/                      # Core system logic (Python)
│     ├── app.py                     # Main Flask application
│     ├── translation_engine.py      # Text translation logic
│     ├── speech_recognition.py      # Speech → text
│     ├── speech_synthesis.py        # Text → speech
│     ├── conversation_manager.py    # Two-way communication
│     └── medical_glossary.py        # Medical terminology
│
├── 📁 api/                          # REST API layer
│     ├── routes.py                  # API endpoints
│     └── controllers/               # Request handlers
│
├── 📁 mobile_app/                   # Flutter mobile application
│     ├── flutter_code/              # Flutter source code
│     │   ├── main.dart
│     │   ├── screens/
│     │   └── services/
│     ├── android/                   # Android build files
│     └── ios/                       # iOS build files
│
├── 📁 web_dashboard/                # Admin interface
│     ├── index.html
│     ├── styles.css
│     └── dashboard.js
│
├── 📁 tests/                        # Test suites
│     ├── test_translation.py
│     ├── test_speech.py
│     ├── test_api.py
│     └── test_integration.py
│
├── 📁 configs/                      # Configuration files
│     ├── config.yaml
│     └── environment.env
│
├── 📁 scripts/                      # Automation scripts
│     ├── setup_environment.sh
│     ├── download_models.sh
│     └── run_project.sh
│
├── 📄 README.md                     # This file
├── 📄 requirements.txt              # Python dependencies
└── 📄 LICENSE                       # License file
```

## API Endpoints

### Translation
- `POST /api/translate` - Translate text between languages
- `POST /api/detect-language` - Detect language of input text

### Speech
- `POST /api/speech-to-text` - Convert speech to text
- `POST /api/text-to-speech` - Convert text to speech

### Conversation
- `POST /api/conversation/start` - Start new conversation session
- `POST /api/conversation/{session_id}/message` - Add message to conversation
- `GET /api/conversation/{session_id}/history` - Get conversation history

### Medical
- `GET /api/medical-glossary` - Get medical terminology glossary

### System
- `GET /api/health` - Health check endpoint

## Usage Examples

### Text Translation

```python
import requests

# Translate English to Amharic
response = requests.post('http://localhost:5000/api/translate', json={
    'text': 'How are you feeling?',
    'source_lang': 'en',
    'target_lang': 'am'
})

result = response.json()
print(result['translated_text'])  # Output: ስሜት አለህ?
```

### Speech Recognition

```python
import requests

# Convert audio file to text
with open('audio.wav', 'rb') as f:
    files = {'audio': f}
    response = requests.post('http://localhost:5000/api/speech-to-text', files=files)

result = response.json()
print(result['recognized_text'])
```

### Conversation Mode

```python
import requests

# Start conversation
session = requests.post('http://localhost:5000/api/conversation/start', json={
    'patient_language': 'am',
    'provider_language': 'en'
}).json()

# Add message
response = requests.post(f"http://localhost:5000/api/conversation/{session['session_id']}/message", json={
    'message': 'ራሴ ይዛል',
    'sender': 'patient'
})

result = response.json()
print(result['translated_message'])  # Output: I have a headache
```

## Mobile Application

### Requirements

- Flutter SDK 2.0 or higher
- Android Studio / Xcode
- Physical device or emulator

### Running the Mobile App

1. Navigate to the Flutter directory:
   ```bash
   cd mobile_app/flutter_code
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Features

- **Home Screen**: Text translation with language selection
- **Conversation Mode**: Real-time two-way conversation
- **Voice Input/Output**: Speech recognition and synthesis
- **Settings**: Language preferences and speech settings

## Testing

Run the test suite:

```bash
# Run all tests
python -m pytest tests/ -v

# Run specific test file
python -m pytest tests/test_translation.py -v

# Run with coverage
python -m pytest tests/ --cov=backend --cov-report=html
```

## Configuration

### Environment Variables

Copy the environment file and customize:

```bash
cp configs/environment.env .env
```

Key configuration options:

- `API_HOST`: Backend server host (default: 0.0.0.0)
- `API_PORT`: Backend server port (default: 5000)
- `TRANSLATION_MODEL_PATH`: Path to translation models
- `LOG_LEVEL`: Logging level (DEBUG, INFO, WARNING, ERROR)

### Model Configuration

Edit `models/model_config.json` to configure:

- Translation model settings
- Speech recognition engines
- Text-to-speech preferences

## Development

### Adding New Languages

1. Update `configs/config.yaml` with new language
2. Add language data to `data/languages/`
3. Update translation model configuration
4. Add language-specific tests

### Extending Medical Glossary

1. Add terms to `data/processed/glossary.csv`
2. Update `backend/medical_glossary.py` if needed
3. Test with new medical terms

### API Development

1. Add new endpoints in `api/routes.py`
2. Implement controllers in `api/controllers/`
3. Add corresponding tests in `tests/test_api.py`

## Deployment

### Production Setup

1. Set environment variables:
   ```bash
   export FLASK_ENV=production
   export NODE_ENV=production
   ```

2. Use production WSGI server:
   ```bash
   pip install gunicorn
   gunicorn -w 4 -b 0.0.0.0:5000 backend.app:app
   ```

3. Set up reverse proxy (nginx/Apache)
4. Configure SSL certificates
5. Set up monitoring and logging

### Docker Deployment

```dockerfile
# Dockerfile example
FROM python:3.9-slim

WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt

COPY . .
EXPOSE 5000

CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "backend.app:app"]
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run the test suite
6. Submit a pull request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support and questions:

- Create an issue in the repository
- Check the [documentation](docs/)
- Review the [FAQ](docs/faq.md)

## Acknowledgments

- NLLB Team for the multilingual translation model
- Flutter team for the cross-platform framework
- OpenAI Whisper for speech recognition
- Medical professionals for terminology validation

---

**Note**: This is a healthcare application. Ensure compliance with relevant healthcare regulations (HIPAA, GDPR, etc.) when deploying in production environments.
