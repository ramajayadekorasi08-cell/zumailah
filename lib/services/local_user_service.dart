import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class LocalUserService {
  static const String _userKey = 'current_user';

  /// ============================
  /// SIMPAN USER KE LOCAL
  /// ============================
  static Future<void> saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = jsonEncode(user.toJson());
    await prefs.setString(_userKey, userJson);
  }

  /// ============================
  /// AMBIL USER DARI LOCAL
  /// ============================
  static Future<UserModel?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userString = prefs.getString(_userKey);

    if (userString == null) return null;

    final Map<String, dynamic> jsonMap = jsonDecode(userString);
    return UserModel.fromJson(jsonMap);
  }

  /// ============================
  /// HAPUS USER (LOGOUT)
  /// ============================
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
}
