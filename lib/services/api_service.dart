import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb, kDebugMode, kProfileMode
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../utils/constants.dart';

class ApiService {
  // Dynamic base URL based on platform
  // Override with: --dart-define=API_BASE_URL=http://<host>:5000/api
  static String? _resolvedBaseUrl;

  static Future<String> get baseUrl async {
    return _resolveBaseUrl();
  }



  /// Persist a local override for the API base URL (developer debug helper).
  /// Call `ApiService.setLocalOverride('http://192.168.x.x:5000/api')` from
  /// a debug console or test harness when needed.
  static Future<void> setLocalOverride(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('api_base_url', url);
      _resolvedBaseUrl = null; // force re-resolve
    } catch (e) {
      debugPrint('Failed to set local override: $e');
    }
  }

  /// Clear persisted override
  static Future<void> clearLocalOverride() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('api_base_url');
      _resolvedBaseUrl = null;
    } catch (e) {
      debugPrint('Failed to clear local override: $e');
    }
  }

  static Future<String> _resolveBaseUrl() async {
    if (_resolvedBaseUrl != null) {
      return _resolvedBaseUrl!;
    }

    const override = String.fromEnvironment('API_BASE_URL');
    if (override.isNotEmpty) {
      _resolvedBaseUrl = override;
      return _resolvedBaseUrl!;
    }

    if (kIsWeb) {
      // For web builds prefer an explicit asset override, then the page origin,
      // then finally localhost. This allows running the backend on another
      // machine (e.g. 192.168.x.x) and avoids hardcoding localhost which
      // points to the browser host.
      // 0) SharedPreferences override for web
      try {
        final prefs = await SharedPreferences.getInstance();
        final stored = prefs.getString('api_base_url');
        if (stored != null && stored.isNotEmpty) {
          debugPrint('Using web SharedPreferences base URL: $stored');
          try {
            final health = Uri.parse(stored.replaceAll('/api', '') + '/health');
            final r = await http.get(health).timeout(const Duration(seconds: 2));
            if (r.statusCode == 200) {
              _resolvedBaseUrl = stored;
              return _resolvedBaseUrl!;
            }
          } catch (e) {
            debugPrint('Web SharedPreferences base URL probe failed: $e');
          }
        }
      } catch (e) {
        debugPrint('Failed to read web shared prefs override: $e');
      }

      try {
        final cfg = await rootBundle.loadString('assets/api_config.json');
        final parsed = jsonDecode(cfg);
        final assetUrl = (parsed['apiBaseUrl'] ?? '').toString();
        if (assetUrl.isNotEmpty) {
          debugPrint('Using web base URL from assets/api_config.json: $assetUrl');
          try {
            final health = Uri.parse(assetUrl.replaceAll('/api', '') + '/health');
            final r = await http.get(health).timeout(const Duration(seconds: 2));
            if (r.statusCode == 200) {
              _resolvedBaseUrl = assetUrl;
              return _resolvedBaseUrl!;
            }
          } catch (e) {
            debugPrint('Asset-configured web base URL probe failed: $e');
          }
        }
      } catch (e) {
        debugPrint('No web asset API config or failed to parse: $e');
      }

      // Try same-origin API (useful when backend is served from same host).
      try {
        final origin = Uri.base.origin; // e.g. http://localhost:xxxx or https://example.com
        final candidate = origin + '/api';
        final health = Uri.parse(origin + '/health');
        final r = await http.get(health).timeout(const Duration(seconds: 2));
        if (r.statusCode == 200) {
          _resolvedBaseUrl = candidate;
          debugPrint('Using same-origin API base URL: $_resolvedBaseUrl');
          return _resolvedBaseUrl!;
        }
      } catch (e) {
        debugPrint('Same-origin probe failed: $e');
      }

      // Fallback to loopback IPv4 for web dev builds.
      // Using 127.0.0.1 avoids localhost name resolution issues in the browser.
      _resolvedBaseUrl = 'http://127.0.0.1:5000/api';
      return _resolvedBaseUrl!;
    }

    if (Platform.isAndroid) {
      const overrideEmulator = String.fromEnvironment('ANDROID_EMULATOR');
      const overridePhysical = String.fromEnvironment('ANDROID_PHYSICAL');
      if (overrideEmulator.isNotEmpty) {
        _resolvedBaseUrl = overrideEmulator;
        return _resolvedBaseUrl!;
      }
      if (overridePhysical.isNotEmpty) {
        _resolvedBaseUrl = overridePhysical;
        return _resolvedBaseUrl!;
      }

      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final isPhysicalDevice = androidInfo.isPhysicalDevice ?? true;
      if (isPhysicalDevice) {
        // On a physical device we try several strategies in order so the app
        // works whether the phone is connected by USB (adb reverse) or on the
        // same Wi‑Fi network as the PC. We cache the final choice in
        // `_resolvedBaseUrl` so discovery runs only once.

        // 0) SharedPreferences override (settable via debug helpers)
        try {
          final prefs = await SharedPreferences.getInstance();
          final stored = prefs.getString('api_base_url');
          if (stored != null && stored.isNotEmpty) {
            debugPrint('Using base URL from SharedPreferences: $stored');
            try {
              final health = Uri.parse(stored.replaceAll('/api', '') + '/health');
              final r = await http.get(health).timeout(const Duration(seconds: 2));
              if (r.statusCode == 200) {
                _resolvedBaseUrl = stored;
                return _resolvedBaseUrl!;
              }
            } catch (e) {
              debugPrint('SharedPreferences base URL probe failed: $e');
            }
          }
        } catch (e) {
          debugPrint('SharedPreferences check failed: $e');
        }

        // 1) Asset override: assets/api_config.json with {"apiBaseUrl": "http://<host>:5000/api"}
        try {
          final cfg = await rootBundle.loadString('assets/api_config.json');
          final parsed = jsonDecode(cfg);
          final assetUrl = (parsed['apiBaseUrl'] ?? '').toString();
          if (assetUrl.isNotEmpty) {
            debugPrint('Using base URL from assets/api_config.json: $assetUrl');
            try {
              final health = Uri.parse(assetUrl.replaceAll('/api', '') + '/health');
              final r = await http.get(health).timeout(const Duration(seconds: 2));
              if (r.statusCode == 200) {
                _resolvedBaseUrl = assetUrl;
                return _resolvedBaseUrl!;
              }
            } catch (e) {
              debugPrint('Asset-configured base URL probe failed: $e');
            }
          }
        } catch (e) {
          // Not present or failed to parse - not an error
          debugPrint('No asset API config or failed to parse: $e');
        }

        // 2) ADB reverse while USB is connected (loopback on device)
        final candidates = <String>['http://$kPcLocalIp:5000/api'];

        // 3) Try to discover the host on local subnet (scans common addresses)
        final discovered = await _discoverHostViaSubnet();
        if (discovered != null) {
          candidates.insert(0, 'http://$discovered:5000/api');
        }

        // Probe candidates in order and pick the first that responds to /health
        for (final c in candidates) {
          try {
            final url = Uri.parse(c.replaceAll('/api', '') + '/health');
            final response = await http.get(url).timeout(const Duration(seconds: 2));
            if (response.statusCode == 200) {
              _resolvedBaseUrl = c;
              return _resolvedBaseUrl!;
            }
          } catch (e) {
            debugPrint('Probe failed for $c: $e');
            // try next candidate
          }
        }

        // Fallback to pc local ip if nothing discovered
        _resolvedBaseUrl = 'http://$kPcLocalIp:5000/api';
      } else {
        _resolvedBaseUrl = 'http://10.0.2.2:5000/api';
      }
      return _resolvedBaseUrl!;
    }

    _resolvedBaseUrl = 'http://localhost:5000/api';
    return _resolvedBaseUrl!;
  }

  // Attempt to discover the PC host on the device's local subnet.
  // Returns the IP string (without port) when found, otherwise null.
  static Future<String?> _discoverHostViaSubnet() async {
    try {
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );
      debugPrint('Network interfaces for discovery: ${interfaces.map((i) => i.name + ':' + (i.addresses.map((a)=>a.address).join(','))).join(' | ')}');
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final ip = addr.address;
          if (ip == null) continue;
          final parts = ip.split('.');
          if (parts.length != 4) continue;
          final prefix = '${parts[0]}.${parts[1]}.${parts[2]}.'; // /24
          final ownLast = int.tryParse(parts[3]) ?? -1;

          debugPrint('Scanning subnet prefix $prefix (own last = $ownLast)');

          // Prioritized common addresses then a sweep of remaining addresses.
          final common = <int>[1, 10, 100, 254];
          final remaining = List<int>.generate(254, (i) => i + 1)
              .where((o) => !common.contains(o) && o != ownLast)
              .toList();
          final order = <int>[...common.where((o)=>o!=ownLast), ...remaining];

          // Slightly slower but more reliable probes on Wi‑Fi
          const int batchSize = 10;
          for (var i = 0; i < order.length; i += batchSize) {
            final batch = order.skip(i).take(batchSize);
            final probes = batch.map((oct) async {
              final candidate = '$prefix$oct';
              final url = Uri.parse('http://$candidate:5000/health');
              debugPrint('Probing $url');
              try {
                // Increase timeout to 1.2s to account for slower Wi‑Fi environments
                final resp = await http.get(url).timeout(const Duration(milliseconds: 1200));
                if (resp.statusCode == 200) {
                  debugPrint('Found backend at $candidate');
                  return candidate;
                }
              } catch (e) {
                debugPrint('Probe failed for $candidate: $e');
              }
              return null;
            }).toList();

            final results = await Future.wait(probes);
            final found = results.firstWhere((r) => r != null, orElse: () => null);
            if (found != null) return found as String;
          }
        }
      }
    } catch (e) {
      debugPrint('Subnet discovery failed: $e');
    }

    // If we didn't find anything on the device's active interfaces, try some
    // common LAN prefixes (192.168.1.x, 192.168.0.x, 10.0.0.x). This helps when
    // the phone is on a different subnet or the PC uses a common address scheme.
    final commonPrefixes = ['192.168.1.', '192.168.0.', '10.0.0.', '10.0.2.', '10.1.1.'];
    for (final p in commonPrefixes) {
      try {
        debugPrint('Probing common prefix $p');
        final found = await _probePrefix(p);
        if (found != null) return found;
      } catch (e) {
        debugPrint('Common prefix probe failed for $p: $e');
      }
    }

    return null;
  }

  // Helper to probe a common prefix (1..254) in small batches
  static Future<String?> _probePrefix(String prefix) async {
    final order = List<int>.generate(254, (i) => i + 1);
    const int batchSize = 10;
    for (var i = 0; i < order.length; i += batchSize) {
      final batch = order.skip(i).take(batchSize);
      final probes = batch.map((oct) async {
        final candidate = '$prefix$oct';
        final url = Uri.parse('http://$candidate:5000/health');
        debugPrint('Probing $url');
        try {
          final resp = await http.get(url).timeout(const Duration(milliseconds: 1200));
          if (resp.statusCode == 200) {
            debugPrint('Found backend at $candidate');
            return candidate;
          }
        } catch (e) {
          // ignore
        }
        return null;
      }).toList();

      final results = await Future.wait(probes);
      final found = results.firstWhere((r) => r != null, orElse: () => null);
      if (found != null) return found as String;
    }
    return null;
  }
  
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    
    // Check backend connection on init
    final isConnected = await checkHealth();
    debugPrint('Backend connection status: ${isConnected ? "Connected" : "Failed"}');
    // Also print the resolved base URL for diagnostics (non-UI)
    try {
      final resolved = await baseUrl;
      debugPrint('Resolved base URL: $resolved');
    } catch (e) {
      debugPrint('Failed to resolve base URL: $e');
    }
  }

  bool get isAuthenticated => _token != null;

  String? get token => _token;

  Future<Uri> _buildUri(String path) async {
    final resolved = await baseUrl;
    return Uri.parse('$resolved$path');
  }

  // Add Health Check
  Future<bool> checkHealth() async {
    try {
      // Remove /api from baseUrl to get root
      final resolved = await baseUrl;
      final rootUrl = resolved.replaceAll('/api', '');
      final url = Uri.parse('$rootUrl/health');
      final response = await http.get(url).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Health check failed: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final url = await _buildUri('/auth/login');
    debugPrint('Login POST URL: $url');
    debugPrint('Login request body: ${jsonEncode({'email': email, 'password': password})}');
    return _post(url, {'email': email, 'password': password});
  }

  Future<Map<String, dynamic>> register(String email, String username, String password) async {
    final url = await _buildUri('/auth/register');
    debugPrint('Register POST URL: $url');
    debugPrint('Register request body: ${jsonEncode({'email': email, 'username': username, 'password': password})}');
    return _post(url, {'email': email, 'username': username, 'password': password});
  }

  Future<Map<String, dynamic>> googleLogin(String idToken) async {
    final url = await _buildUri('/auth/google');
    return _post(url, {'idToken': idToken});
  }

  Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  // Helper to get headers with token
  Map<String, String> get authHeaders {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<Map<String, dynamic>> getProfile() async {
    // Requirement: verify JWT via /api/auth/me
    final url = await _buildUri('/auth/me');
    return _get(url);
  }

  Future<Map<String, dynamic>> getHistory() async {
    final url = await _buildUri('/points/history');
    return _get(url);
  }

  Future<Map<String, dynamic>> getRewards() async {
    final url = await _buildUri('/rewards');
    return _get(url);
  }

  Future<Map<String, dynamic>> claimReward(String rewardId) async {
    final url = await _buildUri('/rewards/redeem');
    return _post(url, {'rewardId': rewardId});
  }

  /// Add fixed points via QR scan payload. The backend will add points to
  /// the authenticated user when called with source: 'qr_scan'.
  Future<Map<String, dynamic>> addRewardForQr({int points = 10}) async {
    final url = await _buildUri('/rewards/add');
    return _post(url, {'source': 'qr_scan', 'points': points});
  }

  Future<Map<String, dynamic>> scanQr(String rawData) async {
    final url = await _buildUri('/iot/recycle-event');
    try {
        final decoded = jsonDecode(rawData);
        // Map keys if necessary or send as is if matches
        final body = {
          'deviceId': decoded['deviceId'],
          'materialType': decoded['materialType'] ?? decoded['type'], // Handle both
          'weight': decoded['weight']
        };
        return _post(url, body);
    } catch(e) {
        return {'success': false, 'error': 'Invalid QR format'};
    }
  }

  /// Report that the user scanned an item (itemType only).
  /// Backend may use this as an indicator; the smart bin/device later
  /// reports weight to `/api/iot/recycle-event` which results in points
  /// being assigned. This method is best-effort — failures are non-fatal.
  Future<Map<String, dynamic>> reportScan(String itemType) async {
    try {
      final url = await _buildUri('/iot/scan');
      return await _post(url, {'itemType': itemType});
    } catch (e) {
      debugPrint('reportScan failed: $e');
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _get(Uri url) async {
    try {
      debugPrint('GET $url');
      final response = await http.get(url, headers: authHeaders)
          .timeout(const Duration(seconds: 30));
      
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      if (response.body.trim().isEmpty) {
        return {
          'success': false,
          'error': 'Empty server response',
          'statusCode': response.statusCode
        };
      }
      
      try {
        final data = jsonDecode(response.body);
        final bool isSuccess = response.statusCode >= 200 && response.statusCode < 300 &&
          !(data is Map && data['success'] == false);

        if (isSuccess) {
           return {'success': true, 'data': data};
        } else {
           String errorMessage = 'Request failed';
           if (data is Map && data['error'] != null) {
             errorMessage = data['error'].toString();
           } else if (data is Map && data['message'] != null) {
             errorMessage = data['message'].toString();
           } else if (data is Map && data['errors'] != null && data['errors'] is List) {
             errorMessage = (data['errors'] as List).map((e) => e['msg'] ?? e.toString()).join(', ');
           }
           return {'success': false, 'error': errorMessage, 'data': data};
        }
      } catch (e) {
        debugPrint('JSON parse error for GET $url: $e');
        debugPrint('Raw response body: ${response.body}');
        return {'success': false, 'error': 'Invalid JSON response: ${e.toString()}', 'statusCode': response.statusCode};
      }
    } on SocketException {
      return {'success': false, 'error': 'Network error: Cannot reach server. Please check your connection.'};
    } on TimeoutException {
      return {'success': false, 'error': 'Connection timed out. Server is taking too long to respond.'};
    } on FormatException {
      return {'success': false, 'error': 'Bad response format'};
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }

  Future<Map<String, dynamic>> _post(Uri url, Map<String, dynamic> body) async {
    try {
      debugPrint('POST $url');
      final response = await http.post(
        url, 
        headers: authHeaders, 
        body: jsonEncode(body)
      ).timeout(const Duration(seconds: 30));

      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');

      if (response.body.trim().isEmpty) {
        return {
          'success': false,
          'error': 'Empty server response',
          'statusCode': response.statusCode
        };
      }

      try {
        final data = jsonDecode(response.body);
        final bool isSuccess = response.statusCode >= 200 && response.statusCode < 300 &&
          !(data is Map && data['success'] == false);

        if (isSuccess) {
           if (data is Map && data['token'] != null) {
             _token = data['token'];
             await _saveToken(_token!);
           } else if (data is Map && data['data'] != null && data['data']['token'] != null) {
             _token = data['data']['token'];
             await _saveToken(_token!);
           }
           return {'success': true, 'data': data};
        } else {
           String errorMessage = 'Request failed';
           if (data is Map && data['error'] != null) {
             errorMessage = data['error'].toString();
           } else if (data is Map && data['message'] != null) {
             errorMessage = data['message'].toString();
           } else if (data is Map && data['errors'] != null && data['errors'] is List) {
             errorMessage = (data['errors'] as List).map((e) => e['msg'] ?? e.toString()).join(', ');
           }
           return {'success': false, 'error': errorMessage, 'data': data};
        }
      } catch (e) {
        debugPrint('JSON parse error for POST $url: $e');
        debugPrint('Raw response body: ${response.body}');
        return {'success': false, 'error': 'Invalid JSON response: ${e.toString()}', 'statusCode': response.statusCode};
      }
    } on SocketException {
      return {'success': false, 'error': 'Network error: Cannot reach server. Please check your connection.'};
    } on TimeoutException {
      return {'success': false, 'error': 'Connection timed out. Server is taking too long to respond.'};
    } on FormatException {
       return {'success': false, 'error': 'Bad response format'};
    } catch (e) {
      return {'success': false, 'error': 'Connection error: $e'};
    }
  }
}
