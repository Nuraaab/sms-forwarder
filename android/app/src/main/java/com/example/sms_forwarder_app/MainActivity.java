package com.example.sms_forwarder_app;

import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;
import android.content.SharedPreferences;
import android.util.Log;
import android.view.WindowManager;

public class MainActivity extends FlutterActivity {
    private static final String SMS_CHANNEL = "com.example.sms_forwarder_app/sms";
    private static final String SECURITY_CHANNEL = "com.example.sms_forwarder_app/security";
    private static final String TAG = "MainActivity";

    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        
        // Method Channel for communication with Flutter - SMS
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), SMS_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    switch (call.method) {
                        case "sendSms":
                            String phoneNumber = call.argument("phoneNumber");
                            String message = call.argument("message");
                            
                            if (phoneNumber != null && message != null) {
                                new SmsSender(this, result).sendSms(phoneNumber, message);
                            } else {
                                result.error("INVALID_ARGUMENTS", "Phone number or message is null", null);
                            }
                            break;
                            
                        case "saveForwardNumber":
                            String forwardNumber = call.argument("forwardNumber");
                            saveForwardNumber(forwardNumber);
                            result.success("Forward number saved");
                            break;
                            
                        case "saveSelectedHeaders":
                            String headersJson = call.argument("headersJson");
                            saveSelectedHeaders(headersJson);
                            result.success("Headers saved");
                            break;
                            
                        case "saveFromNumber":
                            String fromNumber = call.argument("fromNumber");
                            saveFromNumber(fromNumber);
                            result.success("From number saved");
                            break;
                            
                        default:
                            result.notImplemented();
                    }
                });
        
        // Method Channel for Security
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), SECURITY_CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    switch (call.method) {
                        case "setSecureFlag":
                            Boolean secure = call.argument("secure");
                            setSecureFlag(secure != null ? secure : false);
                            result.success("Secure flag set");
                            break;
                            
                        case "isDebugMode":
                            result.success(false); // Always return false for release
                            break;
                            
                        default:
                            result.notImplemented();
                    }
                });
    }
    
    private void setSecureFlag(boolean secure) {
        if (secure) {
            getWindow().setFlags(WindowManager.LayoutParams.FLAG_SECURE,
                               WindowManager.LayoutParams.FLAG_SECURE);
        } else {
            getWindow().clearFlags(WindowManager.LayoutParams.FLAG_SECURE);
        }
    }
    
    private void saveForwardNumber(String forwardNumber) {
        SharedPreferences prefs = getSharedPreferences("sms_settings", MODE_PRIVATE);
        SharedPreferences.Editor editor = prefs.edit();
        
        // Clean the phone number before saving
        if (forwardNumber != null) {
            forwardNumber = forwardNumber.replaceAll("[^0-9+]", "");
        }
        
        editor.putString("forward_number", forwardNumber);
        editor.apply();
        
        Log.d(TAG, "Forward number saved: " + forwardNumber);
    }
    
    private void saveSelectedHeaders(String headersJson) {
        SharedPreferences prefs = getSharedPreferences("sms_settings", MODE_PRIVATE);
        SharedPreferences.Editor editor = prefs.edit();
        editor.putString("selected_headers", headersJson);
        editor.apply();
        
        Log.d(TAG, "Headers saved: " + headersJson);
    }
    
    private void saveFromNumber(String fromNumber) {
        SharedPreferences prefs = getSharedPreferences("sms_settings", MODE_PRIVATE);
        SharedPreferences.Editor editor = prefs.edit();
        
        // Clean the phone number before saving
        if (fromNumber != null) {
            fromNumber = fromNumber.replaceAll("[^0-9+]", "");
        }
        
        editor.putString("from_number", fromNumber);
        editor.apply();
        
        Log.d(TAG, "From number saved: " + fromNumber);
    }
}