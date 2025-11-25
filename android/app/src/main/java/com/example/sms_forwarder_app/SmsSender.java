package com.example.sms_forwarder_app;

import android.content.Context;
import android.telephony.SmsManager;
import android.util.Log;
import io.flutter.plugin.common.MethodChannel;

public class SmsSender {
    private static final String TAG = "SmsSender";
    private final Context context;
    private final MethodChannel.Result result;

    public SmsSender(Context context, MethodChannel.Result result) {
        this.context = context;
        this.result = result;
    }

    public void sendSms(String phoneNumber, String message) {
        try {
            SmsManager smsManager = SmsManager.getDefault();
            smsManager.sendTextMessage(phoneNumber, null, message, null, null);
            Log.d(TAG, "SMS sent to: " + phoneNumber);
            result.success("SMS sent successfully");
        } catch (Exception e) {
            Log.e(TAG, "Failed to send SMS: " + e.getMessage());
            result.error("SMS_FAILED", "Failed to send SMS", e.getMessage());
        }
    }
}