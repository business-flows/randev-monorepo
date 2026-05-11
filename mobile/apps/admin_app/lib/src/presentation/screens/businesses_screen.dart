import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/business_moderation_controller.dart';
import 'widgets/admin_nav_drawer.dart';

/// Business list with status filters and approve/suspend actions
class BusinessesScreen extends GetView<BusinessModerationController> {
  const BusinessesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadBusinesses();
    });

    return Scaffold(
      appBar: AppBar(
        title: Text('Businesses', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: _buildFilterBar(),
        ),
      ),
      drawer: const AdminNavDrawer(selectedIndex: 1),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const SkeletonList(itemCount: 6, itemHeight: 80);
        }

        if (controller.businesses.isEmpty) {
          return ErrorView.empty(
            title: 'No businesses',
            message: controller.statusFilter.isNotEmpty
                ? 'No businesses with selected filter'
                : 'No businesses registered yet.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.businesses.length,
          itemBuilder: (context, index) {
            final business = controller.businesses[index];
            return _buildBusinessCard(business);
          },
        );
      }),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChipWidget(
              label: 'All',
              isActive: controller.statusFilter.isEmpty,
              onTap: () => controller.setStatusFilter(''),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: 'Active',
              isActive: controller.statusFilter == 'active',
              onTap: () => controller.setStatusFilter('active'),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: 'Pending',
              isActive: controller.statusFilter == 'pending',
              onTap: () => controller.setStatusFilter('pending'),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: 'Suspended',
              isActive: controller.statusFilter == 'suspended',
              onTap: () => controller.setStatusFilter('suspended'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBusinessCard(Business business) {
    final statusColor = switch (business.status) {
      BusinessStatus.active => Colors.green,
      BusinessStatus.pending => Colors.orange,
      BusinessStatus.suspended => Colors.red,
      _ => Colors.grey,
    };

    final storeCount = business.stores.length;
    final activeStores = business.stores.where((s) => s.status == StoreStatus.active).length;

    return AppCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(Get.context!).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: business.logo != null
                    ? Image.network(business.logo!, fit: BoxFit.cover)
                    : Icon(Icons.store, color: Colors.grey.shade500),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      business.name,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$activeStores/$storeCount stores active',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  business.status.name.toUpperCase(),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (business.description != null) ...[
            const SizedBox(height: 8),
            Text(
              business.description!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 12),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (business.status == BusinessStatus.pending)
                TextButton.icon(
                  onPressed: () => controller.approveBusiness(business.id),
                  icon: const Icon(Icons.check_circle_outline, size: 18),
                  label: Text('Approve', style: GoogleFonts.poppins(fontSize: 12)),
                ),
              if (business.status == BusinessStatus.active)
                TextButton.icon(
                  onPressed: () => controller.suspendBusiness(business.id),
                  icon: Icon(Icons.block, size: 18, color: Colors.red.shade400),
                  label: Text(
                    'Suspend',
                    style: GoogleFonts.poppins(fontSize: 12, color: Colors.red.shade400),
                  ),
                ),
              if (business.status == BusinessStatus.suspended)
                TextButton.icon(
                  onPressed: () => controller.approveBusiness(business.id),
                  icon: const Icon(Icons.restore, size: 18),
                  label: Text('Reinstate', style: GoogleFonts.poppins(fontSize: 12)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
