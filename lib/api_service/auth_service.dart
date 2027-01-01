import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:security_manager/models/auth_model.dart';

class AuthService {
  static const String baseUrl = 'https://smartaig.com/api/v1';

  Future<OtpResponseModel> requestOtp(OtpRequestModel request) async {
    Uri url = Uri.parse('$baseUrl/gate-keeper/auth/otp/request');
    try {
      var response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode == 404) {
        final fallbackUrl = Uri.parse('$baseUrl/auth/otp/request');
        final fallbackResponse = await http.post(
          fallbackUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(request.toJson()),
        ).timeout(const Duration(seconds: 12));

        if (fallbackResponse.statusCode != 404) {
          response = fallbackResponse;
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return OtpResponseModel.fromJson(responseData);
      } else {
        String message;
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          message = responseData['message'] ?? _getErrorMessage(response.statusCode);
        } catch (_) {
          message = _getErrorMessage(response.statusCode);
        }
        throw message;
      }
    } catch (e) {
      throw _handleException(e);
    }
  }

  Future<OtpVerifyResponseModel> verifyOtp(OtpVerifyRequestModel request) async {
    Uri url = Uri.parse('$baseUrl/gate-keeper/auth/otp/verify');
    try {
      var response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(request.toJson()),
      ).timeout(const Duration(seconds: 12));

      // Fallback if 404
      if (response.statusCode == 404) {
        final fallbackUrl = Uri.parse('$baseUrl/auth/otp/verify');
        final fallbackResponse = await http.post(
          fallbackUrl,
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode(request.toJson()),
        ).timeout(const Duration(seconds: 12));

        if (fallbackResponse.statusCode != 404) {
          response = fallbackResponse;
        }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        return OtpVerifyResponseModel.fromJson(responseData);
      } else {
        String message;
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          message = responseData['message'] ?? _getErrorMessage(response.statusCode);
        } catch (_) {
          message = _getErrorMessage(response.statusCode);
        }
        throw message;
      }
    } catch (e) {
      throw _handleException(e);
    }
  }

  String _getErrorMessage(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid OTP or request details. Please try again.';
      case 401:
        return 'Invalid OTP code. Please check and enter again.';
      case 404:
        return 'Service endpoint not found (404). Please contact support.';
      case 500:
        return 'Server is currently down. Please try again later.';
      default:
        return 'Something went wrong. Please try again. (Status: $statusCode)';
    }
  }

  String _handleException(dynamic e) {
    if (e is String) return e;
    if (e.toString().contains('SocketException')) {
      return 'No internet connection. Please check your network.';
    } else if (e.toString().contains('TimeoutException')) {
      return 'Connection timed out. Please try again.';
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
