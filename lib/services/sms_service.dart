// sms_service.dart - Updated version
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/services.dart';

class SmsMessage {
  final String? address;
  final String? body;
  final int? date;

  SmsMessage({
    this.address,
    this.body,
    this.date,
  });

  @override
  String toString() {
    return 'SmsMessage{address: $address, body: $body, date: $date}';
  }
}

class SmsService {
  static const platform = MethodChannel('com.example.sms_forwarder_app/sms');

  Future<bool> requestSmsPermissions() async {
    final status = await Permission.sms.request();
    return status.isGranted;
  }

  Future<bool> hasSmsPermissions() async {
    final status = await Permission.sms.status;
    return status.isGranted;
  }

  Future<void> sendSms(String to, String message) async {
    try {
      // Use method channel to send actual SMS
      await platform.invokeMethod('sendSms', {
        'phoneNumber': to,
        'message': message
      });
      
      print('SMS sent successfully to $to');
    } on PlatformException catch (e) {
      print('Error sending SMS: ${e.message}');
      throw Exception('Failed to send SMS: ${e.message}');
    }
  }
}