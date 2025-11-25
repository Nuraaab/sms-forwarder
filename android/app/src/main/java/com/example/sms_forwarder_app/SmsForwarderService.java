package com.example.sms_forwarder_app;

import android.app.Service;
import android.content.Intent;
import android.os.IBinder;
import android.util.Log;
import android.telephony.SmsManager;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;
import java.util.regex.Pattern;
import java.util.regex.Matcher;
import org.json.JSONObject;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.Locale;

public class SmsForwarderService extends Service {
    private static final String TAG = "SmsForwarderService";
    private final ExecutorService executor = Executors.newSingleThreadExecutor();

    // Credit keywords to identify credit transactions
    private static final String[] CREDIT_KEYWORDS = {
        "credited", "received", "credit", "deposited", "deposit"
    };

    // Debit keywords to exclude
    private static final String[] DEBIT_KEYWORDS = {
        "debited", "withdrawn", "debit", "withdrawal", "sent", "paid", "purchase"
    };

    // Amharic credit keywords
    private static final String[] AMHARIC_CREDIT_KEYWORDS = {
        "ተቀብለዋል", "ደርሷል", "ገቢ"
    };

    // Amharic debit keywords
    private static final String[] AMHARIC_DEBIT_KEYWORDS = {
        "ወጪ", "ተከፍሏል", "ወጪዎች"
    };

    @Override
    public IBinder onBind(Intent intent) {
        return null;
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent != null) {
            String sender = intent.getStringExtra("sender");
            String message = intent.getStringExtra("message");
            
            if (sender != null && message != null) {
                executor.execute(() -> processAndForwardSms(sender, message));
            }
        }
        
        return START_NOT_STICKY;
    }

    private void processAndForwardSms(String sender, String message) {
        try {
            Log.d(TAG, "Processing SMS from: " + sender);
            Log.d(TAG, "Complete message: " + message);
            
            // Check if this is a target message based on user-selected headers AND is a credit transaction
            if (isTargetMessage(message, sender) && isCreditTransaction(message)) {
                Log.d(TAG, "Credit transaction detected, extracting details...");
                
                // Extract transaction details
                TransactionDetails details = extractTransactionDetails(message, sender);
                
                if (details.isValid()) {
                    Log.d(TAG, "Transaction details extracted successfully");
                    
                    // Get the forward number from SharedPreferences
                    String forwardNumber = getForwardNumber();
                    Log.d(TAG, "Forward number from storage: " + forwardNumber);
                    
                    if (forwardNumber != null && !forwardNumber.isEmpty()) {
                        // Clean the phone number (remove spaces, dashes, etc.)
                        forwardNumber = forwardNumber.replaceAll("[^0-9+]", "");
                        
                        // Create formatted forward message
                        String forwardMessage = formatForwardMessage(details);
                        Log.d(TAG, "Attempting to send to: " + forwardNumber);
                        Log.d(TAG, "Formatted message: " + forwardMessage);
                        
                        sendSms(forwardNumber, forwardMessage);
                        Log.d(TAG, "Credit transaction forwarded successfully to: " + forwardNumber);
                    } else {
                        Log.w(TAG, "No forward number configured or empty");
                    }
                } else {
                    Log.d(TAG, "Invalid transaction details, skipping forwarding");
                    Log.d(TAG, "Bank: " + details.bankName + ", Amount: " + details.amount + 
                              ", Transaction ID: " + details.transactionId);
                }
            } else {
                Log.d(TAG, "Not a target credit transaction, skipping");
            }
            
        } catch (Exception e) {
            Log.e(TAG, "Error in SMS forwarding: " + e.getMessage(), e);
        } finally {
            stopSelf();
        }
    }

    private boolean isTargetMessage(String message, String sender) {
        if (message == null) return false;
        
        String lowerMessage = message.toLowerCase();
        String lowerSender = sender != null ? sender.toLowerCase() : "";
        
        // Get selected headers from SharedPreferences
        Map<String, Boolean> selectedHeaders = getSelectedHeaders();
        
        // Check if any selected header matches
        for (Map.Entry<String, Boolean> entry : selectedHeaders.entrySet()) {
            if (entry.getValue()) { // If header is selected
                String header = entry.getKey().toLowerCase();
                
                // Check if header matches in message or sender
                if (lowerMessage.contains(header) || lowerSender.contains(header)) {
                    Log.d(TAG, "Matched header: " + entry.getKey());
                    return true;
                }
            }
        }
        
        return false;
    }

    private boolean isCreditTransaction(String message) {
        if (message == null) return false;
        
        String lowerMessage = message.toLowerCase();
        
        // Check for English credit keywords
        boolean hasEnglishCredit = false;
        for (String keyword : CREDIT_KEYWORDS) {
            if (lowerMessage.contains(keyword)) {
                hasEnglishCredit = true;
                break;
            }
        }
        
        // Check for Amharic credit keywords
        boolean hasAmharicCredit = false;
        for (String keyword : AMHARIC_CREDIT_KEYWORDS) {
            if (message.contains(keyword)) {
                hasAmharicCredit = true;
                break;
            }
        }
        
        // Check for debit keywords (exclude if found)
        boolean hasDebitKeyword = false;
        for (String keyword : DEBIT_KEYWORDS) {
            if (lowerMessage.contains(keyword)) {
                hasDebitKeyword = true;
                break;
            }
        }
        
        // Check for Amharic debit keywords
        for (String keyword : AMHARIC_DEBIT_KEYWORDS) {
            if (message.contains(keyword)) {
                hasDebitKeyword = true;
                break;
            }
        }
        
        Log.d(TAG, "Credit check - English: " + hasEnglishCredit + 
                  ", Amharic: " + hasAmharicCredit + 
                  ", Has debit: " + hasDebitKeyword);
        
        return (hasEnglishCredit || hasAmharicCredit) && !hasDebitKeyword;
    }

    private TransactionDetails extractTransactionDetails(String message, String sender) {
        TransactionDetails details = new TransactionDetails();
        details.phoneNumber = sender;
        
        try {
            // Extract bank name
            details.bankName = extractBankName(message);
            
            // Extract amount - handle both English and Amharic
            details.amount = extractAmount(message);
            
            // Extract transaction ID - handle both languages
            details.transactionId = extractTransactionId(message);
            
            // Extract timestamp - handle both formats
            details.timestamp = extractTimestamp(message);
            
            // Extract URL
            details.url = extractUrl(message);
            
            Log.d(TAG, "Extracted details - Bank: " + details.bankName + 
                      ", Amount: " + details.amount + 
                      ", Transaction ID: " + details.transactionId +
                      ", Timestamp: " + details.timestamp +
                      ", URL: " + details.url);
                      
        } catch (Exception e) {
            Log.e(TAG, "Error extracting transaction details: " + e.getMessage());
        }
        
        return details;
    }

    private String extractBankName(String message) {
        String lowerMessage = message.toLowerCase();
        
        // Check for Telebirr in both English and Amharic
        if (lowerMessage.contains("telebirr") || message.contains("ቴሌብር") || message.contains("ኢትዮ ቴሌኮም")) {
            return "Telebirr";
        } else if (lowerMessage.contains("cbe") || lowerMessage.contains("commercial bank of ethiopia")) {
            return "CBE";
        } else if (lowerMessage.contains("bank of abyssinia") || lowerMessage.contains("boa")) {
            return "BOA";
        } else if (lowerMessage.contains("awash bank")) {
            return "Awash Bank";
        } else if (lowerMessage.contains("dashen bank")) {
            return "Dashen Bank";
        } else if (lowerMessage.contains("nib bank")) {
            return "NIB Bank";
        } else if (lowerMessage.contains("abyssinia bank")) {
            return "Abyssinia Bank";
        } else if (lowerMessage.contains("unity bank")) {
            return "Unity Bank";
        }
        
        return "Unknown Bank";
    }

    private String extractAmount(String message) {
        // Pattern for English currency amounts like ETB 1,000.00 or ETB 1000.00
        Pattern pattern = Pattern.compile("(ETB|Birr|\\$|USD)\\s*([0-9,]+(?:\\.[0-9]{2})?)", Pattern.CASE_INSENSITIVE);
        Matcher matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            return matcher.group(1).toUpperCase() + " " + matcher.group(2);
        }
        
        // Pattern for Amharic amounts with "ብር"
        pattern = Pattern.compile("([0-9,]+(?:\\.[0-9]{2})?)\\s*ብር");
        matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            return "ETB " + matcher.group(1);
        }
        
        // Alternative pattern without currency symbol (English)
        pattern = Pattern.compile("([0-9,]+(?:\\.[0-9]{2})?)\\s*(ETB|Birr|USD|\\$)", Pattern.CASE_INSENSITIVE);
        matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            return matcher.group(2).toUpperCase() + " " + matcher.group(1);
        }
        
        // Look for standalone amounts in Amharic context
        pattern = Pattern.compile("([0-9,.]+)\\s*ብር", Pattern.CASE_INSENSITIVE);
        matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            return "ETB " + matcher.group(1);
        }
        
        return "Amount not found";
    }

    private String extractTransactionId(String message) {
        Log.d(TAG, "Extracting transaction ID from message");
        
        // FIRST PRIORITY: Extract transaction ID from URL parameters
        Pattern pattern = Pattern.compile("[?&](trx|transaction|ref|id)=([A-Z0-9]{8,20})", Pattern.CASE_INSENSITIVE);
        Matcher matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            String transactionId = matcher.group(2);
            Log.d(TAG, "Found transaction ID from URL parameter: " + transactionId);
            return transactionId;
        }
        
        // SECOND PRIORITY: English transaction number with label
        pattern = Pattern.compile("(transaction number|transaction no|trx|ref|id|receipt)[\\s:]*([A-Z0-9]{8,20})", Pattern.CASE_INSENSITIVE);
        matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            String transactionId = matcher.group(2);
            Log.d(TAG, "Found transaction ID with English label: " + transactionId);
            return transactionId;
        }
        
        // THIRD PRIORITY: Amharic transaction number pattern
        pattern = Pattern.compile("የሂሳብ እንቅስቃሴ ቁጥርዎ\\s*([A-Z0-9]{8,20})");
        matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            String transactionId = matcher.group(1);
            Log.d(TAG, "Found transaction ID with Amharic label: " + transactionId);
            return transactionId;
        }
        
        // FOURTH PRIORITY: Alternative Amharic pattern
        pattern = Pattern.compile("ቁጥርዎ\\s*([A-Z0-9]{8,20})");
        matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            String transactionId = matcher.group(1);
            Log.d(TAG, "Found transaction ID with Amharic 'ቁጥርዎ': " + transactionId);
            return transactionId;
        }
        
        // FIFTH PRIORITY: Extract from "Ref No" pattern
        pattern = Pattern.compile("Ref No\\s*([A-Z0-9]{8,20})", Pattern.CASE_INSENSITIVE);
        matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            String transactionId = matcher.group(1);
            Log.d(TAG, "Found transaction ID from Ref No: " + transactionId);
            return transactionId;
        }
        
        // SIXTH PRIORITY: Look for standalone transaction IDs
        pattern = Pattern.compile("\\b([A-Z]{2,}[0-9]{2,}[A-Z0-9]*)\\b");
        matcher = pattern.matcher(message.replaceAll("\\s", ""));
        
        while (matcher.find()) {
            String potentialId = matcher.group(1);
            if (potentialId.length() >= 8 && potentialId.length() <= 20) {
                Log.d(TAG, "Found standalone transaction ID: " + potentialId);
                return potentialId;
            }
        }
        
        // SEVENTH PRIORITY: More flexible pattern
        pattern = Pattern.compile("\\b([A-Z0-9]{7,20})\\b");
        matcher = pattern.matcher(message);
        
        String[] contextKeywords = {"received", "credited", "transaction", "number", "ref", "id", "receipt", "የሂሳብ", "ቁጥርዎ"};
        
        while (matcher.find()) {
            String potentialId = matcher.group(1);
            int start = Math.max(0, matcher.start() - 30);
            int end = Math.min(message.length(), matcher.end() + 30);
            String context = message.substring(start, end).toLowerCase();
            
            for (String keyword : contextKeywords) {
                if (context.contains(keyword.toLowerCase()) && 
                    potentialId.matches(".*[A-Z].*") && 
                    potentialId.matches(".*[0-9].*")) {
                    Log.d(TAG, "Found transaction ID in context: " + potentialId);
                    return potentialId;
                }
            }
        }
        
        Log.d(TAG, "No transaction ID found in message");
        return "Transaction ID not found";
    }

    private String extractTimestamp(String message) {
        Log.d(TAG, "Extracting timestamp from message");
        
        // Pattern for dates like 11/11/2025, 2025-11-11, etc.
        Pattern pattern = Pattern.compile("(\\d{1,2}/\\d{1,2}/\\d{4})|(\\d{4}-\\d{1,2}-\\d{1,2})");
        Matcher matcher = pattern.matcher(message);
        
        String date = "";
        if (matcher.find()) {
            date = matcher.group();
        }
        
        // Pattern for time like 16:45:08, 21:06:43, etc.
        pattern = Pattern.compile("(\\d{1,2}:\\d{2}:\\d{2})|(\\d{1,2}:\\d{2})");
        matcher = pattern.matcher(message);
        
        String time = "";
        if (matcher.find()) {
            time = matcher.group();
        }
        
        if (!date.isEmpty() && !time.isEmpty()) {
            String extractedTimestamp = date + " " + time;
            Log.d(TAG, "Found timestamp in message: " + extractedTimestamp);
            return extractedTimestamp;
        } else if (!date.isEmpty()) {
            Log.d(TAG, "Found date in message: " + date);
            return date;
        } else if (!time.isEmpty()) {
            Log.d(TAG, "Found time in message: " + time);
            return time;
        }
        
        // If no timestamp found in message, use current time
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm:ss", Locale.getDefault());
        String currentTime = sdf.format(new Date());
        Log.d(TAG, "Using current time as timestamp: " + currentTime);
        return currentTime;
    }

    private String extractUrl(String message) {
        // Pattern for URLs
        Pattern pattern = Pattern.compile("(https?://[^\\s]+)");
        Matcher matcher = pattern.matcher(message);
        
        if (matcher.find()) {
            return matcher.group(1);
        }
        
        return "No URL available";
    }

    private String formatForwardMessage(TransactionDetails details) {
        StringBuilder message = new StringBuilder();
        message.append("Credit Transaction Alert\n");
        message.append("Bank: ").append(details.bankName).append("\n");
        message.append("Amount: ").append(details.amount).append("\n");
        message.append("Transaction ID: ").append(details.transactionId).append("\n");
        
        // ALWAYS use the "From Number" from user settings instead of the SMS sender
        String fromNumber = getFromNumber();
        if (fromNumber != null && !fromNumber.isEmpty()) {
            message.append("From Number: ").append(fromNumber).append("\n");
        } else {
            // Fallback: if no from number is set, use a placeholder
            message.append("From Number: Not configured\n");
        }
        
        message.append("Timestamp: ").append(details.timestamp).append("\n");
        
        if (!details.url.equals("No URL available")) {
            message.append("Receipt URL: ").append(details.url).append("\n");
        }
        
        message.append("\nVerified Credit Transaction");
        
        return message.toString().trim();
    }

    private Map<String, Boolean> getSelectedHeaders() {
        android.content.SharedPreferences prefs = getSharedPreferences("sms_settings", MODE_PRIVATE);
        String headersJson = prefs.getString("selected_headers", "{}");
        
        Map<String, Boolean> headers = new HashMap<>();
        try {
            JSONObject jsonObject = new JSONObject(headersJson);
            Iterator<String> keys = jsonObject.keys();
            
            while (keys.hasNext()) {
                String key = keys.next();
                boolean value = jsonObject.getBoolean(key);
                headers.put(key, value);
            }
        } catch (Exception e) {
            Log.e(TAG, "Error parsing selected headers: " + e.getMessage());
            // Return only the required headers as default
            headers.put("127", true);
            headers.put("telebirr", true);
            headers.put("ቴሌብር", true);
            headers.put("ኢትዮ ቴሌኮም", true);
            headers.put("cbe", true);
            headers.put("boa", true);
            headers.put("dashenbank", true);
        }
        
        return headers;
    }

    private String getForwardNumber() {
        // Get the forward number from SharedPreferences
        android.content.SharedPreferences prefs = getSharedPreferences("sms_settings", MODE_PRIVATE);
        return prefs.getString("forward_number", "");
    }

    private String getFromNumber() {
        // Get the from number from SharedPreferences
        android.content.SharedPreferences prefs = getSharedPreferences("sms_settings", MODE_PRIVATE);
        String fromNumber = prefs.getString("from_number", "");
        
        // Clean the phone number (remove spaces, dashes, etc.)
        if (fromNumber != null && !fromNumber.isEmpty()) {
            fromNumber = fromNumber.replaceAll("[^0-9+]", "");
        }
        
        Log.d(TAG, "Retrieved from number: " + fromNumber);
        return fromNumber;
    }

    private void sendSms(String phoneNumber, String message) {
        try {
            SmsManager smsManager = SmsManager.getDefault();
            
            // Split long messages if needed
            ArrayList<String> parts = smsManager.divideMessage(message);
            
            if (parts.size() > 1) {
                // For multipart messages
                smsManager.sendMultipartTextMessage(phoneNumber, null, parts, null, null);
                Log.d(TAG, "Multipart SMS sent successfully to: " + phoneNumber);
            } else {
                // For single part messages
                smsManager.sendTextMessage(phoneNumber, null, message, null, null);
                Log.d(TAG, "SMS sent successfully to: " + phoneNumber);
            }
            
        } catch (Exception e) {
            Log.e(TAG, "Failed to send SMS to " + phoneNumber + ": " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    public void onDestroy() {
        super.onDestroy();
        executor.shutdown();
    }

    // Inner class to hold transaction details
    private static class TransactionDetails {
        String bankName;
        String amount;
        String transactionId;
        String phoneNumber;
        String url;
        String timestamp;
        
        boolean isValid() {
            // Make validation less strict - only require bank and amount
            boolean valid = bankName != null && !bankName.equals("Unknown Bank") &&
                           amount != null && !amount.equals("Amount not found");
            
            if (!valid) {
                Log.d(TAG, "Validation failed - Bank: " + bankName + ", Amount: " + amount);
            }
            
            return valid;
        }
    }
}