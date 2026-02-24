import 'package:flutter/material.dart';
import '../services/translation_service.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TranslationService _translationService = TranslationService();
  final TextEditingController _textController = TextEditingController();
  
  String _translatedText = '';
  String _sourceLanguage = 'en';
  String _targetLanguage = 'am';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Healthcare Translator'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Language selection
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: _sourceLanguage,
                    onChanged: (String? newValue) {
                      setState(() {
                        _sourceLanguage = newValue!;
                      });
                    },
                    items: [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'am', child: Text('Amharic')),
                      DropdownMenuItem(value: 'om', child: Text('Afan Oromo')),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.swap_horiz),
                  onPressed: () {
                    setState(() {
                      String temp = _sourceLanguage;
                      _sourceLanguage = _targetLanguage;
                      _targetLanguage = temp;
                    });
                  },
                ),
                Expanded(
                  child: DropdownButton<String>(
                    value: _targetLanguage,
                    onChanged: (String? newValue) {
                      setState(() {
                        _targetLanguage = newValue!;
                      });
                    },
                    items: [
                      DropdownMenuItem(value: 'en', child: Text('English')),
                      DropdownMenuItem(value: 'am', child: Text('Amharic')),
                      DropdownMenuItem(value: 'om', child: Text('Afan Oromo')),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            
            // Text input
            TextField(
              controller: _textController,
              decoration: InputDecoration(
                labelText: 'Enter text to translate',
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            SizedBox(height: 20),
            
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _translateText,
                  icon: Icon(Icons.translate),
                  label: Text('Translate'),
                ),
                ElevatedButton.icon(
                  onPressed: _startVoiceInput,
                  icon: Icon(Icons.mic),
                  label: Text('Voice Input'),
                ),
              ],
            ),
            SizedBox(height: 20),
            
            // Translated text
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Translation:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(_translatedText),
                  if (_translatedText.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.volume_up),
                      onPressed: _speakTranslation,
                    ),
                ],
              ),
            ),
            SizedBox(height: 20),
            
            // Conversation mode button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/conversation');
                },
                child: Text('Start Conversation Mode'),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _translateText() async {
    if (_textController.text.isEmpty) return;
    
    try {
      final result = await _translationService.translate(
        _textController.text,
        _sourceLanguage,
        _targetLanguage,
      );
      
      setState(() {
        _translatedText = result['translated_text'];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Translation failed: $e')),
      );
    }
  }

  void _startVoiceInput() async {
    try {
      final result = await _translationService.speechToText();
      setState(() {
        _textController.text = result['recognized_text'];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Voice input failed: $e')),
      );
    }
  }

  void _speakTranslation() async {
    try {
      await _translationService.textToSpeech(_translatedText, _targetLanguage);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Text-to-speech failed: $e')),
      );
    }
  }
}
