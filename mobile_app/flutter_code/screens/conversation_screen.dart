import 'package:flutter/material.dart';
import '../services/translation_service.dart';

class ConversationScreen extends StatefulWidget {
  @override
  _ConversationScreenState createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TranslationService _translationService = TranslationService();
  final TextEditingController _messageController = TextEditingController();
  
  List<Map<String, dynamic>> _messages = [];
  String _sessionId = '';
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _startConversation();
  }

  void _startConversation() async {
    try {
      final session = await _translationService.startConversation({
        'patient_language': 'am',
        'provider_language': 'en',
      });
      setState(() {
        _sessionId = session['session_id'];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to start conversation: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Conversation Mode'),
        actions: [
          IconButton(
            icon: Icon(Icons.clear),
            onPressed: _clearConversation,
          ),
        ],
      ),
      body: Column(
        children: [
          // Language indicator
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Icon(Icons.person, color: Colors.blue),
                    Text('Patient\n(Amharic)', textAlign: TextAlign.center),
                  ],
                ),
                Icon(Icons.swap_horiz),
                Column(
                  children: [
                    Icon(Icons.local_hospital, color: Colors.green),
                    Text('Provider\n(English)', textAlign: TextAlign.center),
                  ],
                ),
              ],
            ),
          ),
          
          // Messages list
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isPatient = message['sender'] == 'patient';
                
                return Align(
                  alignment: isPatient ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: EdgeInsets.symmetric(vertical: 4),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isPatient ? Colors.blue.shade100 : Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPatient ? 'Patient' : 'Provider',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(message['original_message']),
                        if (message['translated_message'] != null) ...[
                          SizedBox(height: 4),
                          Text(
                            message['translated_message'],
                            style: TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Input area
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Type message or use voice...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                IconButton(
                  icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                  onPressed: _toggleRecording,
                  color: _isRecording ? Colors.red : null,
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage() async {
    if (_messageController.text.isEmpty) return;
    
    try {
      final message = _messageController.text;
      setState(() {
        _messages.add({
          'sender': 'provider',
          'original_message': message,
          'translated_message': '...',
        });
        _messageController.clear();
      });
      
      final result = await _translationService.addMessage(_sessionId, {
        'message': message,
        'sender': 'provider',
      });
      
      setState(() {
        _messages.last['translated_message'] = result['translated_message'];
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message: $e')),
      );
    }
  }

  void _toggleRecording() async {
    if (_isRecording) {
      // Stop recording and process
      setState(() {
        _isRecording = false;
      });
      
      try {
        final result = await _translationService.speechToText();
        setState(() {
          _messages.add({
            'sender': 'patient',
            'original_message': result['recognized_text'],
            'translated_message': '...',
          });
        });
        
        // Translate patient message
        final translation = await _translationService.translate(
          result['recognized_text'],
          'am',
          'en',
        );
        
        setState(() {
          _messages.last['translated_message'] = translation['translated_text'];
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice recognition failed: $e')),
        );
      }
    } else {
      // Start recording
      setState(() {
        _isRecording = true;
      });
    }
  }

  void _clearConversation() {
    setState(() {
      _messages.clear();
    });
  }
}
