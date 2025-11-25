# Keystore Setup for Release Builds

## Why Use a Keystore?

Using a proper release keystore (instead of debug signing) makes your app:
- ✅ More trustworthy to Play Protect
- ✅ Ready for Play Store submission
- ✅ More secure
- ✅ Less likely to be flagged as suspicious

## Quick Setup (Optional - For Better Security)

### Option 1: Generate Keystore (Recommended for Distribution)

1. **Generate keystore:**
   ```bash
   cd android
   keytool -genkey -v -keystore keystore/ats_bingo_keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias ats_bingo_key
   ```

2. **Create key.properties:**
   - Copy `key.properties.example` to `key.properties`
   - Fill in your passwords and paths

3. **Update build.gradle:**
   - Already configured to use keystore if `key.properties` exists
   - Falls back to debug signing if not found

### Option 2: Use Debug Signing (Current - Works Fine for Personal Use)

- Current setup uses debug signing
- Works perfectly for personal use
- May trigger Play Protect warnings (but still installable)

## Current Status

- ✅ App is configured to use keystore if available
- ✅ Falls back to debug signing if keystore not found
- ✅ Works for both personal use and distribution

## For Now

**You can use the app as-is with debug signing.** The security improvements we've made (permission explanations, rationale screens, privacy policy) will help reduce Play Protect warnings even with debug signing.

**To generate keystore later:**
1. Follow Option 1 above
2. Rebuild the app
3. Play Protect will be less likely to block it

