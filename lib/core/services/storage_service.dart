import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class StorageService {
  static const _visitorTokenKey = 'visitorToken';
  static const _bookingListKey = 'bookingList';

  Future<void> saveVisitorToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_visitorTokenKey, token);
  }

  Future<String?> getVisitorToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_visitorTokenKey);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  Future<List<Map<String, dynamic>>?> getBookings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_bookingListKey);
    if (data == null) return [];
    return data.map((e) => jsonDecode(e) as Map<String, dynamic>).toList();
  }

  Future<void> saveBookings(List<Map<String, dynamic>> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = list.map((e) => jsonEncode(e)).toList();
    await prefs.setStringList(_bookingListKey, encoded);
  }
}
