// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class TranslationRepository {
//   final String baseUrl;

//   TranslationRepository({required this.baseUrl});

//   Future<Map<String, dynamic>?> sendAudio({
//     required String path,
//     required String sourceLang,
//     required String targetLang,
//   }) async {
//     print("📤 TERMINAL LOG: Sending audio to $baseUrl/translate...",); // <--- ADD THIS
//     try {
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse('$baseUrl/am_to_som'),
//       );

//       request.files.add(await http.MultipartFile.fromPath('audio', path));
//       request.fields.addAll({
//         'source_lang': sourceLang,
//         'target_lang': targetLang,
//       });

//       var streamedResponse = await request.send();
//       print("🌐 TERMINAL LOG: Server responded with Status Code: ${streamedResponse.statusCode}",);
//       var response = await http.Response.fromStream(streamedResponse);
// print( "📥 TERMINAL LOG: Server Response Body: ${response.body}",); // <--- SEE THE RESULT
//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       }
//     } catch (e) {
//       print("Network Error: $e");
//     }
//     return null;
//   }
// }
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class TranslationRepository {
  final String baseUrl;

  TranslationRepository({required this.baseUrl});

  Future<Map<String, dynamic>?> sendAudio({
    required String path,
    required String sourceLang,
    required String targetLang,
  }) async {
    // Ensure the URL is correct (pointing to your FastAPI route)
    final url = Uri.parse('$baseUrl/am_to_som');

    print("📤 TERMINAL LOG: Uploading to $url");

    try {
      var request = http.MultipartRequest('POST', url);

      // 1. Attach the .wav file
      // The key 'audio' must match your FastAPI: translate_voice(audio: UploadFile = File(...))
      if (await File(path).exists()) {
        request.files.add(await http.MultipartFile.fromPath('audio', path));
      } else {
        print("❌ ERROR: Audio file not found at $path");
        return null;
      }

      // 2. Attach the language metadata
      request.fields.addAll({
        'source_lang': sourceLang,
        'target_lang': targetLang,
      });

      // 3. Send and wait for the AI to process (Whisper + NLLB + MMS)
      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 60), // AI models on CPU can be slow!
      );

      var response = await http.Response.fromStream(streamedResponse);

      print("🌐 STATUS: ${response.statusCode}");
      print("📥 BODY: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("⚠️ Server Error: ${response.reasonPhrase}");
      }
    } catch (e) {
      print("❌ Network/Timeout Error: $e");
    }
    return null;
  }
}
