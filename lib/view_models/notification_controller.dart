import 'package:get/get.dart';
import 'package:security_manager/api_service/notification_service.dart';
import 'package:security_manager/models/notification_model.dart';
import 'package:security_manager/utils.dart';
import 'package:security_manager/view_models/auth_controller.dart';

class NotificationController extends GetxController {
  final NotificationService _service = NotificationService();

  final RxBool isLoading = true.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;
  final RxList<NotificationModel> notificationsList = <NotificationModel>[].obs;
  final Rxn<NotificationPagination> pagination = Rxn<NotificationPagination>();
  final RxInt retentionDays = 7.obs;
  final RxInt extraUnreadBadgeCount = 0.obs;
  final RxBool isNotificationsSeen = false.obs;

  int get unreadCount {
    if (isNotificationsSeen.value) return 0;
    int apiUnread = notificationsList.where((n) => !n.isRead).length;
    return apiUnread + extraUnreadBadgeCount.value;
  }

  void incrementUnreadCount() {
    isNotificationsSeen.value = false;
    extraUnreadBadgeCount.value++;
  }

  void markNotificationsAsSeen() {
    isNotificationsSeen.value = true;
    extraUnreadBadgeCount.value = 0;
  }

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications({bool isRefresh = false}) async {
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
      final response = await _service.getNotifications(token);
      if (response.success && response.data != null) {
        notificationsList.assignAll(response.data!.notifications);
        pagination.value = response.data!.pagination;
        retentionDays.value = response.data!.retentionDays;
        hasError.value = false;

        int unreadFromApi = notificationsList.where((n) => !n.isRead).length;
        if (unreadFromApi > 0) {
          isNotificationsSeen.value = false;
        }
      } else {
        if (notificationsList.isEmpty) {
          hasError.value = true;
          errorMessage.value = response.message.isNotEmpty
              ? response.message
              : 'Failed to load notifications.';
        }
        if (isRefresh) {
          App.showSnackBar(
            title: 'Error',
            message: 'Failed to refresh notifications.',
            isError: true,
          );
        }
      }
    } catch (e) {
      if (notificationsList.isEmpty) {
        hasError.value = true;
        errorMessage.value = e.toString().replaceAll('Exception: ', '');
      }
      if (isRefresh) {
        App.showSnackBar(
          title: 'Error',
          message: e.toString().replaceAll('Exception: ', ''),
          isError: true,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
}
