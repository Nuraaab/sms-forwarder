import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

class VersionService {
  // TODO: Replace with your deployed Render backend URL
  static const String baseUrl = 'https://sms-backend-6c5y.onrender.com';
  static const String versionEndpoint = '/api/version';

  // Current app version (static version in Flutter)
  static const String currentAppVersion = '1.0.0';

  // Cache duration: 10 minutes in milliseconds
  static const int cacheDurationMs = 10 * 60 * 1000;

  String? _cachedVersion;
  DateTime? _lastFetchTime;

  /// Check if device has internet connectivity
  Future<bool> hasInternetConnection() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      return connectivityResult != ConnectivityResult.none;
    } catch (e) {
      print('Error checking connectivity: $e');
      return false;
    }
  }

  /// Fetch version from backend API
  Future<String?> fetchVersionFromBackend() async {
    try {
      final hasConnection = await hasInternetConnection();
      if (!hasConnection) {
        print('No internet connection, cannot fetch version');
        return null;
      }

      final url = Uri.parse('$baseUrl$versionEndpoint');
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['version'] != null) {
          _cachedVersion = data['version'] as String;
          _lastFetchTime = DateTime.now();
          print('Version fetched from backend: $_cachedVersion');
          return _cachedVersion;
        }
      } else {
        print('Failed to fetch version. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching version from backend: $e');
    }
    return null;
  }

  /// Get version (from cache if available and fresh, otherwise fetch from backend)
  Future<String?> getVersion({bool forceRefresh = false}) async {
    // Check if we have a cached version that's still fresh
    if (!forceRefresh && _cachedVersion != null && _lastFetchTime != null) {
      final now = DateTime.now();
      final difference = now.difference(_lastFetchTime!);

      if (difference.inMilliseconds < cacheDurationMs) {
        print('Using cached version: $_cachedVersion');
        return _cachedVersion;
      }
    }

    // Fetch fresh version from backend
    return await fetchVersionFromBackend();
  }

  /// Compare two semantic versions
  /// Returns: 1 if version1 > version2, -1 if version1 < version2, 0 if equal
  int compareVersions(String version1, String version2) {
    final v1Parts = version1.split('.').map(int.parse).toList();
    final v2Parts = version2.split('.').map(int.parse).toList();

    // Ensure both have 3 parts
    while (v1Parts.length < 3) v1Parts.add(0);
    while (v2Parts.length < 3) v2Parts.add(0);

    for (int i = 0; i < 3; i++) {
      if (v1Parts[i] > v2Parts[i]) return 1;
      if (v1Parts[i] < v2Parts[i]) return -1;
    }

    return 0;
  }

  /// Check if app version is outdated
  /// Returns true if backend version > app version
  Future<bool> isAppOutdated() async {
    try {
      final backendVersion = await getVersion();

      if (backendVersion == null) {
        // If we can't fetch version, assume app is up to date (don't block)
        print('Could not fetch backend version, assuming app is up to date');
        return false;
      }

      final comparison = compareVersions(backendVersion, currentAppVersion);
      final isOutdated = comparison > 0;

      print(
          'Version comparison: Backend=$backendVersion, App=$currentAppVersion, Outdated=$isOutdated');

      return isOutdated;
    } catch (e) {
      print('Error checking if app is outdated: $e');
      // On error, don't block the app
      return false;
    }
  }

  /// Clear cached version (force next fetch to go to backend)
  void clearCache() {
    _cachedVersion = null;
    _lastFetchTime = null;
  }
}
