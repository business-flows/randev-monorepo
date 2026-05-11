import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../routes/app_pages.dart';

/// Main navigation scaffold with bottom nav bar for Store App
class StoreNavScaffold extends StatefulWidget {
  final Widget body;
  final int currentIndex;

  const StoreNavScaffold({
    super.key,
    required this.body,
    required this.currentIndex,
  });

  @override
  State<StoreNavScaffold> createState() => _StoreNavScaffoldState();
}

class _StoreNavScaffoldState extends State<StoreNavScaffold> {
  void _onTap(int index) {
    if (index == widget.currentIndex) return;
    switch (index) {
      case 0:
        Get.offAllNamed(Routes.calendar);
        break;
      case 1:
        Get.toNamed(Routes.myBookings);
        break;
      case 2:
        Get.toNamed(Routes.instantBooking);
        break;
      case 3:
        Get.toNamed(Routes.storeStats);
        break;
      case 4:
        Get.toNamed(Routes.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.body,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.calendar_today_outlined, 'Calendar', 0),
                _buildNavItem(Icons.list_alt_outlined, 'My Bookings', 1),
                _buildFabNavItem(),
                _buildNavItem(Icons.bar_chart_outlined, 'Stats', 3),
                _buildNavItem(Icons.settings_outlined, 'Settings', 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = widget.currentIndex == index;
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Colors.grey.shade400;

    return GestureDetector(
      onTap: () => _onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFabNavItem() {
    return GestureDetector(
      onTap: () => _onTap(2),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 24),
      ),
    );
  }
}
