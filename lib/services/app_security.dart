import 'package:flutter/services.dart';

class AppSecurity {
  static const platform = MethodChannel('com.example.sms_forwarder_app/security');
  
  // Method to prevent screenshot in sensitive screens
  static Future<void> preventScreenshot() async {
    try {
      await platform.invokeMethod('setSecureFlag', {'secure': true});
    } on PlatformException catch (e) {
      print('Failed to prevent screenshot: ${e.message}');
    }
    
    // Also lock orientation for additional security
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
  
  // Method to allow screenshot
  static Future<void> allowScreenshot() async {
    try {
      await platform.invokeMethod('setSecureFlag', {'secure': false});
    } on PlatformException catch (e) {
      print('Failed to allow screenshot: ${e.message}');
    }
    
    // Reset to default orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
  
  // Method to check if app is being debugged
  static Future<bool> isDebugMode() async {
    try {
      final bool result = await platform.invokeMethod('isDebugMode');
      return result;
    } on PlatformException {
      return false;
    }
  }
}