import 'package:get/get.dart';
import 'package:security_manager/api_service/announcement_service.dart';
import 'package:security_manager/models/announcement_model.dart';
import 'package:security_manager/utils.dart';
import 'package:security_manager/view_models/auth_controller.dart';

class AnnouncementController extends GetxController {
  final AnnouncementService _service = AnnouncementService();

  final RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  int get totalAnnouncementCount => announcements.length;

  @override
  void onInit() {
    super.onInit();
    fetchAnnouncements();
  }

  Future<void> fetchAnnouncements({bool isRefresh = false}) async {
    String token = AuthController.authToken;
    if (token.isEmpty) {
      final savedToken = await TokenManager.getToken();
      if (savedToken != null && savedToken.isNotEmpty) {
        token = savedToken;
        AuthController.authToken = savedToken;
      }
    }

    if (token.isEmpty) {
      isLoading.value = false;
      hasError.value = true;
      errorMessage.value = 'Session expired. Please log in again.';
      return;
    }

    if (!isRefresh) {
      isLoading.value = true;
    }
    hasError.value = false;
    errorMessage.value = '';

    try {
      final response = await _service.getAnnouncements(token);
      if (response.success) {
        announcements.assignAll(response.announcements);
        hasError.value = false;
      } else {
        hasError.value = true;
        errorMessage.value = response.message.isNotEmpty ? response.message : 'Failed to fetch announcements.';
        if (isRefresh) {
          App.showSnackBar(
            title: 'Error',
            message: errorMessage.value,
            isError: true,
          );
        }
      }
    } catch (e) {
      hasError.value = true;
      String err = e.toString().replaceAll('Exception: ', '');
      if (err.contains('SocketException')) {
        err = 'No internet connection. Please check your network.';
      }
      errorMessage.value = err;
      if (isRefresh) {
        App.showSnackBar(
          title: 'Error',
          message: err,
          isError: true,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
}
