import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:security_manager/api_service/auth_service.dart';
import 'package:security_manager/api_service/push_notification_service.dart';
import 'package:security_manager/models/auth_model.dart';
import 'package:security_manager/utils.dart';
import 'package:security_manager/view_models/dashboard_controller.dart';

import '../view/screens/auth/verify_otp_screen.dart';
import '../view/screens/main_screen.dart';

class AuthController extends GetxController {
  static String authToken = '';
  final AuthService _authService = AuthService();

  final whatsappController = TextEditingController();
  final otpController = TextEditingController();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    clearFields();
  }

  void clearFields() {
    whatsappController.clear();
    otpController.clear();
  }

  @override
  void onClose() {
    whatsappController.dispose();
    otpController.dispose();
    super.onClose();
  }

  Future<void> sendOtp({bool navigate = true}) async {
    if (isLoading.value) return;
    final number = whatsappController.text.trim();

    if (number.isEmpty) {
      App.showSnackBar(
        title: 'Error',
        message: 'Please enter your WhatsApp number',
        isError: true,
      );
      return;
    }

    if (number.length < 10) {
      App.showSnackBar(
        title: 'Error',
        message: 'Please enter a valid WhatsApp number',
        isError: true,
      );
      return;
    }

    isLoading.value = true;

    try {
      String deviceUuid = 'uuid-${DateTime.now().millisecondsSinceEpoch}';
      String deviceName = 'Flutter Client';
      String deviceOs = 'Unknown';

      try {
        if (Platform.isIOS) {
          deviceOs = 'iOS';
          deviceName = 'iPhone';
        } else if (Platform.isAndroid) {
          deviceOs = 'Android';
          deviceName = 'Android Device';
        } else {
          deviceOs = Platform.operatingSystem;
          deviceName = Platform.localHostname;
        }
      } catch (_) {
        deviceName = 'Mobile App';
        deviceOs = 'Mobile';
      }

      final request = OtpRequestModel(
        whatsappNumber: number,
        deviceUuid: deviceUuid,
        deviceName: deviceName,
        deviceOs: deviceOs,
      );

      debugPrint('--- OTP Request Initiated ---');
      debugPrint('Payload: ${jsonEncode(request.toJson())}');

      final response = await _authService.requestOtp(request);

      debugPrint('--- OTP Request Response Received ---');
      debugPrint('Success: ${response.success}');
      debugPrint('Message: ${response.message}');
      debugPrint('-------------------------------------');

      if (response.success) {
        App.showSnackBar(
          title: 'Success',
          message: response.message,
        );
        if (navigate) {
          Get.to(() => VerifyOtpScreen(whatsappNumber: number));
        }
      } else {
        App.showSnackBar(
          title: 'Error',
          message: response.message,
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('[AUTH_CONTROLLER: SEND_OTP ERROR] $e');
      App.showSnackBar(
        title: 'Error',
        message: e.toString().replaceAll('Exception: ', ''),
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> verifyOtp(String whatsappNumber, String code) async {
    if (isLoading.value) return;
    
    final number = whatsappNumber.trim();
    if (number.isEmpty) {
      App.showSnackBar(
        title: 'Error',
        message: 'Please enter your WhatsApp number',
        isError: true,
      );
      return;
    }

    if (number.length < 10) {
      App.showSnackBar(
        title: 'Error',
        message: 'Please enter a valid WhatsApp number',
        isError: true,
      );
      return;
    }

    if (code.isEmpty) {
      App.showSnackBar(
        title: 'Error',
        message: 'Please enter the OTP verification code',
        isError: true,
      );
      return;
    }

    if (code.length < 6) {
      App.showSnackBar(
        title: 'Error',
        message: 'Please enter a valid 6-digit OTP code',
        isError: true,
      );
      return;
    }

    isLoading.value = true;

    try {
      String deviceUuid = 'uuid-${DateTime.now().millisecondsSinceEpoch}';
      String deviceName = 'Flutter Client';
      String deviceOs = 'Unknown';

      try {
        if (Platform.isIOS) {
          deviceOs = 'iOS';
          deviceName = 'iPhone';
        } else if (Platform.isAndroid) {
          deviceOs = 'Android';
          deviceName = 'Android Device';
        } else {
          deviceOs = Platform.operatingSystem;
          deviceName = Platform.localHostname;
        }
      } catch (_) {
        deviceName = 'Mobile App';
        deviceOs = 'Mobile';
      }

      String? fcmToken;
      try {
        debugPrint('[AUTH_CONTROLLER] Requesting FCM token (timeout 2s)...');
        fcmToken = await PushNotificationService().getFcmToken().timeout(const Duration(seconds: 2));
        debugPrint('[AUTH_CONTROLLER] FCM Token obtained: $fcmToken');
      } catch (e) {
        debugPrint('[AUTH_CONTROLLER] FCM Token fetch timed out or failed (non-fatal): $e');
      }

      final request = OtpVerifyRequestModel(
        whatsappNumber: whatsappNumber,
        otpCode: code,
        deviceUuid: deviceUuid,
        deviceName: deviceName,
        deviceOs: deviceOs,
        fcmToken: fcmToken,
      );

      debugPrint('--- OTP Verification Initiated ---');
      debugPrint('Payload: ${jsonEncode(request.toJson())}');

      final response = await _authService.verifyOtp(request);

      debugPrint('--- OTP Verification Response ---');
      debugPrint('Response Success: ${response.success}');
      debugPrint('Response Message: ${response.message}');
      if (response.data != null) {
        debugPrint('Token: ${response.data!.token}');
        debugPrint('Active Session: ${response.data!.activeSession}');
        if (response.data!.gatekeeper != null) {
          final gk = response.data!.gatekeeper!;
          debugPrint('Gatekeeper ID: ${gk.id}');
          debugPrint('Gatekeeper Name: ${gk.name}');
          debugPrint('Gatekeeper Staff Type: ${gk.staffType}');
          debugPrint('Gatekeeper WhatsApp: ${gk.whatsappNumber}');
          debugPrint('Gatekeeper Phone: ${gk.phone}');
          debugPrint('Gatekeeper School ID: ${gk.schoolId}');
          debugPrint('Gatekeeper Unique ID: ${gk.teacherUniqueId}');
          debugPrint('Gatekeeper Gender: ${gk.gender}');
          debugPrint('Gatekeeper Status: ${gk.status}');
          debugPrint('Gatekeeper Image: ${gk.image}');
        }
      }
      debugPrint('---------------------------------');

      if (response.success) {
        String extractedToken = response.data?.token ?? '';
        debugPrint('[AUTH_CONTROLLER] Response success=true. Extracted Token: "$extractedToken"');

        if (extractedToken.trim().isNotEmpty) {
          authToken = extractedToken.trim();
          final saveSuccess = await TokenManager.saveToken(extractedToken.trim());
          debugPrint('[AUTH_CONTROLLER] Save Token to Storage Result: $saveSuccess');

          int? schoolId = response.data?.gatekeeper?.schoolId;
          int? gatekeeperId = response.data?.gatekeeper?.id;
          try {
            await PushNotificationService().subscribeToTopics(schoolId, gatekeeperId);
            await PushNotificationService().updateFcmToken();
          } catch (pushErr) {
            debugPrint('[AUTH_CONTROLLER] Push notification registration skipped/failed: $pushErr');
          }
        } else {
          debugPrint('[AUTH_CONTROLLER ERROR] Token is empty in response! Cannot preserve session.');
          App.showSnackBar(
            title: 'Authentication Error',
            message: 'Auth token missing from server. Please try logging in again.',
            isError: true,
          );
          return;
        }

        // Clear any old controllers to ensure fresh data for the newly logged-in user
        try {
          if (Get.isRegistered<DashboardController>()) {
            Get.find<DashboardController>().fetchDashboardData(isUserRefresh: true);
          }
        } catch (_) {}

        App.showSnackBar(
          title: 'Success',
          message: response.message.isNotEmpty ? response.message : 'Login successful.',
        );
        Get.offAll(() => const MainScreen());
      } else {
        App.showSnackBar(
          title: 'Error',
          message: response.message.isNotEmpty ? response.message : 'OTP Verification failed.',
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('[AUTH_CONTROLLER: VERIFY_OTP ERROR] $e');
      App.showSnackBar(
        title: 'Error',
        message: e.toString().replaceAll('Exception: ', ''),
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
