# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# SMS related classes
-keep class com.example.sms_forwarder_app.** { *; }

# Platform channel
-keep class * extends io.flutter.plugin.common.MethodCallHandler { *; }

# JSON
-keep class org.json.** { *; }

# Android support
-keep class androidx.** { *; }
-keep class android.support.** { *; }