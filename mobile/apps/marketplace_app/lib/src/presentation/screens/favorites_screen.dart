import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:randev_ui/randev_ui.dart';
import '../controllers/favorites_controller.dart';
import 'widgets/market_nav_scaffold.dart';
import '../routes/app_pages.dart';

/// Favorites screen - saved stores
class FavoritesScreen extends GetView<FavoritesController> {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MarketNavScaffold(
      currentIndex: 3,
      title: 'Saved Stores',
      body: Obx(() {
        if (controller.favorites.isEmpty) {
          return ErrorView.empty(
            title: 'No saved stores',
            message: 'Tap the heart icon on any store to save it here.',
            action: TextButton.icon(
              onPressed: () => Get.offAllNamed(Routes.home),
              icon: const Icon(Icons.search),
              label: Text('Discover Stores', style: GoogleFonts.poppins()),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.favorites.length,
          itemBuilder: (context, index) {
            final store = controller.favorites[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: StoreCard(
                name: store.name,
                coverImage: store.coverImage,
                address: store.address,
                rating: store.rating,
                reviewCount: store.reviewCount,
                isOpen: store.isOpen,
                isFavorite: true,
                onTap: () => Get.toNamed('/store/${store.id}'),
                onFavoriteToggle: () => controller.toggleFavorite(store),
              ),
            );
          },
        );
      }),
    );
  }
}
