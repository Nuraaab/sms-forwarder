import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/settings_screen.dart';
import 'services/sms_service.dart';
import 'services/version_service.dart';
import 'screens/passcode_screen.dart';
import 'screens/update_required_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ATS BINGO',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final SmsService _smsService = SmsService();
  final VersionService _versionService = VersionService();
  bool _isInitialized = false;
  bool _isAuthenticated = false;
  bool _isVersionChecking = true;
  bool _isAppOutdated = false;
  String? _latestVersion;
  Timer? _versionCheckTimer;

  // Method channel for native communication
  static const platform = MethodChannel('com.example.sms_forwarder_app/sms');

  @override
  void initState() {
    super.initState();
    _initializeApp();
    _startPeriodicVersionCheck();
  }

  @override
  void dispose() {
    _versionCheckTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      // First check version before initializing app
      await _checkVersion();

      // If app is outdated, don't proceed with initialization
      if (_isAppOutdated) {
        return;
      }

      final hasPermissions = await _smsService.hasSmsPermissions();
      if (!hasPermissions) {
        print('Requesting SMS permissions...');
        await _smsService.requestSmsPermissions();
      } else {
        print('SMS permissions already granted');
      }

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error initializing app: $e');
      setState(() {
        _isInitialized = true;
      });
    }
  }

  Future<void> _checkVersion() async {
    try {
      setState(() {
        _isVersionChecking = true;
      });

      final isOutdated = await _versionService.isAppOutdated();
      final backendVersion =
          await _versionService.getVersion(forceRefresh: true);

      setState(() {
        _isAppOutdated = isOutdated;
        _latestVersion = backendVersion ?? VersionService.currentAppVersion;
        _isVersionChecking = false;
      });

      if (isOutdated) {
        print(
            '⚠️ App is outdated. Current: ${VersionService.currentAppVersion}, Latest: $_latestVersion');
      } else {
        print('✅ App version is up to date');
      }
    } catch (e) {
      print('Error checking version: $e');
      setState(() {
        _isVersionChecking = false;
        // On error, don't block the app
        _isAppOutdated = false;
      });
    }
  }

  void _startPeriodicVersionCheck() {
    // Check version every 10 minutes
    _versionCheckTimer = Timer.periodic(
      const Duration(minutes: 10),
      (timer) {
        if (mounted) {
          _checkVersion();
        }
      },
    );
  }

  void _onAuthenticationSuccess(bool success) {
    if (success) {
      setState(() {
        _isAuthenticated = true;
      });
    }
  }

  // This method will be called from settings screen to save the forward number
  Future<void> saveForwardNumber(String forwardNumber) async {
    try {
      await platform
          .invokeMethod('saveForwardNumber', {'forwardNumber': forwardNumber});
      print('Forward number saved to native storage: $forwardNumber');
    } catch (e) {
      print('Error saving forward number: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show update required screen if app is outdated
    if (_isAppOutdated) {
      return UpdateRequiredScreen(
        currentVersion: VersionService.currentAppVersion,
        latestVersion: _latestVersion ?? VersionService.currentAppVersion,
        onRetry: () {
          // Retry version check
          _checkVersion();
        },
      );
    }

    // Show loading while checking version
    if (_isVersionChecking) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Checking for updates...'),
            ],
          ),
        ),
      );
    }

    // Show passcode screen if not authenticated
    if (!_isAuthenticated) {
      return PasscodeScreen(
        onAuthenticationSuccess: _onAuthenticationSuccess,
      );
    }

    if (!_isInitialized) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 20),
              Text('Initializing ATS BINGO...'),
            ],
          ),
        ),
      );
    }

    return SettingsScreen(onSaveForwardNumber: saveForwardNumber);
  }
}
