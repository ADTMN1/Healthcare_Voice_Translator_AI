import 'dart:convert';
import 'package:http/http.dart' as http;

class TranslationService {
  static const String _baseUrl = 'http://localhost:5000/api';

  Future<Map<String, dynamic>> translate(
    String text,
    String sourceLanguage,
    String targetLanguage,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/translate'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'text': text,
        'source_lang': sourceLanguage,
        'target_lang': targetLanguage,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to translate text: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> speechToText() async {
    // This would integrate with device's speech recognition
    // For now, return mock data
    return {
      'recognized_text': 'Sample recognized text',
      'detected_language': 'en',
    };
  }

  Future<void> textToSpeech(String text, String language) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/text-to-speech'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'text': text,
        'language': language,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to generate speech: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> startConversation(Map<String, String> languages) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/conversation/start'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(languages),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to start conversation: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> addMessage(String sessionId, Map<String, dynamic> message) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/conversation/$sessionId/message'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(message),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to add message: ${response.body}');
    }
  }

  Future<List<Map<String, dynamic>>> getConversationHistory(String sessionId) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/conversation/$sessionId/history'),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get conversation history: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> detectLanguage(String text) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/detect-language'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'text': text,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to detect language: ${response.body}');
    }
  }
}
