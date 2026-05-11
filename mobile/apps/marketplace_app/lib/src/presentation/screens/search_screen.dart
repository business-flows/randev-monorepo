import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import '../controllers/discovery_controller.dart';
import '../routes/app_pages.dart';

/// Full search screen with filters
class SearchScreen extends GetView<DiscoveryController> {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: AppInput.search(
          hint: 'Search stores, services...',
          onChanged: (v) => controller.searchQuery.value = v,
          onClear: () => controller.searchQuery.value = '',
          autofocus: true,
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _buildFilters(),
        ),
      ),
      body: Obx(() {
        if (controller.isSearching.value) {
          return const SkeletonList(itemCount: 4, itemHeight: 120);
        }

        if (controller.searchQuery.isEmpty && controller.selectedCategory.isEmpty) {
          return _buildEmptySearch();
        }

        if (controller.searchResults.isEmpty &&
            (controller.searchQuery.isNotEmpty || controller.selectedCategory.isNotEmpty)) {
          return ErrorView.empty(
            title: 'No results found',
            message: 'Try different keywords or filters',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.searchResults.length,
          itemBuilder: (context, index) {
            final store = controller.searchResults[index];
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
        );
      }),
      floatingActionButton: Obx(() => controller.searchQuery.isNotEmpty ||
              controller.selectedCategory.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: controller.search,
              icon: const Icon(Icons.search),
              label: const Text('Search'),
            )
          : const SizedBox.shrink()),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChipWidget(
              label: 'Category',
              icon: const Icon(Icons.category, size: 14),
              isActive: controller.selectedCategory.isNotEmpty,
              onTap: () => _showCategoryFilter(),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: controller.minRating.value > 0
                  ? '${controller.minRating.value}+ stars'
                  : 'Rating',
              icon: const Icon(Icons.star, size: 14),
              isActive: controller.minRating.value > 0,
              onTap: () => _showRatingFilter(),
            ),
            const SizedBox(width: 8),
            FilterChipWidget(
              label: 'Within ${controller.maxDistance.value.toStringAsFixed(0)}km',
              icon: const Icon(Icons.location_on, size: 14),
              isActive: false,
              onTap: () => _showDistanceFilter(),
            ),
            if (controller.selectedCategory.isNotEmpty ||
                controller.minRating.value > 0) ...[
              const SizedBox(width: 8),
              TextButton(
                onPressed: controller.clearFilters,
                child: Text('Clear', style: GoogleFonts.poppins(fontSize: 12)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySearch() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'Search for stores and services',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Type keywords or use filters',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  void _showCategoryFilter() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Category',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.categories.map((cat) {
                return CategoryChip(
                  label: cat.name,
                  isSelected: controller.selectedCategory.value == cat.id,
                  onTap: () {
                    controller.selectCategory(cat.id);
                    Get.back();
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showRatingFilter() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Minimum Rating',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...[5.0, 4.5, 4.0, 3.5, 3.0].map((rating) => ListTile(
                  leading: Icon(Icons.star, color: Colors.amber.shade600),
                  title: Text(
                    '$rating & above',
                    style: GoogleFonts.poppins(),
                  ),
                  trailing: controller.minRating.value == rating
                      ? Icon(Icons.check,
                          color: Theme.of(Get.context!).colorScheme.primary)
                      : null,
                  onTap: () {
                    controller.minRating.value = rating;
                    Get.back();
                  },
                )),
          ],
        ),
      ),
    );
  }

  void _showDistanceFilter() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Max Distance',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => Slider(
                  value: controller.maxDistance.value,
                  min: 1,
                  max: 50,
                  divisions: 49,
                  label: '${controller.maxDistance.value.toStringAsFixed(0)} km',
                  onChanged: (v) => controller.maxDistance.value = v,
                )),
            Obx(() => Text(
                  '${controller.maxDistance.value.toStringAsFixed(0)} km',
                  style: GoogleFonts.poppins(fontSize: 16),
                )),
          ],
        ),
      ),
    );
  }
}
