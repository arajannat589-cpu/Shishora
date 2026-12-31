import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stateless wrapper around [SharedPreferences] for persistent local storage.
///
/// Designed so a remote encrypted backend (e.g., Supabase / Firebase / REST)
/// can replace this service inside the repository without changing any UI code.
class LocalStorageService {
  static const _reportsKey = 'shishora_reports_v1';
  static const _notificationsKey = 'shishora_notifications_v1';
  static const _userKey = 'shishora_user_v1';
  static const _signedInKey = 'shishora_signed_in_v1';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Map<String, dynamic>>?> loadReports() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_reportsKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> saveReports(List<Map<String, dynamic>> reports) async {
    final prefs = await _prefs;
    await prefs.setString(_reportsKey, jsonEncode(reports));
  }

  Future<List<Map<String, dynamic>>?> loadNotifications() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_notificationsKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> saveNotifications(List<Map<String, dynamic>> items) async {
    final prefs = await _prefs;
    await prefs.setString(_notificationsKey, jsonEncode(items));
  }

  Future<Map<String, dynamic>?> loadUser() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await _prefs;
    await prefs.setString(_userKey, jsonEncode(user));
  }

  Future<bool?> loadSignedIn() async {
    final prefs = await _prefs;
    return prefs.getBool(_signedInKey);
  }

  Future<void> saveSignedIn(bool signedIn) async {
    final prefs = await _prefs;
    await prefs.setBool(_signedInKey, signedIn);
  }
}
