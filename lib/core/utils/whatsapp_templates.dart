import 'package:url_launcher/url_launcher.dart';

class WhatsAppTemplates {
  static Future<void> launchWhatsApp(String whatsappDigits, String message) async {
     final url = Uri.parse('https://wa.me/$whatsappDigits?text=${Uri.encodeComponent(message)}');
     if (await canLaunchUrl(url)) {
       await launchUrl(url);
     } else {
       throw Exception('Could not launch WhatsApp');
     }
  }

  static String renewalReminder(String customerName, String stampingNumber, String validUntil, String branchName) {
    return '''Hello $customerName,
This is a gentle reminder from $branchName that your weighing machine stamping (#$stampingNumber) is due for renewal on $validUntil.
Please contact us to arrange for a renewal service.''';
  }

  static String warrantyStatus(String itemName, String warrantyEndDate) {
    return '''Warranty Status Update:
Your $itemName is covered under warranty until $warrantyEndDate.
If you have any issues, please let us know!''';
  }
}
