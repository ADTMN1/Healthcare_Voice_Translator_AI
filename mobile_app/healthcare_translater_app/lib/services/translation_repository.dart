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
import 'package:http/io_client.dart';

class TranslationRepository {
  final String baseUrl;
  final IOClient _httpClient;
  
  // Medical phrase cache for instant translations
  static final Map<String, Map<String, String>> _medicalCache = {
    'amharic_to_somali': {
      'how are you feeling': 'sidee tahay',
      'how are you': 'sidee tahay',
      'what is your name': 'magacaa waa',
      'my name is': 'magacaygu waa',
      'patient has fever': 'mararka ayaa shidan',
      'i have fever': 'haysta mararko',
      'where does it hurt': 'xanuun ku jiraa',
      'it hurts here': 'xanuun halkan ayaa jira',
      'take this medicine': 'caday daan',
      'drink water': 'cab biyo',
      'breathe deeply': 'neefsasho dheer',
      'open your mouth': 'fur afkaaga',
      'sit down': 'fadhiiso',
      'stand up': 'soo jiidho',
      'are you allergic': 'sanad kugu haystaa',
      'i am allergic to': 'sanad kugu haystaa',
      'when did it start': 'markay bilaabatay',
      'yesterday': 'shalayto',
      'today': 'maanta',
      'tomorrow': 'beri',
      'help me': 'i caaw',
      'emergency': 'baaji',
      'doctor': 'dhakhtar',
      'nurse': 'mas\'uul',
      'hospital': 'isbitaal',
      'pain': 'xanuun',
      'medicine': 'dawo',
      'blood pressure': 'dhiig karaar',
      'temperature': 'heerkul',
      'headache': 'hoos',
      'stomach pain': 'xanuun caloosho',
      'chest pain': 'xanuun saab',
      'back pain': 'xanuun dhaban',
      'i feel dizzy': 'waayay si ka dhashaa',
      'i feel sick': 'xanuun haysto',
      'i feel better': 'si fiican nahay',
      'thank you': 'mahadsanid',
      'please': 'fadlan',
      'yes': 'haa',
      'no': 'maya',
    },
    'somali_to_amharic': {
      'sidee tahay': 'How are you feeling',
      'sidee tahay': 'How are you',
      'magacaa waa': 'What is your name',
      'magacaygu waa': 'My name is',
      'mararka ayaa shidan': 'Patient has fever',
      'haysta mararko': 'I have fever',
      'xanuun ku jiraa': 'Where does it hurt',
      'xanuun halkan ayaa jira': 'It hurts here',
      'caday daan': 'Take this medicine',
      'cab biyo': 'Drink water',
      'neefsasho dheer': 'Breathe deeply',
      'fur afkaaga': 'Open your mouth',
      'fadhiiso': 'Sit down',
      'soo jiidho': 'Stand up',
      'sanad kugu haystaa': 'Are you allergic',
      'sanad kugu haystaa': 'I am allergic to',
      'markay bilaabatay': 'When did it start',
      'shalayto': 'Yesterday',
      'maanta': 'Today',
      'beri': 'Tomorrow',
      'i caaw': 'Help me',
      'baaji': 'Emergency',
      'dhakhtar': 'Doctor',
      'mas\'uul': 'Nurse',
      'isbitaal': 'Hospital',
      'xanuun': 'Pain',
      'dawo': 'Medicine',
      'dhiig karaar': 'Blood pressure',
      'heerkul': 'Temperature',
      'hoos': 'Headache',
      'xanuun caloosho': 'Stomach pain',
      'xanuun saab': 'Chest pain',
      'xanuun dhaban': 'Back pain',
      'waayay si ka dhashaa': 'I feel dizzy',
      'xanuun haysto': 'I feel sick',
      'si fiican nahay': 'I feel better',
      'mahadsanid': 'Thank you',
      'fadlan': 'Please',
      'haa': 'Yes',
      'maya': 'No',
    },
  };

  TranslationRepository({required this.baseUrl})
      : _httpClient = IOClient(
          HttpClient()
            ..badCertificateCallback =
                (X509Certificate cert, String host, int port) => true,
        );

  // Check cache for instant translation
  Map<String, dynamic>? _checkCache(String text, String sourceLang, String targetLang) {
    final cacheStopwatch = Stopwatch()..start();
    
    String normalizedSource = _normalizeLanguageName(sourceLang);
    String normalizedTarget = _normalizeLanguageName(targetLang);
    String cacheKey = '${normalizedSource}_to_${normalizedTarget}';
    
    // Normalize input text for better matching
    String normalizedText = text.toLowerCase().trim();
    
    print("🔍 CACHE CHECK: Looking for '$text'");
    print("📂 Cache key: $cacheKey");
    
    if (_medicalCache.containsKey(cacheKey)) {
      final cache = _medicalCache[cacheKey]!;
      print("📋 Cache found with ${cache.length} entries");
      
      // Check for exact match first (O(1) operation)
      if (cache.containsKey(normalizedText)) {
        cacheStopwatch.stop();
        final cacheTime = cacheStopwatch.elapsedMicroseconds;
        print("🎯 CACHE HIT (exact): '$text' -> '${cache[normalizedText]}'");
        print("⚡ Cache lookup time: ${cacheTime}μs (${(cacheTime/1000).toStringAsFixed(3)}ms)");
        return {'original': text, 'translation': cache[normalizedText]!, 'cached': true};
      }
      
      // Check for partial matches (only if exact match fails)
      // Optimized: check shorter phrases first for better performance
      final sortedKeys = cache.keys.toList()..sort((a, b) => a.length.compareTo(b.length));
      for (final cachedPhrase in sortedKeys) {
        if (normalizedText.contains(cachedPhrase) || cachedPhrase.contains(normalizedText)) {
          cacheStopwatch.stop();
          final cacheTime = cacheStopwatch.elapsedMicroseconds;
          print("🎯 CACHE HIT (partial): '$text' -> '${cache[cachedPhrase]}'");
          print("⚡ Cache lookup time: ${cacheTime}μs (${(cacheTime/1000).toStringAsFixed(3)}ms)");
          return {'original': text, 'translation': cache[cachedPhrase]!, 'cached': true};
        }
      }
    }
    
    cacheStopwatch.stop();
    final cacheTime = cacheStopwatch.elapsedMicroseconds;
    print("❌ CACHE MISS: '$text' - will use API");
    print("⏱️  Cache lookup time: ${cacheTime}μs (${(cacheTime/1000).toStringAsFixed(3)}ms)");
    return null;
  }

  // Public method to check cache without audio processing
  Future<Map<String, dynamic>?> checkCacheOnly({
    required String text,
    required String sourceLang,
    required String targetLang,
  }) async {
    print("Checking cache for: '$text' ($sourceLang -> $targetLang)");
    
    final cachedResult = _checkCache(text, sourceLang, targetLang);
    if (cachedResult != null) {
      return {
        'original': cachedResult['original'],
        'translation': cachedResult['translation'],
        'cached': true,
        'instant': true,
      };
    }
    
    return null;
  }

  // Test method to verify cache is working
  void testCache() {
    print("=== Testing Medical Phrase Cache ===");
    
    // Test Amharic to Somali
    final result1 = _checkCache("how are you feeling", "Amharic", "Somali");
    print("Test 1 - 'how are you feeling': ${result1 != null ? 'PASS' : 'FAIL'}");
    
    // Test Somali to Amharic
    final result2 = _checkCache("sidee tahay", "Somali", "Amharic");
    print("Test 2 - 'sidee tahay': ${result2 != null ? 'PASS' : 'FAIL'}");
    
    // Test medical phrase
    final result3 = _checkCache("patient has fever", "Amharic", "Somali");
    print("Test 3 - 'patient has fever': ${result3 != null ? 'PASS' : 'FAIL'}");
    
    // Test non-cached phrase
    final result4 = _checkCache("this is not cached", "Amharic", "Somali");
    print("Test 4 - 'this is not cached': ${result4 == null ? 'PASS' : 'FAIL'}");
    
    print("=== Cache Test Complete ===");
  }

  Future<Map<String, dynamic>?> sendAudio({
    required String path,
    required String sourceLang,
    required String targetLang,
  }) async {
    // Normalize language names to handle different formats
    String normalizedSource = _normalizeLanguageName(sourceLang);
    String normalizedTarget = _normalizeLanguageName(targetLang);
    
    // Determine the correct endpoint based on translation direction
    String endpoint;
    if (normalizedSource == 'amharic' && normalizedTarget == 'somali') {
      endpoint = '/am_to_som';
    } else if (normalizedSource == 'somali' && normalizedTarget == 'amharic') {
      endpoint = '/som_to_am';
    } else {
      print("❌ ERROR: Unsupported translation direction: $sourceLang -> $targetLang");
      print("🔍 Normalized: $normalizedSource -> $normalizedTarget");
      return null;
    }

    final url = Uri.parse('$baseUrl$endpoint');
    print("📤 TERMINAL LOG: Uploading to $url");
    print("🔄 Translation: $sourceLang -> $targetLang");

    try {
      print("DEBUG: Creating HTTP request to: $url");
      print("DEBUG: Request method: POST");
      print("DEBUG: Base URL: $baseUrl");
      print("DEBUG: Endpoint: $endpoint");
      var request = http.MultipartRequest('POST', url);

      // 1. Attach the .wav file
      // The key 'audio' must match your FastAPI: translate_voice(audio: UploadFile = File(...))
      print("DEBUG: Checking audio file at: $path");
      if (await File(path).exists()) {
        print("DEBUG: Audio file found, size: ${await File(path).length()} bytes");
        request.files.add(await http.MultipartFile.fromPath('audio', path));
        print("DEBUG: Audio file attached to request");
      } else {
        print("ERROR: Audio file not found at $path");
        return null;
      }

      // 2. Attach the language metadata
      print("DEBUG: Attaching language metadata: source=$sourceLang, target=$targetLang");
      request.fields.addAll({
        'source_lang': sourceLang,
        'target_lang': targetLang,
      });

      // 3. Send and wait for the AI to process (Whisper + NLLB + MMS)
      var streamedResponse;
      var retryCount = 0;
      const maxRetries = 3;
      
      // Pre-flight connection check - DISABLED for SSL issues
      print("DEBUG: Skipping pre-flight check due to SSL certificate issues with ngrok");
      print("DEBUG: Proceeding directly to audio upload...");
      
      print("DEBUG: Starting HTTP request with $maxRetries max retries");
      while (retryCount < maxRetries) {
        try {
          print("DEBUG: Attempt ${retryCount + 1}/$maxRetries - Sending request...");
          print("DEBUG: Request headers: ${request.headers}");
          print("DEBUG: Request fields: ${request.fields}");
          print("DEBUG: Request files count: ${request.files.length}");
          
          streamedResponse = await _httpClient.send(request).timeout(
            const Duration(seconds: 60), // Increased timeout for large files
          );
          print("DEBUG: Request sent successfully!");
          print("DEBUG: Response status code: ${streamedResponse.statusCode}");
          print("DEBUG: Response headers: ${streamedResponse.headers}");
          break; // Success, exit retry loop
        } catch (e) {
          retryCount++;
          print("DEBUG: Retry $retryCount/$maxRetries failed with error: $e");
          print("DEBUG: Error type: ${e.runtimeType}");
          if (retryCount >= maxRetries) {
            print("DEBUG: Max retries reached, giving up");
            rethrow; // Max retries reached, throw the error
          }
          print("DEBUG: Waiting 2 seconds before retry...");
          await Future.delayed(Duration(seconds: 2)); // Wait before retry
        }
      }

      var response = await http.Response.fromStream(streamedResponse);

      print("🌐 STATUS: ${response.statusCode}");
      print("📥 BODY: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("DEBUG: Server returned error status: ${response.statusCode}");
        print("DEBUG: Server error reason: ${response.reasonPhrase}");
        print("DEBUG: Server response body: ${response.body}");
      }
    } catch (e) {
      print("DEBUG: Network/Timeout Error occurred: $e");
      print("DEBUG: Error type: ${e.runtimeType}");
      print("DEBUG: Stack trace: ${StackTrace.current}");
    }
    print("DEBUG: Returning null from sendAudio method");
    return null;
  }

  // Helper function to normalize different language name formats
  String _normalizeLanguageName(String languageName) {
    String lower = languageName.toLowerCase();
    
    // Handle Amharic variations
    if (lower.contains('amharic') || 
        lower.contains('አማርኛ') || 
        lower.contains('am') ||
        lower.contains('ethiopic')) {
      return 'amharic';
    }
    
    // Handle Somali variations  
    if (lower.contains('somali') || 
        lower.contains('af-somali') ||
        lower.contains('so') ||
        lower.contains('som')) {
      return 'somali';
    }
    
    return languageName; // Return original if no match
  }
}
