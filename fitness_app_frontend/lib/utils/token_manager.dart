import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  static const String _tokenKey = "jwt_token";

  //----------------------------------------------------------
  // Save Token
  //----------------------------------------------------------

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(_tokenKey, token);
  }

  //----------------------------------------------------------
  // Get Token
  //----------------------------------------------------------

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_tokenKey);
  }

  //----------------------------------------------------------
  // Check Login
  //----------------------------------------------------------

  static Future<bool> isLoggedIn() async {
    final token = await getToken();

    return token != null && token.isNotEmpty;
  }

  //----------------------------------------------------------
  // Remove Token (Logout)
  //----------------------------------------------------------

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
  }
}