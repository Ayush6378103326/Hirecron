import 'dart:io';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import '../models/applicant.dart';
import 'pdf_service.dart';

class EmailService {
  static Future<void> sendApplicationsSummary(
    List<Applicant> applicants,
  ) async {
    final File pdfFile = await PdfService.generateAllApplicationsPdf(
      applicants,
    );

    final Email email = Email(
      body:
          'Please find attached the latest applicants report from Crew Bella.',
      subject: 'Crew Bella - Applicants Report',
      attachmentPaths: [pdfFile.path],
      isHTML: false,
    );

    try {
      await FlutterEmailSender.send(email);
    } catch (e) {
      throw 'Could not send email: $e';
    }
  }
}
