import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class App {
  static List<Color> screenBackgroundColor = const [
    Color(0xFFDDEBFF),
    Color(0xFFF7F9FF),
  ];

  static Color get appBarBackgroundColor => const Color(0xFFDDEBFF);

  static void showSnackBar({
    required String title,
    required String message,
    bool isError = false,
    bool isWarning = false,
    Color? backgroundColor,
  }) {
    Color bg = const Color(0xFF16A34A); // Green
    IconData iconData = Icons.check_circle_outline_rounded;

    if (backgroundColor != null) {
      bg = backgroundColor;
    } else if (isError) {
      bg = const Color(0xFFDC2626); // Red
      iconData = Icons.error_outline_rounded;
    } else if (isWarning) {
      bg = const Color(0xFFD97706); // Orange
      iconData = Icons.info_outline_rounded;
    }

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor: bg,
      colorText: Colors.white,
      margin: const EdgeInsets.all(15),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: Icon(
        iconData,
        color: Colors.white,
      ),
      shouldIconPulse: true,
    );
  }
}

class TokenManager {
  static const String _tokenKey = 'auth_token';

  static Future<bool> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.setString(_tokenKey, token);
      debugPrint('[TokenManager] Saved token to storage (Success: $success): "$token"');
      return success;
    } catch (e) {
      debugPrint('[TokenManager ERROR] Failed to save token: $e');
      return false;
    }
  }

  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      try {
        await prefs.reload();
      } catch (reloadError) {
        debugPrint('[TokenManager] prefs.reload() notice: $reloadError');
      }
      final token = prefs.getString(_tokenKey);
      debugPrint('[TokenManager] Retrieved token from storage: "$token"');
      return token;
    } catch (e) {
      debugPrint('[TokenManager ERROR] Failed to retrieve token: $e');
      return null;
    }
  }

  static Future<bool> clearToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.remove(_tokenKey);
      debugPrint('[TokenManager] Cleared token from storage (Success: $success)');
      return success;
    } catch (e) {
      debugPrint('[TokenManager ERROR] Failed to clear token: $e');
      return false;
    }
  }
}
