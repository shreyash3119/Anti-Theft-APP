import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

class BackendService {
  static const String baseUrl = "http//10.0.2.2:8000";

  static String? _getJwt() {
    return Supabase.instance.client.auth.currentSession?.accessToken;
  }

  static Map<String, String> _headers() {
    final token = _getJwt();
    return {
      "Authorization": "Bearer ${token ?? ''}",
      "Content-Type": "application/json",
    };
  }

  static Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic>? body,
  ) async {
    final url = Uri.parse("$baseUrl$endpoint");
    final response = await http.post(
      url,
      headers: _headers(),
      body: jsonEncode(body ?? {}),
    );
    try {
      final parsed = jsonDecode(response.body);
      return {
        "ok": response.statusCode >= 200 && response.statusCode < 300,
        "status": response.statusCode,
        ...parsed,
      };
    } catch (e) {
      return {
        "ok": false,
        "status": response.statusCode,
        "error": response.body,
      };
    }
  }

  static Future<Map<String, dynamic>> _get(String endpoint) async {
    final url = Uri.parse("$baseUrl$endpoint");
    final response = await http.get(url, headers: _headers());
    try {
      final parsed = jsonDecode(response.body);
      return {
        "ok": response.statusCode >= 200 && response.statusCode < 300,
        "status": response.statusCode,
        ...parsed,
      };
    } catch (e) {
      return {
        "ok": false,
        "status": response.statusCode,
        "body": response.body,
      };
    }
  }

  //wrappers

  static Future<Map<String, dynamic>> claimDevice(
    String deviceId,
    String deviceSecret,
  ) async {
    return await _post("/admin/device/claim", {
      "device_id": deviceId,
      "device_secret": deviceSecret,
    });
  }

  static Future<Map<String, dynamic>> armDevice(String deviceId) async {
    return await _post("/device/$deviceId/arm", {});
  }

  static Future<Map<String, dynamic>> disarmDevice(String deviceId) async {
    return await _post("/device/$deviceId/disarm", {});
  }

  static Future<Map<String, dynamic>> alarmOn(String deviceId) async {
    return await _post("/device/$deviceId/alarm/on", {});
  }

  static Future<Map<String, dynamic>> alarmOff(String deviceId) async {
    return await _post("/device/$deviceId/alarm/off", {});
  }

  static Future<Map<String, dynamic>> getDeviceStatus(String deviceId) async {
    return await _get("/device/$deviceId/status");
  }
}
