import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:security_manager/models/auth_model.dart';

class AuthService {
  static const String baseUrl = 'https://smartaig.com/api/v1';

  Future<OtpResponseModel> requestOtp(OtpRequestModel request) async {
    Uri url = Uri.parse('$baseUrl/gate-keeper/auth/otp/request');
    final payload = jsonEncode(request.toJson());
    
    debugPrint('================ [AUTH_SERVICE: REQUEST_OTP] ================');
    debugPrint('POST URL: $url');
    debugPrint('Request Body: $payload');
    debugPrint('===========================================================');

    try {
      var response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: payload,
      ).timeout(const Duration(seconds: 12));

      debugPrint('[AUTH_SERVICE: REQUEST_OTP] Primary Status Code: ${response.statusCode}');
      debugPrint('[AUTH_SERVICE: REQUEST_OTP] Primary Response Body: ${response.body}');

      if (response.statusCode == 404) {
        final fallbackUrl = Uri.parse('$baseUrl/auth/otp/request');
        debugPrint('[AUTH_SERVICE: REQUEST_OTP] 404 -> Trying Fallback URL: $fallbackUrl');
        final fallbackResponse = await http.post(
          fallbackUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: payload,
        ).timeout(const Duration(seconds: 12));

        debugPrint('[AUTH_SERVICE: REQUEST_OTP] Fallback Status Code: ${fallbackResponse.statusCode}');
        debugPrint('[AUTH_SERVICE: REQUEST_OTP] Fallback Response Body: ${fallbackResponse.body}');

        if (fallbackResponse.statusCode != 404) {
          response = fallbackResponse;
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        debugPrint('[AUTH_SERVICE: REQUEST_OTP] SUCCESS Parsed Response: $responseData');
        return OtpResponseModel.fromJson(responseData);
      } else {
        String message;
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          message = responseData['message'] ?? responseData['error'] ?? _extractErrors(responseData) ?? _getErrorMessage(response.statusCode);
        } catch (_) {
          message = _getErrorMessage(response.statusCode);
        }
        debugPrint('[AUTH_SERVICE: REQUEST_OTP FAILED] Status: ${response.statusCode}, Message: $message');
        throw message;
      }
    } catch (e, stackTrace) {
      debugPrint('================ [AUTH_SERVICE EXCEPTION: REQUEST_OTP] ================');
      debugPrint('Exception: $e');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('=====================================================================');
      throw _handleException(e);
    }
  }

  Future<OtpVerifyResponseModel> verifyOtp(OtpVerifyRequestModel request) async {
    Uri url = Uri.parse('$baseUrl/gate-keeper/auth/otp/verify');
    final payload = jsonEncode(request.toJson());

    debugPrint('================ [AUTH_SERVICE: VERIFY_OTP] ================');
    debugPrint('POST URL: $url');
    debugPrint('Request Body: $payload');
    debugPrint('===========================================================');

    try {
      var response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: payload,
      ).timeout(const Duration(seconds: 12));

      debugPrint('[AUTH_SERVICE: VERIFY_OTP] Primary Status Code: ${response.statusCode}');
      debugPrint('[AUTH_SERVICE: VERIFY_OTP] Primary Response Body: ${response.body}');

      // Fallback if 404
      if (response.statusCode == 404) {
        final fallbackUrl = Uri.parse('$baseUrl/auth/otp/verify');
        debugPrint('[AUTH_SERVICE: VERIFY_OTP] 404 -> Trying Fallback URL: $fallbackUrl');
        final fallbackResponse = await http.post(
          fallbackUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: payload,
        ).timeout(const Duration(seconds: 12));

        debugPrint('[AUTH_SERVICE: VERIFY_OTP] Fallback Status Code: ${fallbackResponse.statusCode}');
        debugPrint('[AUTH_SERVICE: VERIFY_OTP] Fallback Response Body: ${fallbackResponse.body}');

        if (fallbackResponse.statusCode != 404) {
          response = fallbackResponse;
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        debugPrint('[AUTH_SERVICE: VERIFY_OTP] SUCCESS Parsed Response: $responseData');
        return OtpVerifyResponseModel.fromJson(responseData);
      } else {
        String message;
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          message = responseData['message'] ?? responseData['error'] ?? _extractErrors(responseData) ?? _getErrorMessage(response.statusCode);
        } catch (_) {
          message = _getErrorMessage(response.statusCode);
        }
        debugPrint('[AUTH_SERVICE: VERIFY_OTP FAILED] Status: ${response.statusCode}, Message: $message');
        throw message;
      }
    } catch (e, stackTrace) {
      debugPrint('================ [AUTH_SERVICE EXCEPTION: VERIFY_OTP] ================');
      debugPrint('Exception: $e');
      debugPrint('StackTrace: $stackTrace');
      debugPrint('===================================================================');
      throw _handleException(e);
    }
  }

  static String? _extractErrors(Map<String, dynamic> json) {
    if (json['errors'] is Map) {
      final errors = json['errors'] as Map;
      if (errors.isNotEmpty) {
        final firstKey = errors.keys.first;
        final val = errors[firstKey];
        if (val is List && val.isNotEmpty) {
          return val.first.toString();
        } else if (val != null) {
          return val.toString();
        }
      }
    }
    return null;
  }

  String _getErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid OTP or request details. Please try again.';
      case 401:
        return 'Invalid OTP code. Please check and enter again.';
      case 404:
        return 'Service endpoint not found (404). Please contact support.';
      case 422:
        return 'Validation error. Please check details and try again.';
      case 500:
        return 'Server is currently down. Please try again later.';
      default:
        return 'Something went wrong. Please try again. (Status: $statusCode)';
    }
  }

  String _handleException(dynamic e) {
    if (e is String) return e;
    final str = e.toString();
    if (str.contains('SocketException')) {
      return 'No internet connection. Please check your network ($str).';
    } else if (str.contains('TimeoutException')) {
      return 'Connection timed out. Please try again.';
    } else if (str.contains('HandshakeException') || str.contains('CertificateException')) {
      return 'SSL/TLS Security handshake error ($str).';
    }
    return 'An unexpected error occurred: $str';
  }
}
