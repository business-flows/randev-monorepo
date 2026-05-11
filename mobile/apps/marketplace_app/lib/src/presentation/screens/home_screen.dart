import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import 'package:randev_models/randev_models.dart';
import '../controllers/controllers.dart';
import 'widgets/market_nav_scaffold.dart';
import '../routes/app_pages.dart';

/// Home screen - discovery with categories, nearby, popular, upcoming bookings
class HomeScreen extends GetView<DiscoveryController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.loadDiscoveryData();
    });

    return MarketNavScaffold(
      currentIndex: 0,
      showAppBar: false,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: controller.refresh,
          child: CustomScrollView(
            slivers: [
              // Search bar
              SliverToBoxAdapter(
                child: _buildSearchHeader(context),
              ),

              // Categories
              SliverToBoxAdapter(
                child: _buildCategoriesSection(),
              ),

              // Nearby stores
              SliverToBoxAdapter(
                child: _buildNearbySection(),
              ),

              // Popular stores
              SliverToBoxAdapter(
                child: _buildPopularSection(),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: GestureDetector(
        onTap: () => Get.toNamed(Routes.search),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.search, size: 20, color: Colors.grey.shade500),
              const SizedBox(width: 12),
              Text(
                'Search stores, services...',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
              const Spacer(),
              Icon(Icons.tune, size: 20, color: Colors.grey.shade500),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection() {
    return Obx(() {
      if (controller.categories.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Text(
              'Categories',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = controller.categories[index];
                return CategoryChip(
                  label: cat.name,
                  isSelected: controller.selectedCategory.value == cat.id,
                  onTap: () => controller.selectCategory(cat.id),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildNearbySection() {
    return Obx(() {
      if (controller.nearbyStores.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Row(
              children: [
                Text(
                  'Nearby',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Get.toNamed(Routes.search),
                  child: Text(
                    'See All',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: controller.nearbyStores.length,
              itemBuilder: (context, index) {
                final store = controller.nearbyStores[index];
                return CompactStoreCard(
                  name: store.name,
                  profileImage: store.profileImage,
                  rating: store.rating,
                  onTap: () => Get.toNamed('/store/${store.id}'),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPopularSection() {
    return Obx(() {
      if (controller.popularStores.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: Text(
              'Popular',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: controller.popularStores.length,
            itemBuilder: (context, index) {
              final store = controller.popularStores[index];
              final favoritesController = Get.find<FavoritesController>();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: StoreCard(
                  name: store.name,
                  coverImage: store.coverImage,
                  address: store.address,
                  rating: store.rating,
                  reviewCount: store.reviewCount,
                  isOpen: store.isOpen,
                  isFavorite: favoritesController.isFavorite(store.id),
                  onTap: () => Get.toNamed('/store/${store.id}'),
                  onFavoriteToggle: () => favoritesController.toggleFavorite(store),
                ),
              );
            },
          ),
        ],
      );
    });
  }
}
