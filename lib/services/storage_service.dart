import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import '../models/sms_settings.dart';

class StorageService {
  static const String _settingsKey = 'sms_settings';
  static const platform = MethodChannel('com.example.sms_forwarder_app/sms');

  Future<void> saveSettings(SmsSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final settingsMap = settings.toMap();
    
    // Convert selectedHeaders to JSON string
    final headersJson = settingsMap['selectedHeaders'] != null 
        ? _mapToJsonString(settingsMap['selectedHeaders'] as Map<String, dynamic>)
        : '{}';
        
    final enhancedMap = {
      'fromNumber': settingsMap['fromNumber'],
      'toNumber': settingsMap['toNumber'],
      'isActive': settingsMap['isActive'],
      'selectedHeaders': headersJson,
    };
    
    await prefs.setString(_settingsKey, _mapToJsonString(enhancedMap));
    
    // Also save to native storage
    await saveSelectedHeadersToNative(settings.selectedHeaders);
    await saveFromNumberToNative(settings.fromNumber);
    
    // Also save the forward number to native if provided
    if (settings.toNumber.isNotEmpty) {
      try {
        await platform.invokeMethod('saveForwardNumber', {
          'forwardNumber': settings.toNumber
        });
        print('Forward number saved to native storage: ${settings.toNumber}');
      } catch (e) {
        print('Error saving forward number to native: $e');
      }
    }
  }

  Future<SmsSettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsString = prefs.getString(_settingsKey);
    
    if (settingsString != null) {
      try {
        final map = _jsonStringToMap(settingsString);
        
        // Parse selectedHeaders
        Map<String, bool> selectedHeaders = {};
        if (map['selectedHeaders'] != null) {
          final headersMap = _jsonStringToMap(map['selectedHeaders'] as String);
          headersMap.forEach((key, value) {
            selectedHeaders[key] = value == 'true';
          });
        } else {
          selectedHeaders = SmsSettings.getDefaultHeaders();
        }
        
        return SmsSettings(
          fromNumber: map['fromNumber'] ?? '',
          toNumber: map['toNumber'] ?? '',
          isActive: map['isActive']?.toString().toLowerCase() == 'true',
          selectedHeaders: selectedHeaders,
        );
      } catch (e) {
        print('Error parsing settings: $e');
      }
    }
    
    return SmsSettings(
      fromNumber: '', 
      toNumber: '', 
      isActive: false,
      selectedHeaders: SmsSettings.getDefaultHeaders(),
    );
  }

  Future<void> saveSelectedHeadersToNative(Map<String, bool> headers) async {
    try {
      // Convert headers to JSON string
      final headersJson = _mapToJsonString(headers);
      
      await platform.invokeMethod('saveSelectedHeaders', {
        'headersJson': headersJson
      });
      print('Headers saved to native storage');
    } catch (e) {
      print('Error saving headers to native: $e');
    }
  }

  Future<void> saveFromNumberToNative(String fromNumber) async {
    try {
      await platform.invokeMethod('saveFromNumber', {
        'fromNumber': fromNumber
      });
      print('From number saved to native storage: $fromNumber');
    } catch (e) {
      print('Error saving from number to native: $e');
    }
  }

  String _mapToJsonString(Map<String, dynamic> map) {
    final entries = map.entries.map((e) => '"${e.key}":"${e.value}"').join(',');
    return '{$entries}';
  }

  Map<String, dynamic> _jsonStringToMap(String jsonString) {
    final cleaned = jsonString.replaceAll('{', '').replaceAll('}', '');
    final pairs = cleaned.split(',');
    
    final Map<String, dynamic> result = {};
    
    for (final pair in pairs) {
      final keyValue = pair.split(':');
      if (keyValue.length == 2) {
        final key = keyValue[0].trim().replaceAll('"', '');
        var value = keyValue[1].trim().replaceAll('"', '');
        
        result[key] = value;
      }
    }
    
    return result;
  }
}