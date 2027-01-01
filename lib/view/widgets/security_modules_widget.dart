import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:security_manager/view/screens/announcement_screen.dart';
import 'package:security_manager/view/screens/banner_screen.dart';
import 'package:security_manager/view/screens/event_entry_screen.dart';
import 'package:security_manager/view/screens/event_screen.dart';
import 'package:security_manager/view/screens/gate_pass_screen.dart';
import 'package:security_manager/view/screens/student_attendance_screen.dart';
import 'package:security_manager/view/screens/visitor_screen.dart';
import 'package:security_manager/view_models/banner_controller.dart';
import 'package:security_manager/view_models/event_entry_controller.dart';
import 'package:security_manager/view_models/gate_pass_controller.dart';
import 'package:security_manager/view_models/visitor_controller.dart';

class SecurityModulesWidget extends StatelessWidget {
  const SecurityModulesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF1F5F9),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header matching image
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Color(0xFF4F46E5),
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                "Security Modules",
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              final double aspectRatio = width < 320 ? 1.05 : (width > 500 ? 1.35 : 1.15);
              return GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: aspectRatio,
                children: [
                  Obx(() {
                    final gatePassController = Get.put(GatePassController());
                    final count = gatePassController.totalGatePassCount;
                    return _buildModuleItem(
                      title: 'Gate Pass',
                      icon: Icons.vpn_key_rounded,
                      color: const Color(0xFF0284C7),
                      badgeCount: count,
                      onTap: () {
                        Get.to(() => const GatePassScreen());
                      },
                    );
                  }),
                  Obx(() {
                    final visitorController = Get.put(VisitorController());
                    final count = visitorController.totalVisitorCount;
                    return _buildModuleItem(
                      title: 'Visitors',
                      icon: Icons.people_alt_rounded,
                      color: const Color(0xFFEA580C),
                      badgeCount: count,
                      onTap: () {
                        Get.to(() => const VisitorScreen());
                      },
                    );
                  }),
                  _buildModuleItem(
                    title: 'Student Attendance',
                    icon: Icons.how_to_reg_rounded,
                    color: const Color(0xFF10B981),
                    onTap: () {
                      Get.to(() => const StudentAttendanceScreen());
                    },
                  ),
                  _buildModuleItem(
                    title: 'Verify E-Pass',
                    icon: Icons.event_rounded,
                    color: const Color(0xFF8B5CF6),
                    onTap: () {
                      Get.to(() => const EventScreen());
                    },
                  ),
                  Obx(() {
                    final eventEntryController = Get.put(EventEntryController());
                    final count = eventEntryController.totalEventCount;
                    return _buildModuleItem(
                      title: 'Event Entry',
                      icon: Icons.event_note_rounded,
                      color: const Color(0xFFEC4899),
                      badgeCount: count,
                      onTap: () {
                        Get.to(() => const EventEntryScreen());
                      },
                    );
                  }),
                  Obx(() {
                    final bannerController = Get.put(BannerController());
                    final count = bannerController.totalBannerCount;
                    return _buildModuleItem(
                      title: 'Banners',
                      icon: Icons.view_carousel_rounded,
                      color: const Color(0xFFF59E0B),
                      badgeCount: count,
                      onTap: () {
                        Get.to(() => const BannerScreen());
                      },
                    );
                  }),
                  _buildModuleItem(
                    title: 'Announcement',
                    icon: Icons.campaign_rounded,
                    color: const Color(0xFF9333EA),
                    onTap: () {
                      Get.to(() => const AnnouncementScreen());
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModuleItem({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color.withValues(alpha: 0.25),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1E293B),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
