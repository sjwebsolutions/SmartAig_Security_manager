import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:security_manager/view/screens/banner_screen.dart';
import 'package:security_manager/view/screens/full_screen_image_screen.dart';
import 'package:security_manager/view_models/banner_controller.dart';

class BannerPreviewWidget extends StatelessWidget {
  const BannerPreviewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final BannerController controller = Get.put(BannerController());

    return Obx(() {
      final banners = controller.banners;

      if (banners.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8.0),
        padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFF1F5F9),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Title "Banners"
            const Text(
              "Banners",
              style: TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Horizontal Circular Banners List
            SizedBox(
              height: 67,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: banners.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final banner = banners[index];
                  return GestureDetector(
                    onTap: () {
                      if (banner.imageUrl.isNotEmpty) {
                        Get.to(() => FullScreenImageScreen(
                              imageUrl: banner.imageUrl,
                              title: banner.name.isNotEmpty ? banner.name : banner.wishing,
                            ));
                      } else {
                        Get.to(() => const BannerScreen());
                      }
                    },
                    child: Container(
                      width: 65,
                      height: 65,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(2.5),
                        child: ClipOval(
                          child: banner.imageUrl.isNotEmpty
                              ? Image.network(
                                  banner.imageUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) => Container(
                                    color: Colors.blue.shade50,
                                    child: Icon(
                                      Icons.image_not_supported_rounded,
                                      color: Colors.blue.shade400,
                                      size: 26,
                                    ),
                                  ),
                                )
                              : Container(
                                  color: Colors.blue.shade50,
                                  child: Icon(
                                    Icons.campaign_rounded,
                                    color: Colors.blue.shade700,
                                    size: 28,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    });
  }
}
