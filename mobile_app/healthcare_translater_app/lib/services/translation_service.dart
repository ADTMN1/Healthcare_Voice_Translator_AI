import 'package:http/http.dart' as http;
import 'package:record/record.dart';

class AudioService {
  final String backendUrl;
  // 1. Rename Record to AudioRecorder
  final AudioRecorder _recorder = AudioRecorder();

  AudioService({required this.backendUrl});

  /// Start recording
  Future<bool> startRecording(String filePath) async {
    // 2. hasPermission() is now an instance method, not static
    if (await _recorder.hasPermission()) {
      // 3. Define the configuration separately
      const config = RecordConfig(
        encoder: AudioEncoder.wav,
        bitRate: 128000,
        sampleRate: 16000, // renamed from samplingRate
      );

      // 4. Use the config object in the start method
      await _recorder.start(config, path: filePath);
      return true;
    }
    return false;
  }

  /// Stop recording and return local file path
  Future<String?> stopRecording() async {
    return await _recorder.stop();
  }

  /// Clean up the recorder instance
  void dispose() {
    _recorder.dispose();
  }

  /// Send recorded audio to backend
  Future<bool> sendAudio({
    required String audioPath,
    required String sourceLang,
    required String targetLang,
  }) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(backendUrl));

      request.files.add(await http.MultipartFile.fromPath('audio', audioPath));
      request.fields['source_lang'] = sourceLang;
      request.fields['target_lang'] = targetLang;

      var response = await request.send();

      return response.statusCode == 200;
    } catch (e) {
      print("Error sending audio: $e");
      return false;
    }
  }
}
