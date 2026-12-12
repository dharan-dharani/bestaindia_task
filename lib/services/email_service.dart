import 'dart:convert';

import 'package:http/http.dart' as http;

class EmailService {
  static const String _apiUrl =
      'https://api.emailjs.com/api/v1.0/email/send';

  /// EmailJS configuration - replace these with your own values from the
  /// EmailJS dashboard. The public key is safe to expose client-side.
  static const String serviceId = 'service_ily05tw';
  static const String templateId = 'template_gjzxwnq';
  static const String publicKey = 'D0-PRRa9dlgqmea5J';

  static Future<bool> sendOTP({
    required String toEmail,
    required String otp,
    required String expiryMinutes,
  }) async {
    final body = jsonEncode({
      'service_id': serviceId,
      'template_id': templateId,
      'user_id': publicKey,
      'template_params': {
        'to_email': toEmail,
        'otp': otp,
        'expiry': expiryMinutes,
      },
    });

    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}
