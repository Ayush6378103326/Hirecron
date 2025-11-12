import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

class WhatsappService {
  static const String _phone = '+916378103326';

  static Future<void> sendPdf(String pdfPath, String message) async {
    try {
      // Validate file exists
      final file = File(pdfPath);
      if (!await file.exists()) {
        throw 'PDF file not found at: $pdfPath';
      }
      // First try system share sheet as it's most reliable
      print("📤 Attempting to share PDF via system sheet...");
      try {
        await Share.shareXFiles(
          [XFile(pdfPath)],
          text: message,
          subject: 'Job Application',
        );
        print("✅ Opened system share sheet successfully");
        return;
      } catch (e) {
        print("⚠️ System share failed: $e");
      }

      // If system share fails, try WhatsApp specific methods
      if (Platform.isAndroid) {
        print("📱 Attempting direct WhatsApp share on Android...");
        final encodedMessage = Uri.encodeComponent(message);

        // Try newer WhatsApp Business API format
        final whatsappUri = Uri.parse(
          'https://api.whatsapp.com/send?phone=${_phone.replaceAll('+', '')}&text=$encodedMessage',
        );

        if (await canLaunchUrl(whatsappUri)) {
          final launched = await launchUrl(
            whatsappUri,
            mode: LaunchMode.externalApplication,
          );
          if (launched) {
            print("✅ WhatsApp launched via API successfully");
            return;
          }
        }

        // Fallback to traditional scheme
        final fallbackUri = Uri.parse(
          'whatsapp://send?phone=$_phone&text=$encodedMessage',
        );

        if (await canLaunchUrl(fallbackUri)) {
          final launched = await launchUrl(
            fallbackUri,
            mode: LaunchMode.externalApplication,
          );
          if (launched) {
            print("✅ WhatsApp launched via fallback successfully");
            return;
          }
        }
      }

      // If all WhatsApp methods fail, try email
      print("📧 WhatsApp sharing failed, trying email...");
      await _fallbackToEmail(message);
    } catch (e) {
      print("❌ Error in sharing process: $e");
      // Final fallback - show the error
      rethrow;
    }
  }

  static Future<void> _fallbackToEmail(String message) async {
    try {
      final uri = Uri.parse('mailto:?subject=Job Application&body=$message');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        print("✅ Opened email client as fallback.");
      } else {
        throw 'No sharing options available';
      }
    } catch (e) {
      print("❌ Error in email fallback: $e");
      rethrow;
    }
  }
}
