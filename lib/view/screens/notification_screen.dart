import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:security_manager/models/notification_model.dart';
import 'package:security_manager/utils.dart';
import 'package:security_manager/view_models/notification_controller.dart';
import 'package:security_manager/view/widgets/app_shimmer_loader.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NotificationController controller = Get.put(NotificationController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.markNotificationsAsSeen();
    });

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        title: const Text(
          'NOTIFICATIONS',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 0.8,
          ),
        ),
        backgroundColor: App.appBarBackgroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: InkWell(
              onTap: () => Get.back(),
              borderRadius: BorderRadius.circular(30),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEEF2FF),
                  border: Border.all(color: const Color(0xFFC7D2FE)),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Color(0xFF0F172A),
                  size: 14,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: App.screenBackgroundColor,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value && controller.notificationsList.isEmpty) {
              return const AppShimmerLoader();
            }

            if (controller.hasError.value && controller.notificationsList.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.error_outline_rounded,
                          color: Colors.red.shade600,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Failed to load notifications',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.errorMessage.value.isNotEmpty
                            ? controller.errorMessage.value
                            : 'Something went wrong. Please try again.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13.5,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => controller.fetchNotifications(isRefresh: true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        label: const Text(
                          'Try Again',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (controller.notificationsList.isEmpty) {
              return RefreshIndicator(
                onRefresh: () => controller.fetchNotifications(isRefresh: true),
                color: Colors.tealAccent.shade700,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.7,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications_off_rounded,
                            color: Colors.blue.shade600,
                            size: 52,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'No Notifications Yet',
                          style: TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'You have no notifications at the moment.\nPull down to refresh.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 13.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () => controller.fetchNotifications(isRefresh: true),
              color: Colors.tealAccent.shade700,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                itemCount: controller.notificationsList.length,
                itemBuilder: (context, index) {
                  final notification = controller.notificationsList[index];
                  return _buildNotificationCard(notification);
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification) {
    Color getModuleColor(String module) {
      switch (module.toLowerCase()) {
        case 'announcement':
          return const Color(0xFF0284C7);
        case 'event':
          return const Color(0xFF8B5CF6);
        case 'gatepass':
        case 'gate_pass':
          return const Color(0xFF16A34A);
        case 'visitor':
          return const Color(0xFFEA580C);
        default:
          return const Color(0xFFE11D48);
      }
    }

    Color getModuleBgColor(String module) {
      switch (module.toLowerCase()) {
        case 'announcement':
          return const Color(0xFFE0F2FE);
        case 'event':
          return const Color(0xFFF3E8FF);
        case 'gatepass':
        case 'gate_pass':
          return const Color(0xFFDCFCE7);
        case 'visitor':
          return const Color(0xFFFFEDD5);
        default:
          return const Color(0xFFFFF1F2);
      }
    }

    IconData getModuleIcon(String module) {
      switch (module.toLowerCase()) {
        case 'announcement':
          return Icons.campaign_rounded;
        case 'event':
          return Icons.event_rounded;
        case 'gatepass':
        case 'gate_pass':
          return Icons.vpn_key_rounded;
        case 'visitor':
          return Icons.people_alt_rounded;
        default:
          return Icons.phone_callback_rounded;
      }
    }

    final moduleColor = getModuleColor(notification.module);
    final moduleBgColor = getModuleBgColor(notification.module);
    final moduleIcon = getModuleIcon(notification.module);
    final String moduleTag = notification.module.isNotEmpty
        ? notification.module.toUpperCase()
        : '';
    final String timeDisplay = notification.timeAgo.isNotEmpty
        ? notification.timeAgo
        : notification.createdAt;

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Container (Squircle)
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: moduleBgColor,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              moduleIcon,
              color: moduleColor,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Tag Pill & Time + Read/Unread Tick Icon
                Row(
                  children: [
                    if (moduleTag.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                        decoration: BoxDecoration(
                          color: moduleBgColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          moduleTag,
                          style: TextStyle(
                            color: moduleColor,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    const Spacer(),
                    if (timeDisplay.isNotEmpty)
                      Text(
                        timeDisplay,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const SizedBox(width: 5),
                    Icon(
                      notification.isRead ? Icons.done_all_rounded : Icons.done_rounded,
                      color: notification.isRead ? const Color(0xFF16A34A) : const Color(0xFF94A3B8),
                      size: 17,
                    ),
                  ],
                ),
                if (moduleTag.isNotEmpty) const SizedBox(height: 6),
                // Title
                if (notification.title.isNotEmpty)
                  Text(
                    notification.title,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (notification.title.isNotEmpty && notification.body.isNotEmpty)
                  const SizedBox(height: 3),
                // Body
                if (notification.body.isNotEmpty)
                  Text(
                    notification.body,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13.5,
                      height: 1.35,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
