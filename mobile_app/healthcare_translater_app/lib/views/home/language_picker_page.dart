import 'package:flutter/material.dart';
import 'package:healthcare_translater_app/views/home/translation_session_page.dart';
import 'package:healthcare_translater_app/views/home/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChooseLanguagePage extends StatefulWidget {
  const ChooseLanguagePage({super.key});

  @override
  State<ChooseLanguagePage> createState() => _ChooseLanguagePageState();
}

class _ChooseLanguagePageState extends State<ChooseLanguagePage> {
  String doctorCode = "ET";
  String doctorLang = "አማርኛ";
  String doctorLangSub = "Amharic";

  String patientCode = "SO";
  String patientLang = "Af-Somali";
  String patientLangSub = "Somali";
  
  // Settings state variables
  double _speechRate = 1.0;
  String _defaultDoctorLang = 'አማርኛ';
  String _defaultPatientLang = 'Af-Somali';
  bool _notificationsEnabled = true;

  void swapLanguages() {
    setState(() {
      final dCode = doctorCode;
      final dLang = doctorLang;
      final dSub = doctorLangSub;

      doctorCode = patientCode;
      doctorLang = patientLang;
      doctorLangSub = patientLangSub;

      patientCode = dCode;
      patientLang = dLang;
      patientLangSub = dSub;
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
    _loadSettings();
  }
  
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _speechRate = prefs.getDouble('speech_rate') ?? 1.0;
      _defaultDoctorLang = prefs.getString('default_doctor_lang') ?? 'አማርኛ';
      _defaultPatientLang = prefs.getString('default_patient_lang') ?? 'Af-Somali';
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    });
  }

  Future<void> _checkAuthentication() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    
    if (!isLoggedIn && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Settings'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Speech Rate Setting
                  Text('Speech Rate', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Text('Speed: '),
                      Expanded(
                        child: Slider(
                          value: _speechRate,
                          min: 0.5,
                          max: 2.0,
                          divisions: 3,
                          label: '${_speechRate.toStringAsFixed(1)}x',
                          onChanged: (value) async {
                            setState(() => _speechRate = value);
                            final prefs = await SharedPreferences.getInstance();
                            await prefs.setDouble('speech_rate', value);
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  
                  // Default Languages Setting
                  Text('Default Languages', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  ListTile(
                    leading: Icon(Icons.person),
                    title: Text('Doctor Language'),
                    subtitle: Text(_defaultDoctorLang),
                    trailing: Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.pop(context);
                      _showLanguageSelector('doctor');
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.people),
                    title: Text('Patient Language'),
                    subtitle: Text(_defaultPatientLang),
                    trailing: Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.pop(context);
                      _showLanguageSelector('patient');
                    },
                  ),
                  SizedBox(height: 16),
                  
                  // Notifications Setting
                  Text('Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  SwitchListTile(
                    title: Text('Enable Notifications'),
                    subtitle: Text(_notificationsEnabled ? 'Notifications are enabled' : 'Notifications are disabled'),
                    value: _notificationsEnabled,
                    onChanged: (value) async {
                      setState(() => _notificationsEnabled = value);
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('notifications_enabled', value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  
  void _showLanguageSelector(String userType) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Select ${userType == 'doctor' ? 'Doctor' : 'Patient'} Language'),
          content: StatefulBuilder(
            builder: (context, setState) {
              final languages = userType == 'doctor' 
                ? ['አማርኛ (Amharic)', 'English', 'Af-Somali (Somali)']
                : ['Af-Somali (Somali)', 'English', 'አማርኛ (Amharic)'];
              
              String? selectedLang = userType == 'doctor' ? _defaultDoctorLang : _defaultPatientLang;
              
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: languages.map((lang) {
                  final isSelected = selectedLang == lang;
                  return RadioListTile<String>(
                    title: Text(lang),
                    value: lang,
                    groupValue: selectedLang,
                    onChanged: (value) async {
                      if (value != null) {
                        setState(() => selectedLang = value);
                        final prefs = await SharedPreferences.getInstance();
                        if (userType == 'doctor') {
                          await prefs.setString('default_doctor_lang', value);
                          setState(() => _defaultDoctorLang = value);
                        } else {
                          await prefs.setString('default_patient_lang', value);
                          setState(() => _defaultPatientLang = value);
                        }
                      }
                    },
                  );
                }).toList(),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('About'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Healthcare Voice Translator AI',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text('Version: 1.0.0'),
              SizedBox(height: 8),
              Text(
                'An AI-powered real-time medical translation application designed to bridge communication gaps between healthcare providers and patients speaking different languages.',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text(
                'Supported Languages:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text('• Amharic (አማርኛ)'),
              Text('• Somali (Af-Somali)'),
              SizedBox(height: 16),
              Text(
                '© 2024 Healthcare Translator',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xffF3F6F8),
      appBar: AppBar(
        backgroundColor: const Color(0xff1976A5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => MyHomePage(title: 'Healthcare Translator')),
              (route) => false,
            );
          },
        ),
        title: const Text(
          'Languages',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xff1976A5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Healthcare Translator',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'AI-Powered Medical Translation',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('Home'),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => MyHomePage(title: 'Healthcare Translator')),
                  (route) => false,
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                _showSettingsDialog();
              },
            ),
            ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('About'),
              onTap: () {
                Navigator.pop(context);
                _showAboutDialog();
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [

              const SizedBox(height: 10),

              const Text(
                "Choose Languages",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xff1F2937),
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                "Select who speaks which language",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),

              const SizedBox(height: 35),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xff1976A5),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 55,
                      width: 55,
                      decoration: BoxDecoration(
                        color: const Color(0xff2C8DBA),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Text(
                          doctorCode,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Doctor speaks:",
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          doctorLang,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        Text(
                          doctorLangSub,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: swapLanguages,
                child: Container(
                  height: 55,
                  width: 55,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.2),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.swap_vert,
                    size: 28,
                    color: Color(0xff1976A5),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xff17A37E),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 55,
                      width: 55,
                      decoration: BoxDecoration(
                        color: const Color(0xff4CC6A5),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Text(
                          patientCode,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),

                    const SizedBox(width: 15),

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Patient hears:",
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          patientLang,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),

                        Text(
                          patientLangSub,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xffE7EEF4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lightbulb_outline, color: Colors.grey),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Medical terms translated accurately in real-time",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1976A5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TranslationSessionPage(
                          doctorLang: doctorLang,
                          doctorCode: doctorCode,
                          patientLang: patientLang,
                          patientCode: patientCode,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    "Start New Session",
                    style: TextStyle(
                      fontSize: 16, 
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
