import 'package:flutter/material.dart';
import 'package:healthcare_translater_app/services/translation_service.dart';
import 'package:record/record.dart';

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
  late String doctorLang;
  late String doctorCode;
  late String patientLang;
  late String patientCode;

  bool isRecording = false;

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

  void swapLanguages() {
    setState(() {
      final dLang = doctorLang;
      final dCode = doctorCode;

      doctorLang = patientLang;
      doctorCode = patientCode;

      patientLang = dLang;
      patientCode = dCode;
    });

    /// ready for API integration
    /// send new language direction to backend
  }

  final audioService = AudioService(backendUrl: 'YOUR_BACKEND_API');
  String? audioPath;

  Future<void> startRecording() async {
    final started = await audioService.startRecording('recorded_audio.wav');
    if (started) {
      setState(() => isRecording = true);
    } else {
      print("Permission denied or failed to start recording");
    }
  }

  Future<void> stopRecording() async {
    final path = await audioService.stopRecording();
    setState(() => isRecording = false);
    audioPath = path;

    if (audioPath != null) {
      final success = await audioService.sendAudio(
        audioPath: audioPath!,
        sourceLang: doctorLang,
        targetLang: patientLang,
      );

      print(success ? "Audio sent!" : "Failed to send audio");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3F6F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 10),

              /// language row
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xff1976A5),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          doctorCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          doctorLang,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),

                    GestureDetector(
                      onTap: swapLanguages,
                      child: const Icon(
                        Icons.swap_horiz,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),

                    Row(
                      children: [
                        Text(
                          patientCode,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          patientLang,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              /// original text
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Original",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(originalText, style: const TextStyle(fontSize: 18)),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// translated text
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xff17A37E),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Translation",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      translatedText,
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              /// record button
              GestureDetector(
                onLongPressStart: (_) => startRecording(),
                onLongPressEnd: (_) => stopRecording(),
                child: Container(
                  height: 80,
                  width: 80,
                  decoration: BoxDecoration(
                    color: isRecording ? Colors.red : const Color(0xff1976A5),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.mic, color: Colors.white, size: 40),
                ),
              ),

              const SizedBox(height: 10),

              Text(
                isRecording ? "Recording..." : "Hold to Speak",
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
