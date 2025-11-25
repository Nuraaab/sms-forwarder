package com.example.sms_forwarder_app;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import android.telephony.SmsMessage;
import android.util.Log;

public class SmsReceiver extends BroadcastReceiver {
    private static final String TAG = "SmsReceiver";

    @Override
    public void onReceive(Context context, Intent intent) {
        Log.d(TAG, "SMS received in native receiver");
        
        if (intent.getAction().equals("android.provider.Telephony.SMS_RECEIVED")) {
            Bundle bundle = intent.getExtras();
            if (bundle != null) {
                try {
                    Object[] pdus = (Object[]) bundle.get("pdus");
                    if (pdus != null) {
                        StringBuilder fullMessage = new StringBuilder();
                        String senderNumber = null;
                        
                        for (Object pdu : pdus) {
                            SmsMessage smsMessage = SmsMessage.createFromPdu((byte[]) pdu);
                            String messageBody = smsMessage.getMessageBody();
                            String currentSender = smsMessage.getOriginatingAddress();
                            
                            if (senderNumber == null) {
                                senderNumber = currentSender;
                            }
                            
                            if (messageBody != null) {
                                fullMessage.append(messageBody);
                            }
                            
                            Log.d(TAG, "SMS from: " + currentSender + ", body: " + messageBody);
                        }
                        
                        String completeMessage = fullMessage.toString();
                        Log.d(TAG, "Complete reconstructed message: " + completeMessage);
                        
                        // Start a service to handle the SMS forwarding
                        Intent serviceIntent = new Intent(context, SmsForwarderService.class);
                        serviceIntent.putExtra("sender", senderNumber);
                        serviceIntent.putExtra("message", completeMessage);
                        context.startService(serviceIntent);
                    }
                } catch (Exception e) {
                    Log.e(TAG, "Error processing SMS: " + e.getMessage());
                }
            }
        }
    }
}