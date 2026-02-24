import 'package:flutter/material.dart';
import '../services/translation_service.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _defaultSourceLanguage = 'en';
  String _defaultTargetLanguage = 'am';
  bool _autoDetectLanguage = true;
  bool _enableMedicalTerms = true;
  double _speechRate = 1.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // Language settings
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Language Settings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  // Default source language
                  ListTile(
                    title: Text('Default Source Language'),
                    subtitle: Text(_getLanguageName(_defaultSourceLanguage)),
                    trailing: DropdownButton<String>(
                      value: _defaultSourceLanguage,
                      onChanged: (String? newValue) {
                        setState(() {
                          _defaultSourceLanguage = newValue!;
                        });
                      },
                      items: [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'am', child: Text('Amharic')),
                        DropdownMenuItem(value: 'om', child: Text('Afan Oromo')),
                      ],
                    ),
                  ),
                  
                  // Default target language
                  ListTile(
                    title: Text('Default Target Language'),
                    subtitle: Text(_getLanguageName(_defaultTargetLanguage)),
                    trailing: DropdownButton<String>(
                      value: _defaultTargetLanguage,
                      onChanged: (String? newValue) {
                        setState(() {
                          _defaultTargetLanguage = newValue!;
                        });
                      },
                      items: [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'am', child: Text('Amharic')),
                        DropdownMenuItem(value: 'om', child: Text('Afan Oromo')),
                      ],
                    ),
                  ),
                  
                  // Auto-detect language
                  SwitchListTile(
                    title: Text('Auto-detect Language'),
                    subtitle: Text('Automatically detect input language'),
                    value: _autoDetectLanguage,
                    onChanged: (bool value) {
                      setState(() {
                        _autoDetectLanguage = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Medical settings
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Medical Settings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  SwitchListTile(
                    title: Text('Enable Medical Terms'),
                    subtitle: Text('Enhance translation with medical terminology'),
                    value: _enableMedicalTerms,
                    onChanged: (bool value) {
                      setState(() {
                        _enableMedicalTerms = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Speech settings
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Speech Settings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  ListTile(
                    title: Text('Speech Rate'),
                    subtitle: Text('Speed of text-to-speech'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${_speechRate.toStringAsFixed(1)}x'),
                        SizedBox(width: 16),
                        SizedBox(
                          width: 150,
                          child: Slider(
                            value: _speechRate,
                            min: 0.5,
                            max: 2.0,
                            divisions: 3,
                            onChanged: (double value) {
                              setState(() {
                                _speechRate = value;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          SizedBox(height: 16),
          
          // About section
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  ListTile(
                    title: Text('Version'),
                    subtitle: Text('1.0.0'),
                  ),
                  ListTile(
                    title: Text('Supported Languages'),
                    subtitle: Text('English, Amharic, Afan Oromo'),
                  ),
                  ListTile(
                    title: Text('Features'),
                    subtitle: Text('Text translation, Voice input/output, Medical terminology'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'am':
        return 'Amharic';
      case 'om':
        return 'Afan Oromo';
      default:
        return 'Unknown';
    }
  }
}
