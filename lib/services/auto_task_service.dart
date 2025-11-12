import 'dart:async';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';
import '../services/whatsapp_service.dart';
import '../models/applicant.dart';
import 'dart:io';

class AutoTaskService {
  static Timer? _timer;

  static void startPeriodicTask() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _runAutoTask());
  }

  static Future<void> _runAutoTask() async {
    print('Auto task running at: ${DateTime.now()}');
    try {
      final applicants = await StorageService.getApplicants();
      if (applicants.isEmpty) {
        print('No applicants found');
        return;
      }

      final latestApplicant = _findLatestValidApplicant(applicants);
      if (latestApplicant == null) {
        print('No valid applicant found');
        return;
      }

      await _processSingleApplicant(latestApplicant);
    } catch (e, stackTrace) {
      print('Error in auto task: $e');
      print('Stack trace: $stackTrace');
    }
  }

  static Applicant? _findLatestValidApplicant(List<Applicant> applicants) {
    for (var i = applicants.length - 1; i >= 0; i--) {
      final applicant = applicants[i];
      if (_isValidApplicant(applicant)) {
        return applicant;
      }
    }
    return null;
  }

  static bool _isValidApplicant(Applicant applicant) {
    return applicant.name.isNotEmpty &&
        applicant.email.isNotEmpty &&
        applicant.experience.isNotEmpty &&
        applicant.jobId.isNotEmpty &&
        applicant.jobTitle.isNotEmpty;
  }

  static Future<void> _processSingleApplicant(Applicant applicant) async {
    try {
      print('Processing ${applicant.name}...');
      final pdfFile = await PdfService.generateApplicationPdf(applicant);

      if (await pdfFile.exists()) {
        final message =
            'Auto-send: Application from ${applicant.name} for ${applicant.jobTitle}';
        await WhatsappService.sendPdf(pdfFile.path, message);
        print('Successfully processed ${applicant.name}');
      } else {
        throw 'PDF generation failed';
      }
    } catch (e) {
      print('Error processing ${applicant.name}: $e');
      rethrow;
    }
  }

  static void stopPeriodicTask() {
    _timer?.cancel();
    _timer = null;
  }
}
