import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import '../models/applicant.dart';

class PdfService {
  static const String _folderName = 'CrewBella';
  static const int _maxStoredFiles = 10; // Maximum number of PDF files to keep

  // Cleanup old PDF files
  static Future<void> _cleanupOldFiles() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final String path = '${directory.path}/$_folderName';
      final dir = Directory(path);

      if (await dir.exists()) {
        final files = await dir
            .list()
            .where((f) => f.path.endsWith('.pdf'))
            .toList();
        files.sort(
          (a, b) => b.statSync().modified.compareTo(a.statSync().modified),
        );

        // Delete older files if we have more than _maxStoredFiles
        if (files.length > _maxStoredFiles) {
          for (var i = _maxStoredFiles; i < files.length; i++) {
            await files[i].delete();
          }
        }
      }
    } catch (e) {
      print('Error cleaning up old PDF files: $e');
    }
  }

  // Generate PDF for a single application
  static Future<File> generateApplicationPdf(Applicant applicant) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Crew Bella - Application Details',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              _buildInfoSection('Job Details', [
                'Position: ${applicant.jobTitle}',
                'Applied On: ${_formatDateTime(applicant.appliedAt)}',
              ]),
              pw.SizedBox(height: 20),
              _buildInfoSection('Applicant Information', [
                'Name: ${applicant.name}',
                'Email: ${applicant.email}',
                'Experience: ${applicant.experience}',
                'Available From: ${_formatDateTime(applicant.availability)}',
              ]),
            ],
          );
        },
      ),
    );

    await _cleanupOldFiles(); // Cleanup old files before generating new one

    final directory = await getApplicationDocumentsDirectory();
    final String path = '${directory.path}/$_folderName';
    await Directory(path).create(recursive: true);

    final String fileName =
        'application_${applicant.name.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('$path/$fileName');

    try {
      await file.writeAsBytes(await pdf.save());
      print('PDF generated successfully: ${file.path}');
      return file;
    } catch (e) {
      print('Error generating PDF: $e');
      rethrow;
    }
  }

  // Generate PDF for all applications
  static Future<File> generateAllApplicationsPdf(
    List<Applicant> applicants,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text(
                  'Crew Bella - All Applications',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: [
                  'Name',
                  'Role',
                  'Experience',
                  'Availability',
                  'Applied On',
                ],
                data: applicants
                    .map(
                      (app) => [
                        app.name,
                        app.jobTitle,
                        app.experience,
                        _formatDateTime(app.availability),
                        _formatDateTime(app.appliedAt),
                      ],
                    )
                    .toList(),
              ),
            ],
          );
        },
      ),
    );

    await _cleanupOldFiles(); // Cleanup old files before generating new one

    final directory = await getApplicationDocumentsDirectory();
    final String path = '${directory.path}/$_folderName';
    await Directory(path).create(recursive: true);

    final String fileName =
        'all_applications_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File('$path/$fileName');

    try {
      await file.writeAsBytes(await pdf.save());
      print('PDF generated successfully: ${file.path}');
      return file;
    } catch (e) {
      print('Error generating PDF: $e');
      rethrow;
    }
  }

  static String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute}';
  }

  static pw.Widget _buildInfoSection(String title, List<String> items) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        ...items.map(
          (item) => pw.Text(item, style: const pw.TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}
