import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:healthcare_translater_app/views/home/language_picker_page.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? _username;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // Settings state variables
  double _speechRate = 1.0;
  String _defaultDoctorLang = 'አማርኛ';
  String _defaultPatientLang = 'Af-Somali';
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _checkAuthentication();
    _loadUserInfo();
  }

  Future<void> _checkAuthentication() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    
    if (!isLoggedIn && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username');
      _speechRate = prefs.getDouble('speech_rate') ?? 1.0;
      _defaultDoctorLang = prefs.getString('default_doctor_lang') ?? 'አማርኛ';
      _defaultPatientLang = prefs.getString('default_patient_lang') ?? 'Af-Somali';
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    });
  }

  Future<void> _logout() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('is_logged_in', false);
                if (mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                }
              },
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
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
      appBar: AppBar(
        backgroundColor: const Color(0xff1976A5),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text(
          'Healthcare Translator',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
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
                Navigator.pop(context);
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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1E73BE), // Top blue
              Color(0xFFD9E4F6), // Bottom lighter blue
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.medical_services,
                      color: Color(0xFF1E73BE),
                      size: 60,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.mic, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
            SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 0.0, 0.0, 0.0),
              child: Center(
                child: Text(
                  "Real Time speech Translater For Health Center.",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Real-Time Medical Speech Translation",
              style: TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4),
            Text(
              "Amharic ↔ Af-Somali",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            if (_username != null) ...[
              SizedBox(height: 20),
              Text(
                "Welcome, $_username!",
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ],
            SizedBox(height: 50),
            SizedBox(
              width: 200,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed((context), '/select_languages');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Color(0xFF1E73BE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  "Get Started",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
