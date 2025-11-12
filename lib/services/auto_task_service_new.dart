import 'dart:async';
import '../services/storage_service.dart';
import '../services/pdf_service.dart';
import '../services/whatsapp_service.dart';
import '../models/applicant.dart';

class AutoTaskService {
  static Timer? _timer;

  static void startPeriodicTask() {
    // Cancel any existing timer
    _timer?.cancel();

    // Run every minute for demo
    _timer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _runAutoTask();
    });
  }

  static Future<void> _runAutoTask() async {
    print('Auto task running at: ${DateTime.now()}');
    try {
      // Get latest applicant with validation
      final List<Applicant> applicants = await StorageService.getApplicants();

      if (applicants.isEmpty) {
        print('No applicants found for auto-send task');
        return;
      }

      // Find the latest valid applicant
      Applicant? latestApplicant;
      for (var i = applicants.length - 1; i >= 0; i--) {
        final applicant = applicants[i];
        if (_isValidApplicant(applicant)) {
          latestApplicant = applicant;
          break;
        }
      }

      if (latestApplicant == null) {
        print('No valid applicant found with all required fields');
        return;
      }

      print('Processing applicant: ${latestApplicant.name}');
      await _processSingleApplicant(latestApplicant);
    } catch (e, stackTrace) {
      print('Error in auto task: $e');
      print('Stack trace: $stackTrace');
    }
  }

  static bool _isValidApplicant(Applicant applicant) {
    return applicant.name.isNotEmpty &&
        applicant.jobTitle.isNotEmpty &&
        applicant.email.isNotEmpty &&
        applicant.experience.isNotEmpty &&
        applicant.jobId.isNotEmpty;
  }

  static Future<void> _processSingleApplicant(Applicant applicant) async {
    try {
      print('Generating PDF...');
      final pdfFile = await PdfService.generateApplicationPdf(applicant);

      print('Checking PDF file...');
      if (await pdfFile.exists()) {
        print('PDF generated successfully at: ${pdfFile.path}');
        final message =
            'Auto-send: Application from ${applicant.name} for ${applicant.jobTitle}';

        print('Initiating WhatsApp share...');
        await WhatsappService.sendPdf(pdfFile.path, message);
        print('Auto task completed successfully');
      } else {
        throw 'PDF file was not generated successfully';
      }
    } catch (e) {
      print('Error processing application: $e');
      rethrow;
    }
  }

  static void stopPeriodicTask() {
    _timer?.cancel();
    _timer = null;
  }
}
