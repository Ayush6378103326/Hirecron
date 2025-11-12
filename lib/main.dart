import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'dart:convert';

// ✅ Change this to your local system's IP address
// Example: "http://192.168.1.5:5000"
const API_BASE_URL = "http://192.168.1.33:5000";

// Top-level function that will be called by the alarm manager
@pragma('vm:entry-point')
void backgroundCallback() async {
  try {
    final uri = Uri.parse('$API_BASE_URL/api/cron/run');
    final resp = await http.get(uri);
    print('Background sync → ${resp.statusCode}');
  } catch (e) {
    print('Background sync failed: $e');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize alarm manager
  await AndroidAlarmManager.initialize();

  // Schedule the background task to run every 12 hours
  // Using alarmId = 0
  final now = DateTime.now();
  final firstRun = DateTime(now.year, now.month, now.day, 9); // 9 AM
  if (now.isAfter(firstRun)) {
    firstRun.add(
      const Duration(days: 1),
    ); // If past 9 AM, schedule for tomorrow
  }

  await AndroidAlarmManager.periodic(
    const Duration(hours: 12),
    0, // Unique alarm ID
    backgroundCallback,
    exact: true,
    wakeup: true,
    rescheduleOnReboot: true,
    startAt: firstRun,
  );

  runApp(const CrewBellaApp());
}

class CrewBellaApp extends StatelessWidget {
  const CrewBellaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crew Bella Prototype',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.purple,
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      home: const ApplicationFormScreen(),
    );
  }
}

class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({super.key});

  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();

  bool isSubmitting = false;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSubmitting = true);

    try {
      final response = await http.post(
        Uri.parse('$API_BASE_URL/api/applications/submit'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': _nameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim(),
          'position': _positionController.text.trim(),
        }),
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("✅ Application submitted successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        _nameController.clear();
        _emailController.clear();
        _phoneController.clear();
        _positionController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Failed: ${response.body}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("⚠️ Error: $e")));
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Future<void> _triggerManualBackendCron() async {
    try {
      final response = await http.get(Uri.parse('$API_BASE_URL/api/cron/run'));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Backend cron run → ${response.statusCode}"),
          backgroundColor: response.statusCode == 200
              ? Colors.green
              : Colors.orange,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error running cron: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Crew Bella Form"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Name"),
                validator: (value) => value!.isEmpty ? "Enter name" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (value) => value!.isEmpty ? "Enter email" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: "Phone"),
                validator: (value) => value!.isEmpty ? "Enter phone" : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _positionController,
                decoration: const InputDecoration(labelText: "Position"),
                validator: (value) => value!.isEmpty ? "Enter position" : null,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: isSubmitting ? null : _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Submit Application",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _triggerManualBackendCron,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text(
                  "Test Backend Auto Send Now",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
