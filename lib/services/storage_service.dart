import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/applicant.dart';
import '../models/job_posting.dart';

class StorageService {
  static const String _jobsKey = 'jobs';
  static const String _applicantsKey = 'applicants';

  // Initialize default job postings
  static Future<void> initializeDefaultJobs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_jobsKey)) {
      final defaultJobs = [
        JobPosting(
          id: '1',
          title: 'Camera Assistant',
          location: 'Mumbai, Maharashtra',
          description:
              'Looking for an experienced camera assistant for feature film projects.',
        ),
        JobPosting(
          id: '2',
          title: 'Makeup Artist',
          location: 'Mumbai, Maharashtra',
          description:
              'Professional makeup artist needed for TV series and commercials.',
        ),
        JobPosting(
          id: '3',
          title: 'Lighting Technician',
          location: 'Pune, Maharashtra',
          description: 'Experienced lighting technician for commercial shoots.',
        ),
        JobPosting(
          id: '4',
          title: 'Production Coordinator',
          location: 'Mumbai, Maharashtra',
          description:
              'Organized individual needed to coordinate production activities.',
        ),
      ];

      await prefs.setString(
        _jobsKey,
        jsonEncode(defaultJobs.map((job) => job.toJson()).toList()),
      );
    }
  }

  // Get all job postings
  static Future<List<JobPosting>> getJobs() async {
    final prefs = await SharedPreferences.getInstance();
    final jobsJson = prefs.getString(_jobsKey) ?? '[]';
    final List<dynamic> jobsList = jsonDecode(jobsJson);
    return jobsList.map((job) => JobPosting.fromJson(job)).toList();
  }

  // Get all applicants
  static Future<List<Applicant>> getApplicants() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final applicantsJson = prefs.getString(_applicantsKey) ?? '[]';
      final List<dynamic> applicantsList = jsonDecode(applicantsJson);

      List<Applicant> validApplicants = [];
      for (var app in applicantsList) {
        try {
          if (app is Map<String, dynamic>) {
            final applicant = Applicant.fromJson(app);
            // Only add if all required fields are non-empty
            if (applicant.name.isNotEmpty &&
                applicant.email.isNotEmpty &&
                applicant.experience.isNotEmpty &&
                applicant.jobId.isNotEmpty &&
                applicant.jobTitle.isNotEmpty) {
              validApplicants.add(applicant);
            }
          }
        } catch (e) {
          print('Error parsing applicant: $e');
          continue;
        }
      }
      return validApplicants;
    } catch (e) {
      print('Error getting applicants: $e');
      return [];
    }
  } // Save new applicant

  static Future<void> saveApplicant(Applicant applicant) async {
    final prefs = await SharedPreferences.getInstance();
    final applicants = await getApplicants();
    applicants.add(applicant);
    await prefs.setString(
      _applicantsKey,
      jsonEncode(applicants.map((app) => app.toJson()).toList()),
    );
  }

  // Get job by ID
  static Future<JobPosting?> getJobById(String id) async {
    final jobs = await getJobs();
    try {
      return jobs.firstWhere((job) => job.id == id);
    } catch (e) {
      return null;
    }
  }
}
