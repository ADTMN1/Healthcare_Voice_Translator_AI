// import 'package:flutter/material.dart';
// // Replace 'healthcare_translater_app' with your actual project folder name
// import 'package:healthcare_translater_app/services/translation_repository.dart';
// import 'package:healthcare_translater_app/services/translation_service.dart';
// import 'package:flutter/services.dart';

// class TranslationSessionPage extends StatefulWidget {
//   final String doctorLang;
//   final String doctorCode;
//   final String patientLang;
//   final String patientCode;

//   const TranslationSessionPage({
//     super.key,
//     required this.doctorLang,
//     required this.doctorCode,
//     required this.patientLang,
//     required this.patientCode,
//   });

//   @override
//   State<TranslationSessionPage> createState() => _TranslationSessionPageState();
// }

// class _TranslationSessionPageState extends State<TranslationSessionPage> {
//   // Services
//   final AudioRecorderService _audioService = AudioRecorderService();
//   final TranslationRepository _repository = TranslationRepository(
//     baseUrl: 'http://127.0.0.1:8000/api',
//   );

//   // State Variables
//   late String doctorLang;
//   late String doctorCode;
//   late String patientLang;
//   late String patientCode;

//   bool isRecording = false;
//   bool isProcessing = false;
//   String originalText = "Waiting for speech...";
//   String translatedText = "Translation will appear here...";

//   @override
//   void initState() {
//     super.initState();
//     doctorLang = widget.doctorLang;
//     doctorCode = widget.doctorCode;
//     patientLang = widget.patientLang;
//     patientCode = widget.patientCode;
//   }

//   @override
//   void dispose() {
//     _audioService.dispose();
//     super.dispose();
//   }

//   void swapLanguages() {
//     setState(() {
//       final dLang = doctorLang;
//       final dCode = doctorCode;

//       doctorLang = patientLang;
//       doctorCode = patientCode;

//       patientLang = dLang;
//       patientCode = dCode;
//     });
//   }

//   Future<void> startRecording() async {
//     if (isProcessing) return; // Prevent recording while still translating

//     HapticFeedback.heavyImpact();
//     final path = await _audioService.start();
//     if (path != null) {
//       setState(() {
//         isRecording = true;
//         originalText = "Listening...";
//       });
//     }
//   }

//   Future<void> stopRecording() async {
//     if (!isRecording) return;

//     final path = await _audioService.stop();
//     setState(() => isRecording = false);

//     if (path != null) {
//       setState(() {
//         isProcessing = true;
//         translatedText = "Translating speech...";
//       });

//       // Send to Backend
//       final result = await _repository.sendAudio(
//         path: path,
//         sourceLang: doctorLang,
//         targetLang: patientLang,
//       );

//       setState(() {
//         isProcessing = false;
//         if (result != null) {
//           originalText = result['original'] ?? "Speech detected";
//           translatedText = result['translated'] ?? "Translation completed";
//         } else {
//           translatedText = "Error: Backend unreachable";
//         }
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xffF3F6F8),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           child: Column(
//             children: [
//               const SizedBox(height: 10),

//               /// Language Switcher Row
//               Container(
//                 padding: const EdgeInsets.all(14),
//                 decoration: BoxDecoration(
//                   color: const Color(0xff1976A5),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     _buildLangInfo(doctorCode, doctorLang),
//                     GestureDetector(
//                       onTap: swapLanguages,
//                       child: const Icon(
//                         Icons.swap_horiz,
//                         color: Colors.white,
//                         size: 28,
//                       ),
//                     ),
//                     _buildLangInfo(patientCode, patientLang),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 30),

//               /// Original Content
//               _buildMessageBox(
//                 "Original",
//                 originalText,
//                 Colors.white,
//                 Colors.grey,
//                 Colors.black,
//               ),

//               const SizedBox(height: 16),

//               /// Translated Content
//               _buildMessageBox(
//                 "Translation",
//                 translatedText,
//                 const Color(0xff17A37E),
//                 Colors.white70,
//                 Colors.white,
//               ),

//               const Spacer(),

//               /// Record Button
//               GestureDetector(
//                 onLongPressStart: (_) => startRecording(),
//                 onLongPressEnd: (_) => stopRecording(),
//                 child: Container(
//                   height: 80,
//                   width: 80,
//                   decoration: BoxDecoration(
//                     color: isProcessing
//                         ? Colors.grey
//                         : (isRecording ? Colors.red : const Color(0xff1976A5)),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.25),
//                         blurRadius: 12,
//                       ),
//                     ],
//                   ),
//                   child: isProcessing
//                       ? const Padding(
//                           padding: EdgeInsets.all(20),
//                           child: CircularProgressIndicator(color: Colors.white),
//                         )
//                       : const Icon(Icons.mic, color: Colors.white, size: 40),
//                 ),
//               ),

//               const SizedBox(height: 10),

//               Text(
//                 isProcessing
//                     ? "Processing..."
//                     : (isRecording ? "Recording..." : "Hold to Speak"),
//                 style: const TextStyle(color: Colors.grey),
//               ),

//               const SizedBox(height: 30),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLangInfo(String code, String name) {
//     return Row(
//       children: [
//         Text(
//           code,
//           style: const TextStyle(
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(width: 6),
//         Text(name, style: const TextStyle(color: Colors.white)),
//       ],
//     );
//   }

//   Widget _buildMessageBox(
//     String title,
//     String text,
//     Color bg,
//     Color titleCol,
//     Color textCol,
//   ) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: bg,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             title,
//             style: TextStyle(fontWeight: FontWeight.bold, color: titleCol),
//           ),
//           const SizedBox(height: 6),
//           Text(text, style: TextStyle(fontSize: 18, color: textCol)),
//         ],
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:healthcare_translater_app/services/translation_repository.dart';
import 'package:healthcare_translater_app/services/translation_service.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart'; // Add this package
import 'package:path_provider/path_provider.dart';

class TranslationSessionPage extends StatefulWidget {
  final String doctorLang;
  final String doctorCode;
  final String patientLang;
  final String patientCode;

  const TranslationSessionPage({
    super.key,
    required this.doctorLang,
    required this.doctorCode,
    required this.patientLang,
    required this.patientCode,
  });

  @override
  State<TranslationSessionPage> createState() => _TranslationSessionPageState();
}

class _TranslationSessionPageState extends State<TranslationSessionPage> {
  final AudioRecorderService _audioService = AudioRecorderService();
  final AudioPlayer _audioPlayer = AudioPlayer(); // For Somali TTS

  // 1. UPDATE THIS: Use your EliteBook's IP (from hostname -I)
  final TranslationRepository _repository = TranslationRepository(
    baseUrl: 'http://192.168.137.63:8000/api',
  );

  late String doctorLang;
  late String doctorCode;
  late String patientLang;
  late String patientCode;

  bool isRecording = false;
  bool isProcessing = false;
  String originalText = "Waiting for speech...";
  String translatedText = "Translation will appear here...";

  @override
  void initState() {
    super.initState();
    doctorLang = widget.doctorLang;
    doctorCode = widget.doctorCode;
    patientLang = widget.patientLang;
    patientCode = widget.patientCode;
  }

  @override
  void dispose() {
    _audioService.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  // 2. NEW: Function to decode and play TTS audio bytes
  Future<void> _playTtsAudio(String? base64Audio) async {
    if (base64Audio == null || base64Audio.isEmpty) return;

    try {
      final Uint8List bytes = base64Decode(base64Audio);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/somali_reply.wav');
      await file.writeAsBytes(bytes);

      await _audioPlayer.play(DeviceFileSource(file.path));
    } catch (e) {
      print("🔊 Audio Playback Error: $e");
    }
  }

  void swapLanguages() {
    setState(() {
      final dLang = doctorLang;
      final dCode = doctorCode;
      doctorLang = patientLang;
      doctorCode = patientCode;
      patientLang = dLang;
      patientCode = dCode;
    });
  }

  Future<void> startRecording() async {
    if (isProcessing) return;
    HapticFeedback.heavyImpact();
    final path = await _audioService.start();
    if (path != null) {
      setState(() {
        isRecording = true;
        originalText = "Listening...";
      });
    }
  }

  Future<void> stopRecording() async {
    if (!isRecording) return;

    final path = await _audioService.stop();
    setState(() => isRecording = false);

    if (path != null) {
      setState(() {
        isProcessing = true;
        translatedText = "Translating...";
      });

      final result = await _repository.sendAudio(
        path: path,
        sourceLang: doctorLang,
        targetLang: patientLang,
      );

      setState(() {
        isProcessing = false;
        if (result != null) {
          // Dynamic mapping based on translation direction
          String normalizedDoctor = _normalizeLanguageName(doctorLang);
          String normalizedPatient = _normalizeLanguageName(patientLang);
          
          if (normalizedDoctor == 'amharic' && normalizedPatient == 'somali') {
            // Amharic -> Somali
            originalText = result['amharic'] ?? "No text detected";
            translatedText = result['somali'] ?? "Translation failed";
            _playTtsAudio(result['audio_bytes']); // Play Somali TTS
          } else if (normalizedDoctor == 'somali' && normalizedPatient == 'amharic') {
            // Somali -> Amharic
            originalText = result['somali'] ?? result['english'] ?? "No text detected";
            translatedText = result['amharic'] ?? "Translation failed";
            _playTtsAudio(result['audio_bytes']); // Play Amharic TTS
          } else {
            originalText = "Unknown language direction";
            translatedText = "Translation failed";
          }
        } else {
          translatedText = "Error: Check your EliteBook IP address";
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... UI Code remains the same as your provided build method ...
    return Scaffold(
      backgroundColor: const Color(0xffF3F6F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),
              _buildLangSwitcher(),
              const SizedBox(height: 30),
              _buildMessageBox(
                "Original ($doctorLang)",
                originalText,
                Colors.white,
                Colors.grey,
                Colors.black,
              ),
              const SizedBox(height: 16),
              _buildMessageBox(
                "Translation ($patientLang)",
                translatedText,
                const Color(0xff17A37E),
                Colors.white70,
                Colors.white,
              ),
              const Spacer(),
              _buildMicButton(),
              const SizedBox(height: 10),
              Text(
                isProcessing
                    ? "AI is thinking..."
                    : (isRecording ? "Listening..." : "Hold to speak $doctorLang"),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // UI Helpers (Condensed for brevity)
  Widget _buildLangSwitcher() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xff1976A5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildLangInfo(doctorCode, doctorLang),
          GestureDetector(
            onTap: swapLanguages,
            child: const Icon(Icons.swap_horiz, color: Colors.white, size: 28),
          ),
          _buildLangInfo(patientCode, patientLang),
        ],
      ),
    );
  }

  Widget _buildMicButton() {
    return GestureDetector(
      onLongPressStart: (_) => startRecording(),
      onLongPressEnd: (_) => stopRecording(),
      child: Container(
        height: 80,
        width: 80,
        decoration: BoxDecoration(
          color: isProcessing
              ? Colors.grey
              : (isRecording ? Colors.red : const Color(0xff1976A5)),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.25), blurRadius: 12),
          ],
        ),
        child: isProcessing
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: Colors.white),
              )
            : const Icon(Icons.mic, color: Colors.white, size: 40),
      ),
    );
  }

  Widget _buildLangInfo(String code, String name) {
    return Row(
      children: [
        Text(
          code,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 6),
        Text(name, style: const TextStyle(color: Colors.white)),
      ],
    );
  }

  Widget _buildMessageBox(
    String title,
    String text,
    Color bg,
    Color titleCol,
    Color textCol,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold, color: titleCol),
          ),
          const SizedBox(height: 6),
          Text(text, style: TextStyle(fontSize: 18, color: textCol)),
        ],
      ),
    );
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
