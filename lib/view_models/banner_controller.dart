import 'package:get/get.dart';
import 'package:security_manager/api_service/banner_service.dart';
import 'package:security_manager/models/banner_model.dart';
import 'package:security_manager/utils.dart';
import 'package:security_manager/view_models/auth_controller.dart';

class BannerController extends GetxController {
  final BannerService _bannerService = BannerService();

  final RxList<BannerModel> banners = <BannerModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  int get totalBannerCount => banners.length;

  @override
  void onInit() {
    super.onInit();
    fetchBanners();
  }

  Future<void> fetchBanners({bool isRefresh = false}) async {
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
      final response = await _bannerService.getBanners(token);
      if (response.success) {
        banners.assignAll(response.banners);
        hasError.value = false;
      } else {
        hasError.value = true;
        errorMessage.value = response.message.isNotEmpty ? response.message : 'Failed to fetch banners.';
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
