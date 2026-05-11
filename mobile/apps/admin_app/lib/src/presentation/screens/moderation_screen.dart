import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/business_moderation_controller.dart';
import 'widgets/admin_nav_drawer.dart';

/// Moderation screen for reviews and reports
class ModerationScreen extends GetView<BusinessModerationController> {
  const ModerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadPendingReviews();
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Moderation', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        bottom: TabBar(
          labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.poppins(),
          tabs: const [
            Tab(text: 'Pending Reviews'),
            Tab(text: 'Reports'),
          ],
        ),
      ),
      drawer: const AdminNavDrawer(selectedIndex: 3),
      body: DefaultTabController(
        length: 2,
        child: Obx(() {
          if (controller.isLoading.value) {
            return const SkeletonList(itemCount: 5, itemHeight: 100);
          }

          return TabBarView(
            children: [
              _buildPendingReviewsTab(),
              _buildReportsTab(),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildPendingReviewsTab() {
    if (controller.pendingReviews.isEmpty) {
      return ErrorView.empty(
        title: 'No pending reviews',
        message: 'All reviews have been moderated.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: controller.pendingReviews.length,
      itemBuilder: (context, index) {
        final review = controller.pendingReviews[index];
        return _buildReviewCard(review);
      },
    );
  }

  Widget _buildReviewCard(Review review) {
    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StaffAvatar(
                imageUrl: review.user?.avatar,
                name: review.user?.fullName ?? 'U',
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.user?.fullName ?? 'Anonymous',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: List.generate(5, (i) {
                        return Icon(
                          i < review.rating ? Icons.star : Icons.star_border,
                          size: 16,
                          color: Colors.amber.shade600,
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (review.comment != null) ...[
            const SizedBox(height: 12),
            Text(
              review.comment!,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey.shade700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => controller.moderateReview(review.id, approve: false),
                icon: Icon(Icons.close, size: 18, color: Colors.red.shade400),
                label: Text(
                  'Reject',
                  style: GoogleFonts.poppins(fontSize: 12, color: Colors.red.shade400),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => controller.moderateReview(review.id, approve: true),
                icon: const Icon(Icons.check, size: 18),
                label: Text('Approve', style: GoogleFonts.poppins(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReportsTab() {
    return ErrorView.empty(
      title: 'No reports',
      message: 'No user reports to moderate.',
    );
  }
}
