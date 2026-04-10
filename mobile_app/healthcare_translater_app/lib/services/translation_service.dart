// import 'package:path_provider/path_provider.dart';
// import 'package:record/record.dart';

// class AudioRecorderService {
//   final AudioRecorder _recorder = AudioRecorder();

//   Future<bool> checkPermission() async => await _recorder.hasPermission();

//   Future<String?> start() async {
//     try {
//       if (await _recorder.hasPermission()) {
//         final dir = await getTemporaryDirectory();
//         // Unique filename to prevent cache issues
//         final path =
//             '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.wav';
// print("🎙️ TERMINAL LOG: Starting recording at: $path"); // <--- ADD THIS
//         const config = RecordConfig(
//           encoder: AudioEncoder.wav,
//           sampleRate: 16000,
//           bitRate: 128000,
//         );

//         await _recorder.start(config, path: path);
//         return path;
//       }
//     } catch (e) {
//       print("Error starting record: $e");
//     }
//     return null;
//   }

//   Future<String?> stop() async => await _recorder.stop();

//   void dispose() => _recorder.dispose();
// }
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AudioRecorderService {
  final AudioRecorder _recorder = AudioRecorder();

  Future<bool> checkPermission() async => await _recorder.hasPermission();

  Future<String?> start() async {
    try {
      if (await _recorder.hasPermission()) {
        // Use getExternalStorageDirectory for easier ADB access if needed, 
        // or stick to getTemporaryDirectory for privacy/speed.
        final dir = await getTemporaryDirectory();
        
        // Ensure the directory exists (important for some Android versions)
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }

        final path = '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.wav';
        
        print("🎙️ TERMINAL LOG: Starting recording at: $path");

        // Whisper and MMS work best with 16kHz Mono. 
        // This config is perfect for your Python backend.
        const config = RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1, // Mono is better for Speech-to-Text
          bitRate: 128000,
        );

        await _recorder.start(config, path: path);
        return path;
      }
    } catch (e) {
      print("❌ Error starting record: $e");
    }
    return null;
  }

  Future<String?> stop() async {
    final path = await _recorder.stop();
    if (path != null) {
      print("🏁 TERMINAL LOG: Recording saved to: $path");
      
      // Optional: Check if file actually exists and has data before returning
      final file = File(path);
      if (await file.exists()) {
        print("📊 File Size: ${await file.length()} bytes");
      }
    }
    return path;
  }

  void dispose() => _recorder.dispose();
}